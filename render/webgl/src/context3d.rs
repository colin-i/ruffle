use std::{any::Any, cell::RefCell, collections::HashMap, rc::Rc, sync::Arc};

use wasm_bindgen::JsCast;
use naga_agal::AgalError;
use ruffle_render::{
    backend::{
        BufferUsage, Context3D, Context3DCommand, Context3DProfile, Context3DTextureFormat,
        IndexBuffer, ShaderModule, Texture, VertexBuffer,
    },
    bitmap::BitmapHandle,
    error::Error,
};
use web_sys::{WebGl2RenderingContext as Gl2, WebGlBuffer, WebGlFramebuffer, WebGlRenderingContext as Gl, WebGlTexture, WebGlVertexArrayObject};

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

struct WebGlIndexBuffer {
    gl: Gl,
    buffer: Option<WebGlBuffer>,
    num_indices: u32,
    size_bytes: usize,
}

impl Drop for WebGlIndexBuffer {
    fn drop(&mut self) {
        if let Some(buffer) = &self.buffer {
            self.gl.delete_buffer(Some(buffer));
        }
    }
}

impl IndexBuffer for WebGlIndexBuffer {}

struct WebGlVertexBuffer {
    gl: Gl,
    buffer: Option<WebGlBuffer>,
    num_vertices: u32,
    data_32_per_vertex: u8,
    size_bytes: usize,
}

impl Drop for WebGlVertexBuffer {
    fn drop(&mut self) {
        if let Some(buffer) = &self.buffer {
            self.gl.delete_buffer(Some(buffer));
        }
    }
}

impl VertexBuffer for WebGlVertexBuffer {}


struct WebGlShaderModule {
    gl: Gl,
    vertex_shader: naga_agal::ParsedBytecode,
    fragment_shader: naga_agal::ParsedBytecode,
    programs: RefCell<HashMap<[Option<naga_agal::VertexAttributeFormat>; naga_agal::MAX_VERTEX_ATTRIBUTES], web_sys::WebGlProgram>>,
}

impl ShaderModule for WebGlShaderModule {}

impl WebGlShaderModule {
    fn create_program(
        &self,
        vertex_attributes: &[Option<naga_agal::VertexAttributeFormat>; naga_agal::MAX_VERTEX_ATTRIBUTES],
    ) -> Result<web_sys::WebGlProgram, String> {
        if let Some(program) = self.programs.borrow().get(vertex_attributes) {
            return Ok(program.clone());
        }
        let gl = &self.gl;
        let vertex_source = naga_glsl_source(
            &self.vertex_shader,
            vertex_attributes,
            naga::ShaderStage::Vertex,
        )?;
        let fragment_source = naga_glsl_source(
            &self.fragment_shader,
            vertex_attributes,
            naga::ShaderStage::Fragment,
        )?;
        let vertex_shader = compile_webgl_shader(gl, Gl::VERTEX_SHADER, &vertex_source)?;
        let fragment_shader = match compile_webgl_shader(gl, Gl::FRAGMENT_SHADER, &fragment_source) {
            Ok(shader) => shader,
            Err(error) => {
                gl.delete_shader(Some(&vertex_shader));
                return Err(error);
            }
        };
        let program = gl
            .create_program()
            .ok_or_else(|| "WebGL could not create a Stage3D program".to_string())?;
        gl.attach_shader(&program, &vertex_shader);
        gl.attach_shader(&program, &fragment_shader);
        gl.link_program(&program);
        gl.delete_shader(Some(&vertex_shader));
        gl.delete_shader(Some(&fragment_shader));
        if gl
            .get_program_parameter(&program, Gl::LINK_STATUS)
            .as_bool()
            != Some(true)
        {
            let error = gl
                .get_program_info_log(&program)
                .unwrap_or_else(|| "unknown WebGL link error".to_string());
            gl.delete_program(Some(&program));
            return Err(format!("Stage3D shader link failed: {error}"));
        }
        self.programs
            .borrow_mut()
            .insert(*vertex_attributes, program.clone());
        Ok(program)
    }
}

