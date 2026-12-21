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
        // CompressedAlpha ATF texture: real data repacked from circle.atf
        // (16x16, 3 mip levels: 16x16, 8x8, 4x4)
        var compressedAlphaAtfBytes = new Array(
            65, 84, 70, 0, 0, 0, 255, 3, 206, 5, 0, 0, 4, 4, 4, 3,
            0, 0, 0, 76, 93, 0, 0, 16, 0, 0, 36, 164, 144, 128, 148, 200,
            231, 221, 18, 7, 108, 184, 169, 20, 132, 108, 216, 33, 13, 78, 31, 96,
            110, 232, 104, 50, 103, 139, 120, 67, 55, 241, 98, 231, 38, 194, 170, 28,
            225, 1, 23, 115, 185, 158, 23, 246, 126, 72, 114, 171, 183, 210, 215, 82,
            13, 92, 193, 62, 110, 104, 25, 193, 119, 1, 24, 236, 125, 27, 165, 128,
            0, 0, 0, 173, 73, 73, 188, 1, 8, 0, 0, 0, 5, 0, 1, 188,
            1, 0, 16, 0, 0, 0, 74, 0, 0, 0, 128, 188, 4, 0, 1, 0,
            0, 0, 4, 0, 0, 0, 129, 188, 4, 0, 1, 0, 0, 0, 8, 0,
            0, 0, 192, 188, 4, 0, 1, 0, 0, 0, 90, 0, 0, 0, 193, 188,
            4, 0, 1, 0, 0, 0, 82, 0, 0, 0, 0, 0, 0, 0, 36, 195,
            221, 111, 3, 78, 254, 75, 177, 133, 61, 119, 118, 141, 201, 8, 87, 77,
            80, 72, 79, 84, 79, 0, 25, 0, 192, 1, 0, 3, 0, 7, 0, 128,
            32, 8, 0, 0, 4, 111, 255, 0, 1, 0, 0, 1, 0, 233, 207, 4,
            142, 17, 32, 130, 55, 22, 31, 130, 8, 112, 161, 198, 72, 245, 214, 176,
            7, 119, 248, 249, 9, 123, 153, 43, 30, 233, 117, 133, 136, 156, 163, 9,
            253, 48, 159, 195, 0, 79, 4, 32, 9, 223, 2, 16, 195, 2, 16, 195,
            164, 0, 0, 0, 58, 93, 0, 0, 16, 0, 0, 42, 165, 64, 160, 145,
            114, 229, 208, 109, 174, 159, 214, 60, 86, 114, 152, 5, 181, 150, 140, 135,
            16, 43, 72, 169, 149, 10, 102, 249, 117, 22, 139, 99, 15, 249, 66, 219,
            138, 251, 132, 51, 56, 137, 40, 247, 251, 111, 243, 86, 162, 222, 250, 0,
            0, 0, 213, 73, 73, 188, 1, 8, 0, 0, 0, 5, 0, 1, 188, 1,
            0, 16, 0, 0, 0, 74, 0, 0, 0, 128, 188, 4, 0, 1, 0, 0,
            0, 4, 0, 0, 0, 129, 188, 4, 0, 1, 0, 0, 0, 8, 0, 0,
            0, 192, 188, 4, 0, 1, 0, 0, 0, 90, 0, 0, 0, 193, 188, 4,
            0, 1, 0, 0, 0, 122, 0, 0, 0, 0, 0, 0, 0, 36, 195, 221,
            111, 3, 78, 254, 75, 177, 133, 61, 119, 118, 141, 201, 10, 87, 77, 80,
            72, 79, 84, 79, 0, 25, 0, 192, 122, 0, 3, 0, 7, 96, 0, 160,
            0, 10, 0, 0, 160, 0, 0, 0, 4, 111, 255, 0, 1, 0, 0, 1,
            0, 165, 163, 122, 79, 194, 232, 137, 144, 59, 185, 215, 204, 226, 115, 95,
            154, 148, 138, 217, 74, 204, 34, 156, 192, 7, 0, 15, 252, 43, 94, 70,
            148, 103, 88, 229, 76, 200, 16, 102, 176, 120, 198, 168, 225, 17, 17, 132,
            68, 96, 32, 2, 16, 16, 134, 24, 16, 134, 24, 20, 80, 20, 153, 227,
            7, 1, 208, 4, 48, 4, 32, 246, 28, 48, 65, 164, 16, 96, 4, 128,
            200, 0, 32, 8, 0, 128, 64, 222, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 36, 93, 0, 0, 16,
            0, 0, 28, 157, 60, 32, 67, 32, 190, 207, 6, 253, 150, 217, 210, 40,
            111, 190, 233, 122, 234, 61, 135, 14, 86, 42, 154, 80, 76, 136, 192, 0,
            0, 0, 0, 151, 73, 73, 188, 1, 8, 0, 0, 0, 5, 0, 1, 188,
            1, 0, 16, 0, 0, 0, 74, 0, 0, 0, 128, 188, 4, 0, 1, 0,
            0, 0, 2, 0, 0, 0, 129, 188, 4, 0, 1, 0, 0, 0, 4, 0,
            0, 0, 192, 188, 4, 0, 1, 0, 0, 0, 90, 0, 0, 0, 193, 188,
            4, 0, 1, 0, 0, 0, 60, 0, 0, 0, 0, 0, 0, 0, 36, 195,
            221, 111, 3, 78, 254, 75, 177, 133, 61, 119, 118, 141, 201, 8, 87, 77,
            80, 72, 79, 84, 79, 0, 25, 0, 192, 1, 0, 1, 0, 3, 0, 128,
            32, 8, 0, 0, 4, 111, 255, 0, 1, 0, 0, 1, 0, 148, 11, 160,
            137, 82, 8, 105, 0, 32, 45, 220, 0, 0, 2, 0, 0, 0, 35, 116,
            20, 180, 4, 8, 77, 241, 2, 64, 144, 0, 9, 0, 0, 0, 27, 93,
            0, 0, 16, 0, 0, 18, 128, 60, 65, 241, 251, 43, 153, 110, 134, 215,
            245, 132, 230, 52, 6, 173, 122, 87, 160, 0, 0, 0, 0, 191, 73, 73,
            188, 1, 8, 0, 0, 0, 5, 0, 1, 188, 1, 0, 16, 0, 0, 0,
            74, 0, 0, 0, 128, 188, 4, 0, 1, 0, 0, 0, 2, 0, 0, 0,
            129, 188, 4, 0, 1, 0, 0, 0, 4, 0, 0, 0, 192, 188, 4, 0,
            1, 0, 0, 0, 90, 0, 0, 0, 193, 188, 4, 0, 1, 0, 0, 0,
            100, 0, 0, 0, 0, 0, 0, 0, 36, 195, 221, 111, 3, 78, 254, 75,
            177, 133, 61, 119, 118, 141, 201, 10, 87, 77, 80, 72, 79, 84, 79, 0,
            25, 0, 192, 122, 0, 1, 0, 3, 96, 0, 160, 0, 10, 0, 0, 160,
            0, 0, 0, 4, 111, 255, 0, 1, 0, 0, 1, 0, 166, 34, 217, 141,
            172, 148, 64, 82, 8, 0, 0, 4, 3, 0, 0, 139, 82, 0, 0, 0,
            3, 0, 0, 151, 147, 232, 0, 0, 0, 16, 0, 0, 1, 6, 94, 131,
            47, 74, 8, 184, 16, 33, 4, 32, 72, 18, 2, 200, 18, 65, 148, 105,
            70, 148, 101, 132, 12, 244, 6, 33, 144, 200, 64, 124, 177, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            16, 93, 0, 0, 16, 0, 0, 72, 136, 132, 0, 32, 160, 137, 115, 152,
            0, 0, 0, 0, 145, 73, 73, 188, 1, 8, 0, 0, 0, 5, 0, 1,
            188, 1, 0, 16, 0, 0, 0, 74, 0, 0, 0, 128, 188, 4, 0, 1,
            0, 0, 0, 1, 0, 0, 0, 129, 188, 4, 0, 1, 0, 0, 0, 2,
            0, 0, 0, 192, 188, 4, 0, 1, 0, 0, 0, 90, 0, 0, 0, 193,
            188, 4, 0, 1, 0, 0, 0, 54, 0, 0, 0, 0, 0, 0, 0, 36,
            195, 221, 111, 3, 78, 254, 75, 177, 133, 61, 119, 118, 141, 201, 8, 87,
            77, 80, 72, 79, 84, 79, 0, 25, 0, 192, 1, 0, 0, 0, 1, 0,
            128, 32, 8, 0, 0, 4, 111, 255, 0, 1, 0, 0, 1, 0, 221, 125,
            14, 144, 164, 2, 250, 136, 0, 0, 0, 0, 0, 2, 22, 130, 119, 82,
            9, 179, 32, 4, 175, 44, 0, 0, 0, 13, 93, 0, 0, 16, 0, 0,
            97, 128, 45, 130, 217, 143, 0, 0, 0, 0, 179, 73, 73, 188, 1, 8,
            0, 0, 0, 5, 0, 1, 188, 1, 0, 16, 0, 0, 0, 74, 0, 0,
            0, 128, 188, 4, 0, 1, 0, 0, 0, 1, 0, 0, 0, 129, 188, 4,
            0, 1, 0, 0, 0, 2, 0, 0, 0, 192, 188, 4, 0, 1, 0, 0,
            0, 90, 0, 0, 0, 193, 188, 4, 0, 1, 0, 0, 0, 88, 0, 0,
            0, 0, 0, 0, 0, 36, 195, 221, 111, 3, 78, 254, 75, 177, 133, 61,
            119, 118, 141, 201, 10, 87, 77, 80, 72, 79, 84, 79, 0, 25, 0, 192,
            122, 0, 0, 0, 1, 96, 0, 160, 0, 10, 0, 0, 160, 0, 0, 0,
            4, 111, 255, 0, 1, 0, 0, 1, 0, 181, 34, 88, 201, 165, 196, 139,
            4, 0, 0, 0, 0, 0, 0, 165, 40, 0, 0, 8, 0, 0, 3, 249,
            136, 0, 0, 0, 0, 0, 1, 12, 175, 155, 232, 34, 4, 130, 20, 64,
            7, 106, 107, 2, 144, 36, 9, 1, 96, 83, 24, 130, 96, 213, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
        );
        var compressedAlphaAtf = new flash.utils.ByteArray();
        for (var caIndex = 0; caIndex < compressedAlphaAtfBytes.length;) {
            compressedAlphaAtf.writeByte(compressedAlphaAtfBytes[caIndex]);
            caIndex++;
        }
        var compressedAlphaTexture = context3D.createTexture(16, 16, "compressedAlpha", false, 0);
        compressedAlphaTexture.uploadCompressedTextureFromByteArray(compressedAlphaAtf, 0);
        context3D.setTextureAt(0, compressedAlphaTexture);
        context3D.setProgram(textureProgram);
        context3D.setSamplerStateAt(0, "clamp", "nearest", "mipnone");
        context3D.setDepthTest(false, "always");
        context3D.setStencilActions("none", "always", "keep", "keep", "keep");
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(1, 1, 1, 1));
        // Flat opaque interior texel (8,8) of the circle texture
        textureCoordinates.uploadFromVector(new Array(0.53125, 0.53125, 0.53125, 0.53125, 0.53125, 0.53125), 0, 3);
        context3D.drawTriangles(indexBuffer, 0, 1);
        // Transparent background corner texel (0,0)
        textureCoordinates.uploadFromVector(new Array(0.03125, 0.03125, 0.03125, 0.03125, 0.03125, 0.03125), 0, 3);
        context3D.drawTriangles(indexBuffer, 0, 1);
        context3D.setProgram(program);
        context3D.configureBackBuffer(100, 100, 4, true);
        context3D.clear(0, 0, 1, 1, 1, 0, 7);
        context3D.setStencilActions("none", "always", "keep", "keep", "keep");
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(0, 1, 0, 1));
        context3D.drawTriangles(indexBuffer, 0, 1);
        // --- Cubemaps and streaming levels ---
        context3D.configureBackBuffer(100, 100, 0, true);
        context3D.clear(0, 0, 1, 1, 1, 0, 7);

        // Compressed cubemap: six faces with distinct solid colors (JPEG-XR ATF)
        var coloredCubeAtfBytes = new Array(
            65, 84, 70, 0, 5, 32, 128, 0, 0, 1, 0, 0, 214, 73, 73, 188,
            1, 32, 0, 0, 0, 36, 195, 221, 111, 3, 78, 254, 75, 177, 133, 61,
            119, 118, 141, 201, 13, 0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 1,
            188, 1, 0, 16, 0, 0, 0, 8, 0, 0, 0, 2, 188, 4, 0, 1,
            0, 0, 0, 0, 0, 0, 0, 128, 188, 4, 0, 1, 0, 0, 0, 1,
            0, 0, 0, 129, 188, 4, 0, 1, 0, 0, 0, 1, 0, 0, 0, 130,
            188, 11, 0, 1, 0, 0, 0, 0, 0, 192, 66, 131, 188, 11, 0, 1,
            0, 0, 0, 0, 0, 192, 66, 192, 188, 4, 0, 1, 0, 0, 0, 134,
            0, 0, 0, 193, 188, 4, 0, 1, 0, 0, 0, 80, 0, 0, 0, 0,
            0, 0, 0, 87, 77, 80, 72, 79, 84, 79, 0, 17, 69, 192, 113, 0,
            0, 0, 0, 112, 0, 203, 139, 139, 140, 184, 184, 184, 203, 139, 139, 128,
            0, 1, 0, 0, 0, 8, 0, 35, 255, 255, 0, 0, 1, 1, 129, 161,
            145, 152, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1,
            3, 71, 32, 0, 0, 214, 73, 73, 188, 1, 32, 0, 0, 0, 36, 195,
            221, 111, 3, 78, 254, 75, 177, 133, 61, 119, 118, 141, 201, 13, 0, 0,
            0, 0, 0, 0, 0, 0, 8, 0, 1, 188, 1, 0, 16, 0, 0, 0,
            8, 0, 0, 0, 2, 188, 4, 0, 1, 0, 0, 0, 0, 0, 0, 0,
            128, 188, 4, 0, 1, 0, 0, 0, 1, 0, 0, 0, 129, 188, 4, 0,
            1, 0, 0, 0, 1, 0, 0, 0, 130, 188, 11, 0, 1, 0, 0, 0,
            0, 0, 192, 66, 131, 188, 11, 0, 1, 0, 0, 0, 0, 0, 192, 66,
            192, 188, 4, 0, 1, 0, 0, 0, 134, 0, 0, 0, 193, 188, 4, 0,
            1, 0, 0, 0, 80, 0, 0, 0, 0, 0, 0, 0, 87, 77, 80, 72,
            79, 84, 79, 0, 17, 69, 192, 113, 0, 0, 0, 0, 112, 0, 203, 139,
            139, 140, 184, 184, 184, 203, 139, 139, 128, 0, 1, 0, 0, 0, 8, 0,
            35, 255, 255, 0, 0, 1, 1, 128, 6, 64, 0, 0, 0, 1, 2, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 1, 3, 71, 32, 0, 0, 214, 73,
            73, 188, 1, 32, 0, 0, 0, 36, 195, 221, 111, 3, 78, 254, 75, 177,
            133, 61, 119, 118, 141, 201, 13, 0, 0, 0, 0, 0, 0, 0, 0, 8,
            0, 1, 188, 1, 0, 16, 0, 0, 0, 8, 0, 0, 0, 2, 188, 4,
            0, 1, 0, 0, 0, 0, 0, 0, 0, 128, 188, 4, 0, 1, 0, 0,
            0, 1, 0, 0, 0, 129, 188, 4, 0, 1, 0, 0, 0, 1, 0, 0,
            0, 130, 188, 11, 0, 1, 0, 0, 0, 0, 0, 192, 66, 131, 188, 11,
            0, 1, 0, 0, 0, 0, 0, 192, 66, 192, 188, 4, 0, 1, 0, 0,
            0, 134, 0, 0, 0, 193, 188, 4, 0, 1, 0, 0, 0, 80, 0, 0,
            0, 0, 0, 0, 0, 87, 77, 80, 72, 79, 84, 79, 0, 17, 69, 192,
            113, 0, 0, 0, 0, 112, 0, 203, 139, 139, 140, 184, 184, 184, 203, 139,
            139, 128, 0, 1, 0, 0, 0, 8, 0, 35, 255, 255, 0, 0, 1, 1,
            129, 161, 145, 144, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 1, 3, 71, 32, 0, 0, 214, 73, 73, 188, 1, 32, 0, 0, 0,
            36, 195, 221, 111, 3, 78, 254, 75, 177, 133, 61, 119, 118, 141, 201, 13,
            0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 1, 188, 1, 0, 16, 0,
            0, 0, 8, 0, 0, 0, 2, 188, 4, 0, 1, 0, 0, 0, 0, 0,
            0, 0, 128, 188, 4, 0, 1, 0, 0, 0, 1, 0, 0, 0, 129, 188,
            4, 0, 1, 0, 0, 0, 1, 0, 0, 0, 130, 188, 11, 0, 1, 0,
            0, 0, 0, 0, 192, 66, 131, 188, 11, 0, 1, 0, 0, 0, 0, 0,
            192, 66, 192, 188, 4, 0, 1, 0, 0, 0, 134, 0, 0, 0, 193, 188,
            4, 0, 1, 0, 0, 0, 80, 0, 0, 0, 0, 0, 0, 0, 87, 77,
            80, 72, 79, 84, 79, 0, 17, 69, 192, 113, 0, 0, 0, 0, 112, 0,
            203, 139, 139, 140, 184, 184, 184, 203, 139, 139, 128, 0, 1, 0, 0, 0,
            8, 0, 35, 255, 255, 0, 0, 1, 1, 129, 129, 129, 152, 0, 0, 1,
            2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 3, 71, 32, 0, 0,
            214, 73, 73, 188, 1, 32, 0, 0, 0, 36, 195, 221, 111, 3, 78, 254,
            75, 177, 133, 61, 119, 118, 141, 201, 13, 0, 0, 0, 0, 0, 0, 0,
            0, 8, 0, 1, 188, 1, 0, 16, 0, 0, 0, 8, 0, 0, 0, 2,
            188, 4, 0, 1, 0, 0, 0, 0, 0, 0, 0, 128, 188, 4, 0, 1,
            0, 0, 0, 1, 0, 0, 0, 129, 188, 4, 0, 1, 0, 0, 0, 1,
            0, 0, 0, 130, 188, 11, 0, 1, 0, 0, 0, 0, 0, 192, 66, 131,
            188, 11, 0, 1, 0, 0, 0, 0, 0, 192, 66, 192, 188, 4, 0, 1,
            0, 0, 0, 134, 0, 0, 0, 193, 188, 4, 0, 1, 0, 0, 0, 80,
            0, 0, 0, 0, 0, 0, 0, 87, 77, 80, 72, 79, 84, 79, 0, 17,
            69, 192, 113, 0, 0, 0, 0, 112, 0, 203, 139, 139, 140, 184, 184, 184,
            203, 139, 139, 128, 0, 1, 0, 0, 0, 8, 0, 35, 255, 255, 0, 0,
            1, 1, 128, 6, 96, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 1, 3, 71, 32, 0, 0, 214, 73, 73, 188, 1, 32, 0,
            0, 0, 36, 195, 221, 111, 3, 78, 254, 75, 177, 133, 61, 119, 118, 141,
            201, 13, 0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 1, 188, 1, 0,
            16, 0, 0, 0, 8, 0, 0, 0, 2, 188, 4, 0, 1, 0, 0, 0,
            0, 0, 0, 0, 128, 188, 4, 0, 1, 0, 0, 0, 1, 0, 0, 0,
            129, 188, 4, 0, 1, 0, 0, 0, 1, 0, 0, 0, 130, 188, 11, 0,
            1, 0, 0, 0, 0, 0, 192, 66, 131, 188, 11, 0, 1, 0, 0, 0,
            0, 0, 192, 66, 192, 188, 4, 0, 1, 0, 0, 0, 134, 0, 0, 0,
            193, 188, 4, 0, 1, 0, 0, 0, 80, 0, 0, 0, 0, 0, 0, 0,
            87, 77, 80, 72, 79, 84, 79, 0, 17, 69, 192, 113, 0, 0, 0, 0,
            112, 0, 203, 139, 139, 140, 184, 184, 184, 203, 139, 139, 128, 0, 1, 0,
            0, 0, 8, 0, 35, 255, 255, 0, 0, 1, 1, 129, 129, 129, 144, 0,
            0, 1, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 3, 71, 32
        );
        var coloredCubeAtf = new flash.utils.ByteArray();
        for (var ccIndex = 0; ccIndex < coloredCubeAtfBytes.length;) {
            coloredCubeAtf.writeByte(coloredCubeAtfBytes[ccIndex]);
            ccIndex++;
        }
        var coloredAtfCubeTexture = context3D.createCubeTexture(1, "bgra", false, 0);
        coloredAtfCubeTexture.uploadCompressedTextureFromByteArray(coloredCubeAtf, 0);
        context3D.setTextureAt(0, coloredAtfCubeTexture);
        var cubeProgram = context3D.createProgram();
        var cubeFragmentShader = new Array();
        for (var cubeShaderByte = 0; cubeShaderByte < textureFragmentShader.length;) {
            cubeFragmentShader[cubeShaderByte] = textureFragmentShader[cubeShaderByte];
            cubeShaderByte++;
        }
        cubeFragmentShader[28] = 16;
        cubeProgram.upload(textureVertexShader, cubeFragmentShader);
        context3D.setProgram(cubeProgram);
        // The fragment shader multiplies the sample by fc0; reset it to white
        // (it may still hold the green solid color from the MSAA draw above).
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(1, 1, 1, 1));
        var cubeDirectionBuffer = context3D.createVertexBuffer(3, 6, "dynamicDraw");
        context3D.setVertexBufferAt(0, cubeDirectionBuffer, 0, "float3");
        context3D.setVertexBufferAt(2, cubeDirectionBuffer, 3, "float3");
        var cubeDirections = new Array(1, 0, 0, -1, 0, 0, 0, 1, 0, 0, -1, 0, 0, 0, 1, 0, 0, -1);
        for (var sampleFace = 0; sampleFace < 6;) {
            var directionX = cubeDirections[sampleFace * 3];
            var directionY = cubeDirections[sampleFace * 3 + 1];
            var directionZ = cubeDirections[sampleFace * 3 + 2];
            cubeDirectionBuffer.uploadFromVector(new Array(
                -1, -1, 0, directionX, directionY, directionZ,
                1, -1, 0, directionX, directionY, directionZ,
                0, 1, 0, directionX, directionY, directionZ
            ), 0, 3);
            context3D.clear(0, 0, 0, 1);
            context3D.drawTriangles(indexBuffer, 0, 1);
            sampleFace++;
        }

        // Streaming levels: base mip level follows uploads
        var streamingTexture = context3D.createTexture(4, 4, "bgra", false, 1);
        streamingTexture.uploadFromBitmapData(new flash.display.BitmapData(2, 2, false, 0xFF00FF00), 1);
        context3D.setTextureAt(0, streamingTexture);
        context3D.setProgram(textureProgram);
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(1, 1, 1, 1));
        context3D.setSamplerStateAt(0, "clamp", "nearest", "mipnone");
        textureCoordinates.uploadFromVector(new Array(0.5, 0.5, 0.5, 0.5, 0.5, 0.5), 0, 3);
        context3D.setVertexBufferAt(2, textureCoordinates, 0, "float2");
        context3D.drawTriangles(indexBuffer, 0, 1);
        streamingTexture.uploadFromBitmapData(new flash.display.BitmapData(4, 4, false, 0xFFFF0000), 0);
        context3D.drawTriangles(indexBuffer, 0, 1);

        // Repeated compressed upload: a second uploadCompressedTextureFromByteArray
        // call on the same texture replaces the level 0 content (red -> green).
        // Both ATFs are version-0 RawCompressedAlpha (format 5), 4x4, single mip,
        // with one solid opaque DXT5 block (0xF800 red / 0x07E0 green).
        var repeatAtfHeader = new Array(65, 84, 70, 0, 0, 0, 5, 2, 2, 1);
        var redDxt5Block = new Array(255, 255, 0, 0, 0, 0, 0, 0, 0, 248, 0, 248, 0, 0, 0, 0);
        var greenDxt5Block = new Array(255, 255, 0, 0, 0, 0, 0, 0, 224, 7, 224, 7, 0, 0, 0, 0);
        var redAtfBytes = repeatAtfHeader.slice();
        var greenAtfBytes = repeatAtfHeader.slice();
        redAtfBytes.push(0, 0, 16);
        greenAtfBytes.push(0, 0, 16);
        for (var blockIndex = 0; blockIndex < 16;) {
            redAtfBytes.push(redDxt5Block[blockIndex]);
            greenAtfBytes.push(greenDxt5Block[blockIndex]);
            blockIndex++;
        }
        redAtfBytes.push(0, 0, 0, 0, 0, 0, 0, 0, 0);
        greenAtfBytes.push(0, 0, 0, 0, 0, 0, 0, 0, 0);
        var redAtf = new flash.utils.ByteArray();
        var greenAtf = new flash.utils.ByteArray();
        for (var repeatIndex = 0; repeatIndex < redAtfBytes.length;) {
            redAtf.writeByte(redAtfBytes[repeatIndex]);
            greenAtf.writeByte(greenAtfBytes[repeatIndex]);
            repeatIndex++;
        }
        var repeatTexture = context3D.createTexture(4, 4, "compressedAlpha", false, 0);
        repeatTexture.uploadCompressedTextureFromByteArray(redAtf, 0);
        context3D.setTextureAt(0, repeatTexture);
        context3D.setProgram(textureProgram);
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(1, 1, 1, 1));
        context3D.setSamplerStateAt(0, "clamp", "nearest", "mipnone");
        textureCoordinates.uploadFromVector(new Array(0.5, 0.5, 0.5, 0.5, 0.5, 0.5), 0, 3);
        context3D.setVertexBufferAt(2, textureCoordinates, 0, "float2");
        context3D.clear(0, 0, 0, 1);
        context3D.drawTriangles(indexBuffer, 0, 1);
        repeatTexture.uploadCompressedTextureFromByteArray(greenAtf, 0);
        context3D.drawTriangles(indexBuffer, 0, 1);

        // Mipnearest LOD selection: constant UVs produce LOD 0, so the sample
        // comes from level 0 (red). The UV-sweep draw above (with mipnearest)
        // selects level 1 (green) through screen-space derivatives instead.
        context3D.setTextureAt(0, compressedTexture);
        context3D.setProgram(textureProgram);
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(1, 1, 1, 1));
        context3D.setSamplerStateAt(0, "clamp", "nearest", "mipnearest");
        textureCoordinates.uploadFromVector(new Array(0.5, 0.5, 0.5, 0.5, 0.5, 0.5), 0, 3);
        context3D.setVertexBufferAt(2, textureCoordinates, 0, "float2");
        context3D.clear(0, 0, 0, 1);
        context3D.drawTriangles(indexBuffer, 0, 1);

        // Restore the final green frame
        context3D.setProgram(program);
        context3D.setProgramConstantsFromVector("fragment", 0, new Array(0, 1, 0, 1));
        context3D.drawTriangles(indexBuffer, 0, 1);

        trace("Stage3D triangle draw completed");
        context3D.present();
        trace("Stage3D clear and present completed");
        _root.onEnterFrame = null;
    }
};
