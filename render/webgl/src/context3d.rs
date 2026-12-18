use std::{cell::RefCell, rc::Rc, sync::Arc};

use naga_agal::AgalError;
use ruffle_render::{
    backend::{
        BufferUsage, Context3D, Context3DCommand, Context3DProfile, Context3DTextureFormat,
        IndexBuffer, ShaderModule, Texture, VertexBuffer,
    },
    bitmap::BitmapHandle,
    error::Error,
};
use web_sys::{WebGlFramebuffer, WebGlRenderingContext as Gl, WebGlTexture};

use crate::RegistryData;

struct RenderTarget {
    gl: Gl,
    framebuffer: WebGlFramebuffer,
    bitmap: BitmapHandle,
}

impl Drop for RenderTarget {
    fn drop(&mut self) {
        self.gl.delete_framebuffer(Some(&self.framebuffer));
    }
}

#[derive(Debug)]
struct WebGlTextureResource {
    gl: Gl,
    texture: Option<WebGlTexture>,
    width: u32,
    height: u32,
}

impl Drop for WebGlTextureResource {
    fn drop(&mut self) {
        if let Some(texture) = &self.texture {
            self.gl.delete_texture(Some(texture));
        }
    }
}

impl Texture for WebGlTextureResource {
    fn width(&self) -> u32 {
        self.width
    }

    fn height(&self) -> u32 {
        self.height
    }
}

struct WebGlIndexBuffer;
impl IndexBuffer for WebGlIndexBuffer {}

struct WebGlVertexBuffer;
impl VertexBuffer for WebGlVertexBuffer {}

struct WebGlShaderModule;
impl ShaderModule for WebGlShaderModule {}

pub(crate) struct WebGlContext3D {
    gl: Gl,
    profile: Context3DProfile,
    front: Option<RenderTarget>,
    back: Option<RenderTarget>,
    placeholder: BitmapHandle,
    width: u32,
    height: u32,
    buffers_cleared: bool,
}

impl WebGlContext3D {
    pub(crate) fn new(gl: Gl, profile: Context3DProfile) -> Result<Self, Error> {
        let texture = gl.create_texture().ok_or_else(|| {
            Error::Unimplemented("WebGL could not create Stage3D placeholder texture".into())
        })?;
        gl.bind_texture(Gl::TEXTURE_2D, Some(&texture));
        gl.tex_image_2d_with_i32_and_i32_and_i32_and_format_and_type_and_opt_u8_array(
            Gl::TEXTURE_2D,
            0,
            Gl::RGBA as i32,
            1,
            1,
            0,
            Gl::RGBA,
            Gl::UNSIGNED_BYTE,
            None,
        )
        .map_err(|_| Error::Unimplemented("WebGL Stage3D texture allocation failed".into()))?;
        let placeholder = BitmapHandle(Arc::new(RegistryData {
            gl: gl.clone(),
            width: 1,
            height: 1,
            texture,
        }));

        Ok(Self {
            gl,
            profile,
            front: None,
            back: None,
            placeholder,
            width: 0,
            height: 0,
            buffers_cleared: false,
        })
    }