impl Drop for WebGlShaderModule {
    fn drop(&mut self) {
        for program in self.programs.get_mut().values() {
            self.gl.delete_program(Some(program));
        }
    }
}

fn naga_glsl_source(
    shader: &naga_agal::ParsedBytecode,
    vertex_attributes: &[Option<naga_agal::VertexAttributeFormat>; naga_agal::MAX_VERTEX_ATTRIBUTES],
    stage: naga::ShaderStage,
) -> Result<String, String> {
    let module = naga_agal::agal_to_naga(shader, vertex_attributes)
        .map_err(|error| format!("AGAL to Naga conversion failed: {error:?}"))?;
    let module_info = naga::valid::Validator::new(
        naga::valid::ValidationFlags::all(),
        naga::valid::Capabilities::all(),
    )
    .validate(&module)
    .map_err(|error| format!("AGAL shader validation failed: {error:?}"))?;
    let options = naga::back::glsl::Options {
        version: naga::back::glsl::Version::new_gles(300),
        writer_flags: naga::back::glsl::WriterFlags::empty(),
        binding_map: Default::default(),
        zero_initialize_workgroup_memory: true,
    };
    let pipeline_options = naga::back::glsl::PipelineOptions {
        shader_stage: stage,
        entry_point: naga_agal::SHADER_ENTRY_POINT.to_string(),
        multiview: None,
    };
    let mut source = String::new();
    naga::back::glsl::Writer::new(
        &mut source,
        &module,
        &module_info,
        &options,
        &pipeline_options,
        naga::proc::BoundsCheckPolicies::default(),
    )
    .map_err(|error| format!("AGAL GLSL generation failed: {error:?}"))?
    .write()
    .map_err(|error| format!("AGAL GLSL generation failed: {error:?}"))?;
    Ok(source)
}

fn compile_webgl_shader(gl: &Gl, kind: u32, source: &str) -> Result<web_sys::WebGlShader, String> {
    let shader = gl
        .create_shader(kind)
        .ok_or_else(|| "WebGL could not create a Stage3D shader".to_string())?;
    gl.shader_source(&shader, source);
    gl.compile_shader(&shader);
    if gl
        .get_shader_parameter(&shader, Gl::COMPILE_STATUS)
        .as_bool()
        != Some(true)
    {
        let error = gl
            .get_shader_info_log(&shader)
            .unwrap_or_else(|| "unknown WebGL shader compile error".to_string());
        gl.delete_shader(Some(&shader));
        return Err(format!("Stage3D shader compilation failed: {error}"));
    }
    Ok(shader)
}

#[derive(Clone)]
struct WebGlVertexAttribute {
    buffer: Rc<WebGlVertexBuffer>,
    format: ruffle_render::backend::Context3DVertexBufferFormat,
    offset: u32,
}


pub(crate) struct WebGlContext3D {
    gl: Gl,
    gl2: Option<Gl2>,
    vertex_array: Option<WebGlVertexArrayObject>,
    shader_module: Option<Rc<WebGlShaderModule>>,
    vertex_attributes: [Option<WebGlVertexAttribute>; naga_agal::MAX_VERTEX_ATTRIBUTES],
    profile: Context3DProfile,
    front: Option<RenderTarget>,
    back: Option<RenderTarget>,
    placeholder: BitmapHandle,
    width: u32,
    height: u32,
    buffers_cleared: bool,
}

