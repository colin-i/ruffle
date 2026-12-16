var stage3d = Stage.stage3Ds[0];
trace("Context3D before request is null: " + (stage3d.context3D == null));
stage3d.x = 0;
stage3d.y = 0;
stage3d.visible = false;
var stage3dProperties = stage3d.x == 0;
stage3dProperties = stage3d.y == 0 && stage3dProperties;
stage3dProperties = !stage3d.visible && stage3dProperties;
stage3d.visible = true;
trace("Stage3D properties: " + stage3dProperties);

stage3d.requestContext3D();
_root.onEnterFrame = function() {
    var context3D = Stage.stage3Ds[0].context3D;
    if (context3D != null) {
        trace("Context3D after request: " + typeof(context3D));
        context3D.configureBackBuffer(550, 400, 0);
        trace("Context3D profile: " + context3D.profile);
        trace("Back buffer size: " + context3D.backBufferWidth + "x" + context3D.backBufferHeight);
        context3D.clear(0, 0, 1, 1);
        context3D.setCulling("none");
        context3D.setColorMask(true, true, true, true);
        context3D.setDepthTest(true, "lessEqual");
        context3D.setBlendFactors("one", "zero");
        var vertexBuffer = context3D.createVertexBuffer(3, 9);
        var indexBuffer = context3D.createIndexBuffer(3);
        trace("VertexBuffer3D: " + typeof(vertexBuffer));
        trace("IndexBuffer3D: " + typeof(indexBuffer));
        var program = context3D.createProgram();
        trace("Program3D: " + typeof(program));
        trace("Program3D upload: " + typeof(program.upload));
        vertexBuffer.uploadFromVector(new Array(
            -1, -1, 0, 1, 0, 0, 1, 0, 1,
             1, -1, 0, 0, 1, 0, 1, 1, 1,
             0,  1, 0, 0, 0, 1, 1, 0.5, 0
        ), 0, 3);
        indexBuffer.uploadFromVector(new Array(0, 1, 2), 0, 3);
        trace("Buffer uploads: ok");
        // AGAL v1: mov op, va0; mov v0, va2
        var textureVertexShader = new Array(
            160, 1, 0, 0, 0, 161, 0,
            0, 0, 0, 0, 0, 0, 15, 3, 0, 0, 0, 228, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 15, 4, 2, 0, 0, 228, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0
        );
        // AGAL v1: tex ft0, v0, fs0; mul ft1, ft0, fc0; mov oc, ft1
        var fragmentShader = new Array(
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
        );
        program.upload(textureVertexShader, fragmentShader);
        trace("Program3D shaders uploaded: ok");
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(1, 1, 1, 1), 1);
        trace("Program constants: ok");
        var shortConstantsCaught = false;
        try {
            context3D.setProgramConstantsFromVector("fragment", 0, new Array(1, 1, 1), 1);
        } catch (error) {
            shortConstantsCaught = true;
        }
        trace("Short program constants rejected: " + shortConstantsCaught);
        var invalidConstantRegisterCaught = false;
        try {
            context3D.setProgramConstantsFromVector("vertex", 128, new Array(1, 0, 0, 0), 1);
        } catch (error) {
            invalidConstantRegisterCaught = true;
        }
        trace("Out-of-range program constants rejected: " + invalidConstantRegisterCaught);
        var constantMatrix = new Object();
        constantMatrix.rawData = new Array(
            1, 0, 0, 0,
            0, 1, 0, 0,
            0, 0, 1, 0,
            0, 0, 0, 1
        );
        context3D.setProgramConstantsFromMatrix("vertex", 1, constantMatrix, false);
        trace("Program matrix constants: ok");
        var texture = context3D.createTexture(2, 2, "bgra", false, 0);
        var textureSource = new flash.display.BitmapData(2, 2, false, 0xFFFF00FF);
        texture.uploadFromBitmapData(textureSource);
        context3D.setTextureAt(0, texture);
        trace("Texture upload and binding: ok");
        var invalidTextureSamplerCaught = false;
        try {
            context3D.setTextureAt(8, texture);
        } catch (error) {
            invalidTextureSamplerCaught = true;
        }
        trace("Invalid texture sampler rejected: " + invalidTextureSamplerCaught);
        var invalidSamplerStateCaught = false;
        try {
            context3D.setSamplerStateAt(-1, "clamp", "nearest", "mipnone");
        } catch (error) {
            invalidSamplerStateCaught = true;
        }
        trace("Invalid sampler state index rejected: " + invalidSamplerStateCaught);
        var rectangleTexture = context3D.createRectangleTexture(2, 2, "bgra", false);
        rectangleTexture.uploadFromBitmapData(textureSource);
        context3D.setTextureAt(0, rectangleTexture);
        context3D.setTextureAt(0, texture);
        trace("Rectangle texture creation, upload, and binding: ok");
        var cubeTexture = context3D.createCubeTexture(2, "bgra", false, 0);
        for (var side = 0; side < 6; side++) {
            cubeTexture.uploadFromBitmapData(textureSource, side, 0);
        }
        var invalidCubeSurfaceCaught = false;
        try {
            context3D.setRenderToTexture(cubeTexture, false, 0, 6);
        } catch (error) {
            invalidCubeSurfaceCaught = true;
        }
        trace("Invalid cube surface rejected: " + invalidCubeSurfaceCaught);
        var invalidTextureSurfaceCaught = false;
        try {
            context3D.setRenderToTexture(texture, false, 0, 1);
        } catch (error) {
            invalidTextureSurfaceCaught = true;
        }
        trace("Invalid 2D texture surface rejected: " + invalidTextureSurfaceCaught);
        context3D.setTextureAt(0, cubeTexture);
        trace("Cube texture creation, face uploads, and binding: ok");
        context3D.setSamplerStateAt(0, "clamp", "nearest", "mipnone");
        trace("Sampler state: ok");
        context3D.setSamplerStateAt(0, "clamp", "anisotropic4x", "mipnone");
        trace("Anisotropic sampler state: ok");
        context3D.setSamplerStateAt(0, "clamp", "nearest", "mipnone");
        var cubeProgram = context3D.createProgram();
        var cubeFragmentShader = new Array();
        for (var shaderByte = 0; shaderByte < fragmentShader.length; shaderByte++) {
            cubeFragmentShader[shaderByte] = fragmentShader[shaderByte];
        }
        // AGAL sampler dimension token: change 2D to cube.
        cubeFragmentShader[28] = 16;
        cubeProgram.upload(textureVertexShader, cubeFragmentShader);
        context3D.setProgram(cubeProgram);
        context3D.setVertexBufferAt(0, vertexBuffer, 0, "float3");
        context3D.setVertexBufferAt(2, vertexBuffer, 7, "float2");
        context3D.drawTriangles(indexBuffer, 0, 1);
        trace("Cube texture sampled: ok");
        context3D.setTextureAt(0, texture);
        context3D.setProgram(program);
        var renderTexture = context3D.createTexture(100, 100, "bgra", true, 0);
        context3D.setRenderToTexture(renderTexture, false, 0, 0);
        context3D.setScissorRectangle(new flash.geom.Rectangle(0, 0, 100, 100));
        trace("Scissor rectangle: ok");
        context3D.clear(0, 0, 1, 1);
        trace("Render target: ok");
        context3D.setProgram(program);
        context3D.setVertexBufferAt(0, vertexBuffer, 0, "float3");
        context3D.setVertexBufferAt(2, vertexBuffer, 7, "float2");
        context3D.drawTriangles(indexBuffer, 0, 1);
        trace("Program, vertex binding, and triangle draw: ok");
        context3D.setRenderToBackBuffer();
        context3D.setScissorRectangle(null);
        trace("Scissor reset: ok");
        context3D.clear(0, 0, 1, 1);
        trace("Back buffer restored: ok");
        context3D.setStencilActions("frontAndBack", "always", "keep", "keep", "keep");
        context3D.setStencilReferenceValue(0, 255, 255);
        trace("Stencil state: ok");
        var colorProgram = context3D.createProgram();
        var colorVertexShader = new Array(
            160, 1, 0, 0, 0, 161, 0,
            0, 0, 0, 0, 0, 0, 15, 3, 0, 0, 0, 228, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 15, 4, 1, 0, 0, 228, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0
        );
        var colorFragmentShader = new Array(
            160, 1, 0, 0, 0, 161, 1,
            0, 0, 0, 0, 0, 0, 15, 3,
            0, 0, 0, 228, 4, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0
        );
        colorProgram.upload(colorVertexShader, colorFragmentShader);
        context3D.setProgram(colorProgram);
        context3D.setVertexBufferAt(1, vertexBuffer, 3, "float4");
        context3D.drawTriangles(indexBuffer, 0, 1);
        trace("Vertex color shader draw: ok");
        context3D.setTextureAt(0, renderTexture);
        context3D.setProgram(program);
        context3D.setVertexBufferAt(2, vertexBuffer, 7, "float2");
        context3D.drawTriangles(indexBuffer, 0, 1);
        trace("Render texture sampled: ok");
        var invalidProgram = context3D.createProgram();
        var invalidUploadCaught = false;
        try {
            invalidProgram.upload(new Array(), new Array());
        } catch (error) {
            invalidUploadCaught = true;
        }
        trace("Invalid AGAL upload throws: " + invalidUploadCaught);
        var invalidProgramSelectionCaught = false;
        try {
            context3D.setProgram(invalidProgram);
        } catch (error) {
            invalidProgramSelectionCaught = true;
        }
        trace("Selecting invalid Program3D throws: " + invalidProgramSelectionCaught);
        context3D.setProgram(program);
        context3D.drawTriangles(indexBuffer, 0, 1);
        trace("Draw after invalid upload: ok");
        var capture = new flash.display.BitmapData(550, 400, false, 0);
        context3D.drawToBitmapData(capture);
        trace("drawToBitmapData captures magenta triangle: " + (capture.getPixel(275, 200) == 0xFF00FF));
        context3D.present();
        trace("Context3D state and frame calls: ok");
        context3D.dispose();
        trace("Context3D dispose clears Stage3D context: " + (stage3d.context3D == null));
        _root.onEnterFrame = null;
    }
};