    fn make_target(&self, width: u32, height: u32) -> Result<RenderTarget, Error> {
        let texture = self
            .gl
            .create_texture()
            .ok_or_else(|| Error::Unimplemented("WebGL could not create Stage3D texture".into()))?;
        let framebuffer = self.gl.create_framebuffer().ok_or_else(|| {
            Error::Unimplemented("WebGL could not create Stage3D framebuffer".into())
        })?;

        self.gl.bind_texture(Gl::TEXTURE_2D, Some(&texture));
        self.gl
            .tex_parameteri(Gl::TEXTURE_2D, Gl::TEXTURE_WRAP_S, Gl::CLAMP_TO_EDGE as i32);
        self.gl
            .tex_parameteri(Gl::TEXTURE_2D, Gl::TEXTURE_WRAP_T, Gl::CLAMP_TO_EDGE as i32);
        self.gl
            .tex_parameteri(Gl::TEXTURE_2D, Gl::TEXTURE_MIN_FILTER, Gl::LINEAR as i32);
        self.gl
            .tex_parameteri(Gl::TEXTURE_2D, Gl::TEXTURE_MAG_FILTER, Gl::LINEAR as i32);
        self.gl
            .tex_image_2d_with_i32_and_i32_and_i32_and_format_and_type_and_opt_u8_array(
                Gl::TEXTURE_2D,
                0,
                Gl::RGBA as i32,
                width as i32,
                height as i32,
                0,
                Gl::RGBA,
                Gl::UNSIGNED_BYTE,
                None,
            )
            .map_err(|_| Error::Unimplemented("WebGL Stage3D texture allocation failed".into()))?;

        self.gl
            .bind_framebuffer(Gl::FRAMEBUFFER, Some(&framebuffer));
        self.gl.framebuffer_texture_2d(
            Gl::FRAMEBUFFER,
            Gl::COLOR_ATTACHMENT0,
            Gl::TEXTURE_2D,
            Some(&texture),
            0,
        );
        if self.gl.check_framebuffer_status(Gl::FRAMEBUFFER) != Gl::FRAMEBUFFER_COMPLETE {
            self.gl.bind_framebuffer(Gl::FRAMEBUFFER, None);
            self.gl.delete_framebuffer(Some(&framebuffer));
            self.gl.delete_texture(Some(&texture));
            return Err(Error::Unimplemented(
                "WebGL Stage3D framebuffer is incomplete".into(),
            ));
        }
        self.gl.bind_framebuffer(Gl::FRAMEBUFFER, None);

        let bitmap = BitmapHandle(Arc::new(RegistryData {
            gl: self.gl.clone(),
            width,
            height,
            texture,
        }));

        Ok(RenderTarget {
            gl: self.gl.clone(),
            framebuffer,
            bitmap,
        })
    }

    fn configure_back_buffer(&mut self, width: u32, height: u32) {
        if width == 0 || height == 0 {
            log::warn!("Ignoring zero-sized WebGL Stage3D back buffer");
            return;
        }
        match (
            self.make_target(width, height),
            self.make_target(width, height),
        ) {
            (Ok(front), Ok(back)) => {
                self.width = width;
                self.height = height;
                self.front = Some(front);
                self.back = Some(back);
                self.buffers_cleared = false;
                if let Some(back) = &self.back {
                    self.gl
                        .bind_framebuffer(Gl::FRAMEBUFFER, Some(&back.framebuffer));
                    self.gl.viewport(0, 0, width as i32, height as i32);
                }
            }
            (Err(error), _) | (_, Err(error)) => log::error!("{error}"),
        }
    }
}

impl Context3D for WebGlContext3D {
    fn profile(&self) -> Context3DProfile {
        self.profile
    }

    fn driver_info(&self) -> String {
        self.gl
            .get_parameter(Gl::RENDERER)
            .ok()
            .and_then(|value| value.as_string())
            .unwrap_or_else(|| "WebGL".to_string())
    }

    fn max_back_buffer_width(&self) -> u32 {
        self.gl
            .get_parameter(Gl::MAX_TEXTURE_SIZE)
            .ok()
            .and_then(|value| value.as_f64())
            .unwrap_or(2048.0) as u32
    }

    fn max_back_buffer_height(&self) -> u32 {
        self.max_back_buffer_width()
    }

    fn scissor_rectangle_is_valid(&self) -> bool {
        true
    }

    fn missing_vertex_attribute_data(&mut self) -> bool {
        false
    }

    fn bitmap_handle(&self) -> BitmapHandle {
        self.front
            .as_ref()
            .or(self.back.as_ref())
            .map(|target| target.bitmap.clone())
            .unwrap_or_else(|| self.placeholder.clone())
    }

    fn back_buffer_handle(&self) -> Option<BitmapHandle> {
        self.back.as_ref().map(|target| target.bitmap.clone())
    }

    fn back_buffer_size(&self) -> Option<(u32, u32)> {
        self.back.as_ref().map(|_| (self.width, self.height))
    }

    fn buffers_cleared(&self) -> bool {
        self.buffers_cleared
    }

    fn should_render(&self) -> bool {
        self.front.is_some()
    }