impl WebGlContext3D {
    pub(crate) fn new(gl: Gl, gl2: Option<Gl2>, profile: Context3DProfile) -> Result<Self, Error> {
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

        let vertex_array = gl2.as_ref().and_then(|gl2| gl2.create_vertex_array());
        Ok(Self {
            gl,
            gl2,
            vertex_array,
            shader_module: None,
            vertex_attributes: std::array::from_fn(|_| None),
            profile,
            front: None,
            back: None,
            placeholder,
            width: 0,
            height: 0,
            buffers_cleared: false,
        })
    }
    fn draw_triangles(
        &mut self,
        index_buffer: &dyn IndexBuffer,
        first_index: usize,
        num_triangles: isize,
    ) {
        let (Some(gl2), Some(vertex_array), Some(shader_module)) = (
            self.gl2.as_ref(),
            self.vertex_array.as_ref(),
            self.shader_module.as_ref(),
        ) else {
            log::warn!("WebGL Stage3D drawing requires WebGL2 and uploaded shaders");
            return;
        };
        let Some(index_buffer) = <dyn Any>::downcast_ref::<WebGlIndexBuffer>(index_buffer) else {
            log::error!("WebGL Context3D received a foreign index buffer for drawTriangles");
            return;
        };
        let Some(index_gl_buffer) = index_buffer.buffer.as_ref() else {
            log::warn!("Ignoring drawTriangles with a disposed WebGL index buffer");
            return;
        };
        let Some(num_indices) = usize::try_from(num_triangles)
            .ok()
            .and_then(|triangles| triangles.checked_mul(3))
        else {
            log::warn!("Ignoring WebGL drawTriangles with an invalid triangle count");
            return;
        };
        let Some(end_index) = first_index.checked_add(num_indices) else {
            log::warn!("Ignoring WebGL drawTriangles with an oversized index range");
            return;
        };
        if end_index > index_buffer.num_indices as usize {
            log::warn!("Ignoring out-of-range WebGL drawTriangles index range");
            return;
        }
        let Some(index_count) = i32::try_from(num_indices).ok() else {
            log::warn!("Ignoring WebGL drawTriangles with too many indices");
            return;
        };
        let Some(index_offset) = first_index
            .checked_mul(std::mem::size_of::<u16>())
            .and_then(|offset| i32::try_from(offset).ok())
        else {
            log::warn!("Ignoring WebGL drawTriangles with an oversized index offset");
            return;
        };
        let vertex_formats = std::array::from_fn(|index| {
            self.vertex_attributes[index].as_ref().map(|attribute| match attribute.format {
                ruffle_render::backend::Context3DVertexBufferFormat::Float1 => {
                    naga_agal::VertexAttributeFormat::Float1
                }
                ruffle_render::backend::Context3DVertexBufferFormat::Float2 => {
                    naga_agal::VertexAttributeFormat::Float2
                }
                ruffle_render::backend::Context3DVertexBufferFormat::Float3 => {
                    naga_agal::VertexAttributeFormat::Float3
                }
                ruffle_render::backend::Context3DVertexBufferFormat::Float4 => {
                    naga_agal::VertexAttributeFormat::Float4
                }
                ruffle_render::backend::Context3DVertexBufferFormat::Bytes4 => {
                    naga_agal::VertexAttributeFormat::Bytes4
                }
            })
        });
        let program = match shader_module.create_program(&vertex_formats) {
            Ok(program) => program,
            Err(error) => {
                log::error!("{error}");
                return;
            }
        };
        let Some(back) = self.back.as_ref() else {
            log::warn!("Ignoring WebGL drawTriangles before configureBackBuffer");
            return;
        };

        self.gl.bind_framebuffer(Gl::FRAMEBUFFER, Some(&back.framebuffer));
        self.gl
            .viewport(0, 0, self.width as i32, self.height as i32);
        self.gl.color_mask(true, true, true, true);
        self.gl.disable(Gl::SCISSOR_TEST);
        self.gl.disable(Gl::CULL_FACE);
        self.gl.disable(Gl::DEPTH_TEST);
        self.gl.disable(Gl::BLEND);
        gl2.bind_vertex_array(Some(vertex_array));
        self.gl.use_program(Some(&program));

        for (index, attribute) in self.vertex_attributes.iter().enumerate() {
            let index = index as u32;
            let Some(attribute) = attribute else {
                self.gl.disable_vertex_attrib_array(index);
                continue;
            };
            let Some(buffer) = attribute.buffer.buffer.as_ref() else {
                self.gl.use_program(None);
                gl2.bind_vertex_array(None);
                log::warn!("Ignoring WebGL drawTriangles with a disposed vertex buffer");
                return;
            };
            let Some(stride) = (attribute.buffer.data_32_per_vertex as i32).checked_mul(4) else {
                self.gl.use_program(None);
                gl2.bind_vertex_array(None);
                log::warn!("Ignoring WebGL drawTriangles with an invalid vertex stride");
                return;
            };
            let Some(offset) = attribute
                .offset
                .checked_mul(4)
                .and_then(|offset| i32::try_from(offset).ok())
            else {
                self.gl.use_program(None);
                gl2.bind_vertex_array(None);
                log::warn!("Ignoring WebGL drawTriangles with an invalid vertex offset");
                return;
            };
            let (size, kind, normalized) = match attribute.format {
                ruffle_render::backend::Context3DVertexBufferFormat::Float1 => {
                    (1, Gl::FLOAT, false)
                }
                ruffle_render::backend::Context3DVertexBufferFormat::Float2 => {
                    (2, Gl::FLOAT, false)
                }
                ruffle_render::backend::Context3DVertexBufferFormat::Float3 => {
                    (3, Gl::FLOAT, false)
                }
                ruffle_render::backend::Context3DVertexBufferFormat::Float4 => {
                    (4, Gl::FLOAT, false)
                }
                ruffle_render::backend::Context3DVertexBufferFormat::Bytes4 => {
                    (4, Gl::UNSIGNED_BYTE, true)
                }
            };
            self.gl.bind_buffer(Gl::ARRAY_BUFFER, Some(buffer));
            self.gl
                .vertex_attrib_pointer_with_i32(index, size, kind, normalized, stride, offset);
            self.gl.enable_vertex_attrib_array(index);
        }

        self.gl
            .bind_buffer(Gl::ELEMENT_ARRAY_BUFFER, Some(index_gl_buffer));
        let stencil_test_enabled = self.gl.is_enabled(Gl::STENCIL_TEST);
        self.gl.disable(Gl::STENCIL_TEST);
        self.gl.draw_elements_with_i32(
            Gl::TRIANGLES,
            index_count,
            Gl::UNSIGNED_SHORT,
            index_offset,
        );
        if stencil_test_enabled {
            self.gl.enable(Gl::STENCIL_TEST);
        }
        self.gl.use_program(None);
        gl2.bind_vertex_array(None);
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
        Box::new(WebGlIndexBuffer {
            gl: self.gl.clone(),
            buffer: None,
            num_indices: 0,
            size_bytes: 0,
        })
    }

