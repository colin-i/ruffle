var stage3d = Stage.stage3Ds[0];
trace("Context3D before request is null: " + (stage3d.context3D == null));

stage3d.requestContext3D();
_root.onEnterFrame = function() {
    var context3D = Stage.stage3Ds[0].context3D;
    if (context3D != null) {
        trace("Context3D after request: " + typeof context3D);
        context3D.configureBackBuffer(100, 100, 0);
        context3D.clear(0.1, 0.2, 0.3, 1);
        context3D.setCulling("back");
        context3D.setColorMask(true, true, true, true);
        context3D.setDepthTest(true, "lessEqual");
        context3D.setBlendFactors("one", "zero");
        var vertexBuffer = context3D.createVertexBuffer(3, 5);
        var indexBuffer = context3D.createIndexBuffer(3);
        trace("VertexBuffer3D: " + typeof vertexBuffer);
        trace("IndexBuffer3D: " + typeof indexBuffer);
        var program = context3D.createProgram();
        trace("Program3D: " + typeof program);
        trace("Program3D upload: " + typeof program.upload);
        vertexBuffer.uploadFromVector([
            -1, -1, 0, 0, 1,
             1, -1, 0, 1, 1,
             0,  1, 0, 0.5, 0
        ], 0, 3);
        indexBuffer.uploadFromVector([0, 1, 2], 0, 3);
        trace("Buffer uploads: ok");
        // AGAL v1: mov op, va0; mov v0, va1
        var vertexShader = [
            160, 1, 0, 0, 0, 161, 0,
            0, 0, 0, 0, 0, 0, 15, 3, 0, 0, 0, 228, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 15, 4, 1, 0, 0, 228, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0
        ];
        // AGAL v1: tex ft0, v0, fs0; mul ft1, ft0, fc0; mov oc, ft1
        var fragmentShader = [
            160, 1, 0, 0, 0, 161, 1,
            40, 0, 0, 0, 0, 0, 15, 2,
            0, 0, 0, 228, 4, 0, 0, 0,
            0, 0, 0, 0, 5, 0, 0, 0,
            3, 0, 0, 0, 1, 0, 15, 2,
            0, 0, 0, 228, 2, 0, 0, 0,
            0, 0, 0, 228, 1, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 15, 3,
            1, 0, 0, 228, 2, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0
        ];
        program.upload(vertexShader, fragmentShader);
        trace("Program3D shaders uploaded: ok");
        context3D.setProgramConstantsFromVector("fragment", 0, [1, 1, 1, 1], 1);
        trace("Program constants: ok");
        var texture = context3D.createTexture(2, 2, "bgra", false, 0);
        var textureSource = new BitmapData(2, 2, false, 0xFFFF00FF);
        texture.uploadFromBitmapData(textureSource);
        context3D.setTextureAt(0, texture);
        trace("Texture upload and binding: ok");
        context3D.setSamplerStateAt(0, "clamp", "nearest", "mipnone");
        trace("Sampler state: ok");
        var renderTexture = context3D.createTexture(100, 100, "bgra", true, 0);
        context3D.setRenderToTexture(renderTexture, false, 0, 0);
        trace("Render target: ok");
        context3D.setProgram(program);
        context3D.setVertexBufferAt(0, vertexBuffer, 0, "float3");
        context3D.setVertexBufferAt(1, vertexBuffer, 3, "float2");
        context3D.drawTriangles(indexBuffer, 0, 1);
        trace("Program, vertex binding, and triangle draw: ok");
        context3D.setRenderToBackBuffer();
        trace("Back buffer restored: ok");
        context3D.setTextureAt(0, renderTexture);
        context3D.drawTriangles(indexBuffer, 0, 1);
        trace("Render texture sampled: ok");
        context3D.present();
        trace("Context3D state and frame calls: ok");
        _root.onEnterFrame = null;
    }
};