    fn disposed_index_buffer_handle(&self) -> Box<dyn IndexBuffer> {
        Box::new(WebGlIndexBuffer)
    }

    fn disposed_vertex_buffer_handle(&self) -> Rc<dyn VertexBuffer> {
        Rc::new(WebGlVertexBuffer)
    }

    fn disposed_texture_handle(&self) -> Rc<dyn Texture> {
        Rc::new(WebGlTextureResource {
            gl: self.gl.clone(),
            texture: None,
            width: 0,
            height: 0,
        })
    }

    fn create_index_buffer(
        &mut self,
        _usage: BufferUsage,
        _num_indices: u32,
    ) -> Box<dyn IndexBuffer> {
        Box::new(WebGlIndexBuffer)
    }

    fn create_vertex_buffer(
        &mut self,
        _usage: BufferUsage,
        _num_vertices: u32,
        _data_32_per_vertex: u8,
    ) -> Rc<dyn VertexBuffer> {
        Rc::new(WebGlVertexBuffer)
    }

    fn create_texture(
        &mut self,
        _width: u32,
        _height: u32,
        _format: Context3DTextureFormat,
        _optimize_for_render_to_texture: bool,
        _streaming_levels: u32,
    ) -> Result<Rc<dyn Texture>, Error> {
        Err(Error::Unimplemented("WebGL Context3D textures".into()))
    }

    fn create_cube_texture(
        &mut self,
        _size: u32,
        _format: Context3DTextureFormat,
        _optimize_for_render_to_texture: bool,
        _streaming_levels: u32,
    ) -> Result<Rc<dyn Texture>, Error> {
        Err(Error::Unimplemented("WebGL Context3D cube textures".into()))
    }

    fn upload_shaders(
        &mut self,
        module: &RefCell<Option<Rc<dyn ShaderModule>>>,
        vertex_shader_agal: Vec<u8>,
        fragment_shader_agal: Vec<u8>,
    ) -> Result<(), AgalError> {
        naga_agal::parse_bytecode(&vertex_shader_agal)?;
        naga_agal::parse_bytecode(&fragment_shader_agal)?;
        *module.borrow_mut() = Some(Rc::new(WebGlShaderModule));
        Ok(())
    }

    fn process_command(&mut self, command: Context3DCommand<'_>) {
        match command {
            Context3DCommand::ConfigureBackBuffer { width, height, .. } => {
                self.configure_back_buffer(width, height);
            }
            Context3DCommand::Clear {
                red,
                green,
                blue,
                alpha,
                depth: _,
                stencil: _,
                mask,
            } => {
                if let Some(back) = &self.back {
                    self.gl
                        .bind_framebuffer(Gl::FRAMEBUFFER, Some(&back.framebuffer));
                    self.gl
                        .viewport(0, 0, self.width as i32, self.height as i32);
                    // This GL context is shared with the stage renderer. Reset its
                    // masks so they cannot clip a Context3D clear.
                    self.gl.color_mask(true, true, true, true);
                    self.gl.depth_mask(true);
                    self.gl.stencil_mask(u32::MAX);
                    self.gl.disable(Gl::SCISSOR_TEST);
                    self.gl
                        .clear_color(red as f32, green as f32, blue as f32, alpha as f32);
                    let mut clear_mask = 0;
                    if mask & 1 != 0 {
                        clear_mask |= Gl::COLOR_BUFFER_BIT;
                    }
                    if mask & 2 != 0 {
                        clear_mask |= Gl::DEPTH_BUFFER_BIT;
                    }
                    if mask & 4 != 0 {
                        clear_mask |= Gl::STENCIL_BUFFER_BIT;
                    }
                    self.gl.clear(clear_mask);
                    self.buffers_cleared = true;
                }
            }
            _ => log::warn!("WebGL Context3D command is not implemented yet"),
        }
    }

    fn present(&mut self) {
        if let (Some(front), Some(back)) = (&mut self.front, &mut self.back) {
            std::mem::swap(front, back);
            self.gl
                .bind_framebuffer(Gl::FRAMEBUFFER, Some(&back.framebuffer));
            self.gl
                .viewport(0, 0, self.width as i32, self.height as i32);
            self.buffers_cleared = false;
        }
    }
}