    fn disposed_vertex_buffer_handle(&self) -> Rc<dyn VertexBuffer> {
        Rc::new(WebGlVertexBuffer {
            gl: self.gl.clone(),
            buffer: None,
            num_vertices: 0,
            data_32_per_vertex: 0,
            size_bytes: 0,
        })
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
        usage: BufferUsage,
        num_indices: u32,
    ) -> Box<dyn IndexBuffer> {
        let mut buffer = self.gl.create_buffer();
        let size_bytes = (num_indices as usize).checked_mul(std::mem::size_of::<u16>());
        let mut allocation_failed = false;
        if let (Some(gl_buffer), Some(size_bytes)) = (&buffer, size_bytes) {
            if let Ok(size) = i32::try_from(size_bytes) {
                let previous_element_buffer = self
                    .gl
                    .get_parameter(Gl::ELEMENT_ARRAY_BUFFER_BINDING)
                    .ok()
                    .and_then(|value| value.dyn_into::<WebGlBuffer>().ok());
                self.gl
                    .bind_buffer(Gl::ELEMENT_ARRAY_BUFFER, Some(gl_buffer));
                self.gl.buffer_data_with_i32(
                    Gl::ELEMENT_ARRAY_BUFFER,
                    size,
                    match usage {
                        BufferUsage::StaticDraw => Gl::STATIC_DRAW,
                        BufferUsage::DynamicDraw => Gl::DYNAMIC_DRAW,
                    },
                );
                self.gl
                    .bind_buffer(Gl::ELEMENT_ARRAY_BUFFER, previous_element_buffer.as_ref());
            } else {
                log::error!("Stage3D index buffer exceeds the WebGL size limit");
                self.gl.delete_buffer(Some(gl_buffer));
                allocation_failed = true;
            }
        } else {
            log::error!("WebGL could not create Stage3D index buffer");
            allocation_failed = true;
        }
        if allocation_failed {
            buffer = None;
        }

        Box::new(WebGlIndexBuffer {
            gl: self.gl.clone(),
            buffer,
            num_indices,
            size_bytes: size_bytes.unwrap_or(0),
        })
    }

