var stage3d = Stage.stage3Ds[0];
stage3d.requestContext3D();

_root.onEnterFrame = function() {
    var context3D = stage3d.context3D;
    if (context3D != null) {
        trace(typeof(context3D));
        context3D.configureBackBuffer(100, 100, 0, true);
        context3D.clear(0, 0, 1, 1, 1, 0, 3);

        var vertexBuffer = context3D.createVertexBuffer(3, 7);
        vertexBuffer.uploadFromVector(new Array(-0.75, -0.75, 0, 1, 0, 1, 1, 0.75, -0.75, 0, 1, 0, 1, 1, 0, 0.75, 0, 1, 0, 1, 1), 0, 3);
        var indexBuffer = context3D.createIndexBuffer(3);
        indexBuffer.uploadFromVector(new Array(0, 2, 1), 0, 3);
        trace("Stage3D vertex and index buffer uploads completed");
        var program = context3D.createProgram();
        var vertexShader = new Array(
            160, 1, 0, 0, 0, 161, 0,
            24, 0, 0, 0, 0, 0, 15, 3, 0, 0, 0, 228, 0, 0, 0, 0,
            0, 0, 0, 228, 1, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 15, 4, 1, 0, 0, 228, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0
        );
        var fragmentShader = new Array(
            160, 1, 0, 0, 0, 161, 1,
            3, 0, 0, 0, 0, 0, 15, 3,
            0, 0, 0, 228, 4, 0, 0, 0,
            0, 0, 0, 228, 1, 0, 0, 0
        );
        program.upload(vertexShader, fragmentShader);
        context3D.setProgram(program);
        context3D.setProgramConstantsFromVector("vertex", 0, new Array(
            0.5, 0, 0, 0,
            0, 0.5, 0, 0,
            0, 0, 1, 0,
            0, 0, 0, 1
        ));
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(1, 1, 1, 1));
        context3D.setVertexBufferAt(0, vertexBuffer, 0, "float3");
        context3D.setVertexBufferAt(1, vertexBuffer, 3, "float4");
        context3D.setCulling("back");
        context3D.drawTriangles(indexBuffer, 0, 1);
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(0, 0, 1, 1));
        indexBuffer.uploadFromVector(new Array(0, 1, 2), 0, 3);
        context3D.drawTriangles(indexBuffer, 0, 1);
        context3D.setCulling("none");
        context3D.setColorMask(true, false, false, false);
        context3D.setBlendFactors("sourceAlpha", "oneMinusSourceAlpha");
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(0.5, 0, 0, 0.5));
        indexBuffer.uploadFromVector(new Array(0, 2, 1), 0, 3);
        context3D.drawTriangles(indexBuffer, 0, 1);
        context3D.clear(0, 0, 1, 1, 1, 0, 3);
        context3D.setColorMask(true, true, true, true);
        context3D.setBlendFactors("one", "zero");
        context3D.setDepthTest(true, "lessEqual");
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(1, 0, 0, 1));
        vertexBuffer.uploadFromVector(new Array(
            -0.75, -0.75, -0.5, 1, 0, 1, 1,
             0.75, -0.75, -0.5, 1, 0, 1, 1,
             0,     0.75, -0.5, 1, 0, 1, 1
        ), 0, 3);
        context3D.drawTriangles(indexBuffer, 0, 1);
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(0, 1, 0, 1));
        vertexBuffer.uploadFromVector(new Array(
            -0.75, -0.75, 0.5, 1, 0, 1, 1,
             0.75, -0.75, 0.5, 1, 0, 1, 1,
             0,     0.75, 0.5, 1, 0, 1, 1
        ), 0, 3);
        context3D.drawTriangles(indexBuffer, 0, 1);
        context3D.clear(0, 0, 1, 1, 1, 0, 3);
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(1, 0, 0, 1));
        context3D.setScissorRectangle(new flash.geom.Rectangle(0, 0, 45, 100));
        context3D.drawTriangles(indexBuffer, 0, 1);
        context3D.clear(0, 0, 1, 1, 1, 0, 3);
        context3D.setScissorRectangle(null);
        var texture = context3D.createTexture(2, 2, "bgra", false, 0);
        texture.uploadFromBitmapData(new flash.display.BitmapData(2, 2, false, 0xFF00FF00));
        context3D.setTextureAt(0, texture);
        var textureProgram = context3D.createProgram();
        var textureVertexShader = new Array(
            160, 1, 0, 0, 0, 161, 0,
            0, 0, 0, 0, 0, 0, 15, 3, 0, 0, 0, 228, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 15, 4, 2, 0, 0, 228, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0
        );
        var textureFragmentShader = new Array(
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
        textureProgram.upload(textureVertexShader, textureFragmentShader);
        context3D.setProgram(textureProgram);
        context3D.setSamplerStateAt(0, "clamp", "nearest", "mipnone");
        context3D.setVertexBufferAt(2, vertexBuffer, 3, "float2");
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(1, 1, 1, 1));
        context3D.drawTriangles(indexBuffer, 0, 1);
        context3D.clear(0, 0, 1, 1, 1, 0, 3);
        var cubeTexture = context3D.createCubeTexture(2, "bgra", false, 0);
        var cubeFaceColors = new Array(0xFFFF0000, 0xFF00FF00, 0xFF0000FF, 0xFFFFFF00, 0xFFFF00FF, 0xFF00FFFF);
        for (var cubeFace = 0; cubeFace < 6;) {
            cubeTexture.uploadFromBitmapData(
                new flash.display.BitmapData(2, 2, false, cubeFaceColors[cubeFace]),
                cubeFace,
                0
            );
            cubeFace++;
        }
        context3D.setTextureAt(0, cubeTexture);
        var cubeFragmentShader = new Array();
        for (var shaderByte = 0; shaderByte < textureFragmentShader.length;) {
            cubeFragmentShader[shaderByte] = textureFragmentShader[shaderByte];
            shaderByte++;
        }
        cubeFragmentShader[28] = 16;
        var cubeProgram = context3D.createProgram();
        cubeProgram.upload(textureVertexShader, cubeFragmentShader);
        context3D.setProgram(cubeProgram);
        context3D.setSamplerStateAt(0, "clamp", "nearest", "mipnone");
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(1, 1, 1, 1));
        context3D.drawTriangles(indexBuffer, 0, 1);
        var renderTexture = context3D.createTexture(100, 100, "bgra", true, 0);
        context3D.setRenderToTexture(renderTexture, true, 4, 0);
        context3D.clear(0, 0, 0, 1, 1, 0, 3);
        context3D.setProgram(program);
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(1, 1, 0, 1));
        vertexBuffer.uploadFromVector(new Array(
            -0.75, -0.75, 0, 1, 1, 1, 1,
             0.75, -0.75, 0, 1, 1, 1, 1,
             0,     0.75, 0, 1, 1, 1, 1
        ), 0, 3);
        context3D.drawTriangles(indexBuffer, 0, 1);
        context3D.setRenderToBackBuffer();
        context3D.setTextureAt(0, renderTexture);
        context3D.setProgram(textureProgram);
        context3D.setSamplerStateAt(0, "clamp", "nearest", "mipnone");
        var textureCoordinates = context3D.createVertexBuffer(3, 2);
        textureCoordinates.uploadFromVector(new Array(
            0.5, 0.5,
            0.5, 0.5,
            0.5, 0.5
        ), 0, 3);
        context3D.setVertexBufferAt(2, textureCoordinates, 0, "float2");
        context3D.drawTriangles(indexBuffer, 0, 1);
        var compressedTexture = context3D.createTexture(4, 4, "compressedAlpha", false, 0);
        var compressedAtf = new flash.utils.ByteArray();
        var compressedAtfBytes = new Array(65, 84, 70, 0, 0, 0, 5, 2, 2, 2);
        var compressedMipBlocks = new Array(
            new Array(255, 255, 0, 0, 0, 0, 0, 0, 0, 248, 0, 248, 0, 0, 0, 0),
            new Array(255, 255, 0, 0, 0, 0, 0, 0, 224, 7, 224, 7, 0, 0, 0, 0)
        );
        for (var mipLevel = 0; mipLevel < compressedMipBlocks.length;) {
            compressedAtfBytes.push(0, 0, 16);
            for (var blockByte = 0; blockByte < 16;) {
                compressedAtfBytes.push(compressedMipBlocks[mipLevel][blockByte]);
                blockByte++;
            }
            compressedAtfBytes.push(0, 0, 0, 0, 0, 0, 0, 0, 0);
            mipLevel++;
        }
        for (var atfByte = 0; atfByte < compressedAtfBytes.length;) {
            compressedAtf.writeByte(compressedAtfBytes[atfByte]);
            atfByte++;
        }
        compressedTexture.uploadCompressedTextureFromByteArray(compressedAtf, 0);
        context3D.setTextureAt(0, compressedTexture);
        context3D.setProgram(textureProgram);
        context3D.setSamplerStateAt(0, "clamp", "nearest", "mipnearest");
        context3D.setDepthTest(false, "always");
        textureCoordinates.uploadFromVector(new Array(0, 0, 40, 0, 20, 40), 0, 3);
        context3D.drawTriangles(indexBuffer, 0, 1);
        context3D.clear(0, 0, 1, 1, 1, 0, 7);
        context3D.setRenderToBackBuffer();
        context3D.setProgram(program);
        context3D.setDepthTest(false, "always");
        context3D.setStencilReferenceValue(1);
        context3D.setStencilActions("frontAndBack", "always", "set", "keep", "keep");
        context3D.setColorMask(false, false, false, false);
        context3D.drawTriangles(indexBuffer, 0, 1);
        context3D.setColorMask(true, true, true, true);
        context3D.setStencilReferenceValue(0);
        context3D.setStencilActions("frontAndBack", "equal", "keep", "keep", "keep");
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(1, 0, 0, 1));
        context3D.drawTriangles(indexBuffer, 0, 1);
        context3D.setStencilReferenceValue(1);
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(0, 1, 0, 1));
        context3D.drawTriangles(indexBuffer, 0, 1);
        context3D.configureBackBuffer(100, 100, 4, true);
        context3D.clear(0, 0, 1, 1, 1, 0, 7);
        context3D.setStencilActions("none", "always", "keep", "keep", "keep");
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(0, 1, 0, 1));
        context3D.drawTriangles(indexBuffer, 0, 1);
        trace("Stage3D triangle draw completed");
        context3D.present();
        trace("Stage3D clear and present completed");
        _root.onEnterFrame = null;
    }
};