    fn create_vertex_buffer(
        &mut self,
        usage: BufferUsage,
        num_vertices: u32,
        data_32_per_vertex: u8,
    ) -> Rc<dyn VertexBuffer> {
        let mut buffer = self.gl.create_buffer();
        let size_bytes = (num_vertices as usize)
            .checked_mul(data_32_per_vertex as usize)
            .and_then(|size| size.checked_mul(std::mem::size_of::<f32>()));
        let mut allocation_failed = false;
        if let (Some(gl_buffer), Some(size_bytes)) = (&buffer, size_bytes) {
            if let Ok(size) = i32::try_from(size_bytes) {
                let previous_array_buffer = self
                    .gl
                    .get_parameter(Gl::ARRAY_BUFFER_BINDING)
                    .ok()
                    .and_then(|value| value.dyn_into::<WebGlBuffer>().ok());
                self.gl.bind_buffer(Gl::ARRAY_BUFFER, Some(gl_buffer));
                self.gl.buffer_data_with_i32(
                    Gl::ARRAY_BUFFER,
                    size,
                    match usage {
                        BufferUsage::StaticDraw => Gl::STATIC_DRAW,
                        BufferUsage::DynamicDraw => Gl::DYNAMIC_DRAW,
                    },
                );
                self.gl
                    .bind_buffer(Gl::ARRAY_BUFFER, previous_array_buffer.as_ref());
            } else {
                log::error!("Stage3D vertex buffer exceeds the WebGL size limit");
                self.gl.delete_buffer(Some(gl_buffer));
                allocation_failed = true;
            }
        } else {
            log::error!("WebGL could not create Stage3D vertex buffer");
            allocation_failed = true;
        }
        if allocation_failed {
            buffer = None;
        }

        Rc::new(WebGlVertexBuffer {
            gl: self.gl.clone(),
            buffer,
            num_vertices,
            data_32_per_vertex,
            size_bytes: size_bytes.unwrap_or(0),
        })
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
        let vertex_shader = naga_agal::parse_bytecode(&vertex_shader_agal)?;
        let fragment_shader = naga_agal::parse_bytecode(&fragment_shader_agal)?;
        *module.borrow_mut() = Some(Rc::new(WebGlShaderModule {
            gl: self.gl.clone(),
            vertex_shader,
            fragment_shader,
            programs: RefCell::new(HashMap::new()),
        }));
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
            Context3DCommand::SetShaders { module } => {
                self.shader_module = module.and_then(|module| {
                    Rc::<dyn Any>::downcast::<WebGlShaderModule>(module).ok()
                });
            }
            Context3DCommand::SetVertexBufferAt {
                index,
                buffer,
                buffer_offset,
            } => {
                let Some(slot) = self.vertex_attributes.get_mut(index as usize) else {
                    log::warn!("Ignoring out-of-range WebGL Stage3D vertex attribute {index}");
                    return;
                };
                *slot = buffer.and_then(|(buffer, format)| {
                    Rc::<dyn Any>::downcast::<WebGlVertexBuffer>(buffer)
                        .ok()
                        .map(|buffer| WebGlVertexAttribute {
                            buffer,
                            format,
                            offset: buffer_offset,
                        })
                });
            }
            Context3DCommand::DisposeVertexBuffer { buffer } => {
                let buffer_ptr = Rc::as_ptr(&buffer) as *const ();
                for attribute in &mut self.vertex_attributes {
                    if attribute.as_ref().is_some_and(|attribute| {
                        Rc::as_ptr(&attribute.buffer) as *const () == buffer_ptr
                    }) {
                        *attribute = None;
                    }
                }
            }
            Context3DCommand::DrawTriangles {
                index_buffer,
                first_index,
                num_triangles,
            } => {
                self.draw_triangles(index_buffer, first_index, num_triangles);
            }
            Context3DCommand::UploadToIndexBuffer {
                buffer,
                start_offset,
                data,
            } => {
                if data.is_empty() {
                    return;
                }
                let buffer: &mut WebGlIndexBuffer =
                    <dyn Any>::downcast_mut(buffer).expect("WebGL Context3D received a foreign index buffer");
                let Some(gl_buffer) = &buffer.buffer else {
                    log::warn!("Ignoring upload to disposed WebGL index buffer");
                    return;
                };
                let Some(byte_offset) = start_offset.checked_mul(std::mem::size_of::<u16>()) else {
                    log::warn!("Ignoring WebGL index upload with an oversized offset");
                    return;
                };
                if byte_offset > buffer.size_bytes || data.len() > buffer.size_bytes - byte_offset {
                    log::warn!("Ignoring out-of-range WebGL index buffer upload");
                    return;
                }
                let Ok(byte_offset) = i32::try_from(byte_offset) else {
                    log::warn!("Ignoring WebGL index upload with an oversized offset");
                    return;
                };
                let previous_element_buffer = self
                    .gl
                    .get_parameter(Gl::ELEMENT_ARRAY_BUFFER_BINDING)
                    .ok()
                    .and_then(|value| value.dyn_into::<WebGlBuffer>().ok());
                self.gl
                    .bind_buffer(Gl::ELEMENT_ARRAY_BUFFER, Some(gl_buffer));
                self.gl.buffer_sub_data_with_i32_and_u8_array(
                    Gl::ELEMENT_ARRAY_BUFFER,
                    byte_offset,
                    data,
                );
                self.gl
                    .bind_buffer(Gl::ELEMENT_ARRAY_BUFFER, previous_element_buffer.as_ref());
            }
            Context3DCommand::UploadToVertexBuffer {
                buffer,
                start_vertex,
                data32_per_vertex,
                data,
            } => {
                if data.is_empty() {
                    return;
                }
                let buffer: Rc<WebGlVertexBuffer> = Rc::<dyn Any>::downcast(buffer.clone())
                    .expect("WebGL Context3D received a foreign vertex buffer");
                let Some(gl_buffer) = &buffer.buffer else {
                    log::warn!("Ignoring upload to disposed WebGL vertex buffer");
                    return;
                };
                if data32_per_vertex != buffer.data_32_per_vertex {
                    log::warn!("Ignoring WebGL vertex upload with mismatched data32PerVertex");
                    return;
                }
                let byte_stride = (data32_per_vertex as usize) * std::mem::size_of::<f32>();
                let Some(byte_offset) = start_vertex.checked_mul(byte_stride) else {
                    log::warn!("Ignoring WebGL vertex upload with an oversized offset");
                    return;
                };
                if byte_offset > buffer.size_bytes || data.len() > buffer.size_bytes - byte_offset {
                    log::warn!("Ignoring out-of-range WebGL vertex buffer upload");
                    return;
                }
                let Ok(byte_offset) = i32::try_from(byte_offset) else {
                    log::warn!("Ignoring WebGL vertex upload with an oversized offset");
                    return;
                };
                let previous_array_buffer = self
                    .gl
                    .get_parameter(Gl::ARRAY_BUFFER_BINDING)
                    .ok()
                    .and_then(|value| value.dyn_into::<WebGlBuffer>().ok());
                self.gl.bind_buffer(Gl::ARRAY_BUFFER, Some(gl_buffer));
                self.gl.buffer_sub_data_with_i32_and_u8_array(Gl::ARRAY_BUFFER, byte_offset, data);
                self.gl
                    .bind_buffer(Gl::ARRAY_BUFFER, previous_array_buffer.as_ref());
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
