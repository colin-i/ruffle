var stage3d = Stage.stage3Ds[0];
trace("Context3D before request is null: " + (stage3d.context3D == null));
trace("Stage3D identity preserved: " + (Stage.stage3Ds[0] == stage3d));
stage3d.x = 0;
stage3d.y = 0;
stage3d.visible = false;
var stage3dProperties = stage3d.x == 0;
stage3dProperties = stage3d.y == 0 && stage3dProperties;
stage3dProperties = !stage3d.visible && stage3dProperties;
stage3d.visible = true;
trace("Stage3D properties: " + stage3dProperties);
var invalidCoordCaught = false;
try {
    stage3d.x = -9000;
} catch (error) {
    invalidCoordCaught = true;
}
trace("Invalid Stage3D coordinate rejected: " + invalidCoordCaught);

var invalidProfileCaught = false;
try {
    stage3d.requestContext3D("auto", "invalidProfile");
} catch (error) {
    invalidProfileCaught = true;
}
trace("Invalid Context3D profile rejected: " + invalidProfileCaught);
var emptyMatchingProfilesCaught = false;
try {
    stage3d.requestContext3DMatchingProfiles(new Array());
} catch (error) {
    emptyMatchingProfilesCaught = true;
}
trace("Empty matching profiles rejected: " + emptyMatchingProfilesCaught);
var invalidMatchingProfileCaught = false;
try {
    stage3d.requestContext3DMatchingProfiles(new Array("baseline", "invalidProfile"));
} catch (error) {
    invalidMatchingProfileCaught = true;
}
trace("Invalid matching profile entry rejected: " + invalidMatchingProfileCaught);

stage3d.onContext3DCreate = function() {
    trace("onContext3DCreate fired: " + (this == stage3d && this.context3D != null));
};
stage3d.requestContext3DMatchingProfiles(new Array("baselineConstrained", "baseline"));
var disposeOnNextFrame = false;
_root.onEnterFrame = function() {
    if (disposeOnNextFrame) {
        Stage.stage3Ds[0].context3D.dispose(false);
        trace("Context3D dispose clears Stage3D context: " + (stage3d.context3D == null));
        _root.onEnterFrame = null;
        return undefined;
    }

    var context3D = Stage.stage3Ds[0].context3D;
    if (context3D != null) {
        trace("Context3D after request: " + typeof(context3D));
        trace("Context3D identity preserved: " + (Stage.stage3Ds[0].context3D == context3D));
        context3D.enableErrorChecking = true;
        trace("Context3D enableErrorChecking: " + Stage.stage3Ds[0].context3D.enableErrorChecking);
        context3D.enableErrorChecking = false;
        context3D.configureBackBuffer(550, 400, 0);
        trace("Context3D profile: " + context3D.profile);
        trace("Context3D driverInfo: " + context3D.driverInfo);
        trace("Max back buffer size: " + context3D.maxBackBufferWidth + "x" + context3D.maxBackBufferHeight);
        trace("Back buffer size: " + context3D.backBufferWidth + "x" + context3D.backBufferHeight);
        var invalidBackBufferCaught = false;
        try {
            context3D.configureBackBuffer(16, 400, 0);
        } catch (error) {
            invalidBackBufferCaught = true;
        }
        trace("Invalid back buffer size rejected: " + invalidBackBufferCaught);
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
        var vertexValues = new Array(
            -1, -1, 0, 1, 0, 0, 1, 0, 1,
             1, -1, 0, 0, 1, 0, 1, 1, 1,
             0,  1, 0, 0, 0, 1, 1, 0.5, 0
        );
        vertexBuffer.uploadFromVector(vertexValues, 0, 3);
        indexBuffer.uploadFromVector(new Array(0, 1, 2), 0, 3);
        trace("Buffer uploads: ok");
        var vertexBytes = new flash.utils.ByteArray();
        vertexBytes.endian = "littleEndian";
        vertexBytes.writeByte(0);
        for (var vertexValue = 0; vertexValue < vertexValues.length;) {
            vertexBytes.writeFloat(vertexValues[vertexValue]);
            vertexValue++;
        }
        vertexBuffer.uploadFromByteArray(vertexBytes, 1, 0, 3);
        var indexBytes = new flash.utils.ByteArray();
        indexBytes.endian = "littleEndian";
        indexBytes.writeByte(0);
        indexBytes.writeShort(0);
        indexBytes.writeShort(1);
        indexBytes.writeShort(2);
        indexBuffer.uploadFromByteArray(indexBytes, 1, 0, 3);
        trace("ByteArray buffer uploads: ok");
        var invalidVertexBufferCaught = false;
        try {
            context3D.createVertexBuffer(3, 65);
        } catch (error) {
            invalidVertexBufferCaught = true;
        }
        trace("Invalid vertex buffer stride rejected: " + invalidVertexBufferCaught);
        var invalidIndexBufferCaught = false;
        try {
            context3D.createIndexBuffer(0);
        } catch (error) {
            invalidIndexBufferCaught = true;
        }
        trace("Invalid index buffer size rejected: " + invalidIndexBufferCaught);
        var shortVertexUploadCaught = false;
        try {
            vertexBuffer.uploadFromVector(new Array(1, 2, 3), 0, 1);
        } catch (error) {
            shortVertexUploadCaught = true;
        }
        trace("Short vertex buffer upload rejected: " + shortVertexUploadCaught);
        var shortVertexBytes = new flash.utils.ByteArray();
        shortVertexBytes.writeFloat(1);
        var shortByteArrayUploadCaught = false;
        try {
            vertexBuffer.uploadFromByteArray(shortVertexBytes, 0, 0, 1);
        } catch (error) {
            shortByteArrayUploadCaught = true;
        }
        trace("Short ByteArray vertex upload rejected: " + shortByteArrayUploadCaught);
        var dynamicVertexBuffer = context3D.createVertexBuffer(3, 9, "dynamicDraw");
        var dynamicIndexBuffer = context3D.createIndexBuffer(3, "dynamicDraw");
        context3D.setVertexBufferAt(7, dynamicVertexBuffer, 0, "float1");
        dynamicVertexBuffer.dispose();
        dynamicIndexBuffer.dispose();
        trace("Dynamic buffer creation and dispose: ok");
        var disposedVertexUploadCaught = false;
        try {
            dynamicVertexBuffer.uploadFromByteArray(vertexBytes, 1, 0, 3);
        } catch (error) {
            disposedVertexUploadCaught = true;
        }
        trace("Upload to disposed VertexBuffer3D rejected: " + disposedVertexUploadCaught);
        var disposedIndexUploadCaught = false;
        try {
            dynamicIndexBuffer.uploadFromByteArray(indexBytes, 1, 0, 3);
        } catch (error) {
            disposedIndexUploadCaught = true;
        }
        trace("Upload to disposed IndexBuffer3D rejected: " + disposedIndexUploadCaught);
        var disposedVertexBindingCaught = false;
        try {
            context3D.setVertexBufferAt(0, dynamicVertexBuffer, 0, "float3");
        } catch (error) {
            disposedVertexBindingCaught = true;
        }
        trace("Binding disposed VertexBuffer3D rejected: " + disposedVertexBindingCaught);
        var disposedIndexDrawCaught = false;
        try {
            context3D.drawTriangles(dynamicIndexBuffer, 0, 1);
        } catch (error) {
            disposedIndexDrawCaught = true;
        }
        trace("Drawing with disposed IndexBuffer3D rejected: " + disposedIndexDrawCaught);
        var invalidBufferUsageCaught = false;
        try {
            context3D.createVertexBuffer(3, 9, "invalid");
        } catch (error) {
            invalidBufferUsageCaught = true;
        }
        trace("Invalid buffer usage rejected: " + invalidBufferUsageCaught);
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
        var constantBytes = new flash.utils.ByteArray();
        constantBytes.endian = "littleEndian";
        constantBytes.writeByte(0);
        constantBytes.writeFloat(1);
        constantBytes.writeFloat(1);
        constantBytes.writeFloat(1);
        constantBytes.writeFloat(1);
        context3D.setProgramConstantsFromByteArray("fragment", 0, 1, constantBytes, 1);
        trace("ByteArray program constants: ok");
        var shortConstantBytes = new flash.utils.ByteArray();
        shortConstantBytes.writeFloat(1);
        var shortByteArrayConstantsCaught = false;
        try {
            context3D.setProgramConstantsFromByteArray("fragment", 0, 1, shortConstantBytes, 0);
        } catch (error) {
            shortByteArrayConstantsCaught = true;
        }
        trace("Short ByteArray program constants rejected: " + shortByteArrayConstantsCaught);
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
        var invalidMatrixConstantsCaught = false;
        try {
            context3D.setProgramConstantsFromMatrix("fragment", 26, constantMatrix, false);
        } catch (error) {
            invalidMatrixConstantsCaught = true;
        }
        trace("Out-of-range matrix constants rejected: " + invalidMatrixConstantsCaught);
        var texture = context3D.createTexture(2, 2, "bgra", false, 0);
        var textureSource = new flash.display.BitmapData(2, 2, false, 0xFFFF00FF);
        texture.uploadFromBitmapData(textureSource);
        context3D.setTextureAt(0, texture);
        trace("Texture upload and binding: ok");
        var textureBytes = new flash.utils.ByteArray();
        textureBytes.writeByte(0);
        for (var texturePixel = 0; texturePixel < 4;) {
            textureBytes.writeByte(255);
            textureBytes.writeByte(0);
            textureBytes.writeByte(255);
            textureBytes.writeByte(255);
            texturePixel++;
        }
        texture.uploadFromByteArray(textureBytes, 1);
        trace("ByteArray texture upload: ok");
        var mipTextureBytes = new flash.utils.ByteArray();
        mipTextureBytes.writeByte(255);
        mipTextureBytes.writeByte(0);
        mipTextureBytes.writeByte(255);
        mipTextureBytes.writeByte(255);
        var mipTextureSource = new flash.display.BitmapData(1, 1, false, 0xFFFF00FF);
        texture.uploadFromByteArray(mipTextureBytes, 0, 1);
        trace("ByteArray texture mip upload: ok");
        texture.uploadFromBitmapData(mipTextureSource, 1);
        trace("BitmapData texture mip upload: ok");
        var shortTextureBytes = new flash.utils.ByteArray();
        shortTextureBytes.writeByte(255);
        var shortTextureUploadCaught = false;
        try {
            texture.uploadFromByteArray(shortTextureBytes, 0);
        } catch (error) {
            shortTextureUploadCaught = true;
        }
        trace("Short ByteArray texture upload rejected: " + shortTextureUploadCaught);
        var shortMipTextureUploadCaught = false;
        try {
            texture.uploadFromByteArray(shortTextureBytes, 0, 1);
        } catch (error) {
            shortMipTextureUploadCaught = true;
        }
        trace("Short ByteArray mip upload rejected: " + shortMipTextureUploadCaught);
        var invalidTextureMipCaught = false;
        try {
            texture.uploadFromByteArray(mipTextureBytes, 0, 2);
        } catch (error) {
            invalidTextureMipCaught = true;
        }
        trace("Invalid texture mip level rejected: " + invalidTextureMipCaught);
        var invalidCompressedTextureUploadCaught = false;
        try {
            texture.uploadCompressedTextureFromByteArray(new flash.utils.ByteArray(), 0);
        } catch (error) {
            invalidCompressedTextureUploadCaught = true;
        }
        trace("Invalid compressed texture upload rejected: " + invalidCompressedTextureUploadCaught);
        var malformedAtfBytes = new flash.utils.ByteArray();
        malformedAtfBytes.writeByte(65);
        malformedAtfBytes.writeByte(84);
        malformedAtfBytes.writeByte(70);
        var malformedCompressedTextureUploadCaught = false;
        try {
            texture.uploadCompressedTextureFromByteArray(malformedAtfBytes, 0);
        } catch (error) {
            malformedCompressedTextureUploadCaught = true;
        }
        trace("Malformed compressed texture upload rejected: " + malformedCompressedTextureUploadCaught);
        // A 1x1 grayscale JPEG-XR image wrapped in an RGB888 ATF record.
        var validAtfBytes = new flash.utils.ByteArray();
        validAtfBytes.writeByte(65);
        validAtfBytes.writeByte(84);
        validAtfBytes.writeByte(70);
        validAtfBytes.writeByte(0);
        validAtfBytes.writeByte(0);
        validAtfBytes.writeByte(231);
        validAtfBytes.writeByte(0);
        validAtfBytes.writeByte(0);
        validAtfBytes.writeByte(0);
        validAtfBytes.writeByte(1);
        validAtfBytes.writeByte(0);
        validAtfBytes.writeByte(0);
        validAtfBytes.writeByte(218);
        var jpegxrHex =
            "4949bc012000000024c3dd6f034efe4bb1853d77768dc9150000000000000000080001bc" +
            "0100100000000800000002bc0400010000000000000080bc0400010000000100000081bc" +
            "0400010000000100000082bc0b00010000000000c04283bc0b00010000000000c042c0bc" +
            "04000100000086000000c1bc0400010000005400000000000000574d50484f544f001145" +
            "c07200000000700000cb8b8b8cb8b8b8cb8b8b8000010000000b0026ffff000001016541" +
            "8f0708403400000102000000000000000000000000000000000000000000000000000103" +
            "4720";
        for (var jpegxrOffset = 0; jpegxrOffset < jpegxrHex.length;) {
            validAtfBytes.writeByte(parseInt(jpegxrHex.substr(jpegxrOffset, 2), 16));
            jpegxrOffset += 2;
        }
        var validAtfTexture = context3D.createTexture(1, 1, "bgra", false, 0);
        var validAtfUploadFailed = false;
        try {
            validAtfTexture.uploadCompressedTextureFromByteArray(validAtfBytes, 0);
        } catch (error) {
            validAtfUploadFailed = true;
            trace("Valid compressed ATF upload error: " + error);
        }
        trace("Valid compressed ATF upload succeeded: " + !validAtfUploadFailed);
        var oversizedTextureUploadCaught = false;
        try {
            texture.uploadFromBitmapData(new flash.display.BitmapData(4, 4, false, 0xFFFF00FF));
        } catch (error) {
            oversizedTextureUploadCaught = true;
        }
        trace("Oversized texture upload rejected: " + oversizedTextureUploadCaught);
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
        var invalidTextureFormatCaught = false;
        try {
            context3D.createTexture(2, 2, "invalid", false, 0);
        } catch (error) {
            invalidTextureFormatCaught = true;
        }
        trace("Invalid texture format rejected: " + invalidTextureFormatCaught);
        var invalidProgramTypeCaught = false;
        try {
            context3D.setProgramConstantsFromVector("invalid", 0, new Array(1, 1, 1, 1), 1);
        } catch (error) {
            invalidProgramTypeCaught = true;
        }
        trace("Invalid program type rejected: " + invalidProgramTypeCaught);
        var invalidMatrixCaught = false;
        try {
            context3D.setProgramConstantsFromMatrix("vertex", 0, new Object(), false);
        } catch (error) {
            invalidMatrixCaught = true;
        }
        trace("Invalid matrix rejected: " + invalidMatrixCaught);
        var invalidCullingCaught = false;
        try {
            context3D.setCulling("invalid");
        } catch (error) {
            invalidCullingCaught = true;
        }
        trace("Invalid culling mode rejected: " + invalidCullingCaught);
        var invalidDepthTestCaught = false;
        try {
            context3D.setDepthTest(true, "invalid");
        } catch (error) {
            invalidDepthTestCaught = true;
        }
        trace("Invalid depth compare mode rejected: " + invalidDepthTestCaught);
        var invalidBlendFactorCaught = false;
        try {
            context3D.setBlendFactors("invalid", "zero");
        } catch (error) {
            invalidBlendFactorCaught = true;
        }
        trace("Invalid blend factor rejected: " + invalidBlendFactorCaught);
        var invalidStencilActionCaught = false;
        try {
            context3D.setStencilActions("invalid");
        } catch (error) {
            invalidStencilActionCaught = true;
        }
        trace("Invalid stencil face rejected: " + invalidStencilActionCaught);
        var rectangleTexture = context3D.createRectangleTexture(2, 2, "bgra", false);
        rectangleTexture.uploadFromBitmapData(textureSource);
        rectangleTexture.uploadFromByteArray(textureBytes, 1);
        trace("Rectangle texture has no compressed upload method: " + (typeof(rectangleTexture.uploadCompressedTextureFromByteArray) == "undefined"));
        context3D.setTextureAt(0, rectangleTexture);
        context3D.setTextureAt(0, texture);
        trace("Rectangle texture creation, upload, and binding: ok");
        var cubeTexture = context3D.createCubeTexture(2, "bgra", false, 0);
        for (var side = 0; side < 6;) {
            cubeTexture.uploadFromBitmapData(textureSource, side, 0);
            side++;
        }
        cubeTexture.uploadFromByteArray(textureBytes, 1, 0, 0);
        cubeTexture.uploadFromBitmapData(mipTextureSource, 0, 1);
        cubeTexture.uploadFromByteArray(mipTextureBytes, 0, 0, 1);
        trace("Cube texture mip uploads: ok");
        var invalidCubeSideCaught = false;
        try {
            cubeTexture.uploadFromBitmapData(textureSource, 6, 0);
        } catch (error) {
            invalidCubeSideCaught = true;
        }
        trace("Invalid cube upload side rejected: " + invalidCubeSideCaught);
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
        var invalidSamplerWrapCaught = false;
        try {
            context3D.setSamplerStateAt(0, "invalidWrap", "nearest", "mipnone");
        } catch (error) {
            invalidSamplerWrapCaught = true;
        }
        trace("Invalid sampler wrap rejected: " + invalidSamplerWrapCaught);
        var invalidSamplerMipCaught = false;
        try {
            context3D.setSamplerStateAt(0, "clamp", "nearest", "invalidMip");
        } catch (error) {
            invalidSamplerMipCaught = true;
        }
        trace("Invalid sampler mipfilter rejected: " + invalidSamplerMipCaught);
        context3D.setSamplerStateAt(0, "clamp", "nearest", "mipnone");
        var cubeProgram = context3D.createProgram();
        var cubeFragmentShader = new Array();
        for (var shaderByte = 0; shaderByte < fragmentShader.length;) {
            cubeFragmentShader[shaderByte] = fragmentShader[shaderByte];
            shaderByte++;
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
        var negativeVertexAttributeCaught = false;
        try {
            context3D.setVertexBufferAt(-1, vertexBuffer, 0, "float3");
        } catch (error) {
            negativeVertexAttributeCaught = true;
        }
        trace("Negative vertex attribute index rejected: " + negativeVertexAttributeCaught);
        var highVertexAttributeCaught = false;
        try {
            context3D.setVertexBufferAt(8, vertexBuffer, 0, "float3");
        } catch (error) {
            highVertexAttributeCaught = true;
        }
        trace("Out-of-range vertex attribute index rejected: " + highVertexAttributeCaught);
        var invalidVertexOffsetCaught = false;
        try {
            context3D.setVertexBufferAt(0, vertexBuffer, 7, "float3");
        } catch (error) {
            invalidVertexOffsetCaught = true;
        }
        trace("Out-of-range vertex buffer offset rejected: " + invalidVertexOffsetCaught);
        var invalidVertexFormatCaught = false;
        try {
            context3D.setVertexBufferAt(0, vertexBuffer, 0, "float5");
        } catch (error) {
            invalidVertexFormatCaught = true;
        }
        trace("Invalid vertex format rejected: " + invalidVertexFormatCaught);
        context3D.setVertexBufferAt(3, vertexBuffer, 0, "float3");
        context3D.setVertexBufferAt(3, null);
        trace("Vertex buffer unbinding: ok");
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
        var disposedProgram = context3D.createProgram();
        disposedProgram.upload(colorVertexShader, colorFragmentShader);
        disposedProgram.dispose();
        var disposedProgramSelectionCaught = false;
        try {
            context3D.setProgram(disposedProgram);
        } catch (error) {
            disposedProgramSelectionCaught = true;
        }
        trace("Selecting disposed Program3D throws: " + disposedProgramSelectionCaught);
        var disposableTexture = context3D.createTexture(2, 2, "bgra", false, 0);
        context3D.setTextureAt(7, disposableTexture);
        disposableTexture.dispose();
        trace("Texture dispose: ok");
        var disposedTextureUploadCaught = false;
        try {
            disposableTexture.uploadFromByteArray(textureBytes, 1);
        } catch (error) {
            disposedTextureUploadCaught = true;
        }
        trace("Upload to disposed Texture rejected: " + disposedTextureUploadCaught);
        var disposedTextureBindingCaught = false;
        try {
            context3D.setTextureAt(0, disposableTexture);
        } catch (error) {
            disposedTextureBindingCaught = true;
        }
        trace("Binding disposed Texture rejected: " + disposedTextureBindingCaught);
        context3D.setProgram(program);
        context3D.drawTriangles(indexBuffer, 0, 1);
        trace("Draw after invalid upload: ok");
        var outOfRangeDrawCaught = false;
        try {
            context3D.drawTriangles(indexBuffer, 0, 2);
        } catch (error) {
            outOfRangeDrawCaught = true;
        }
        trace("Out-of-range triangle draw rejected: " + outOfRangeDrawCaught);
        var capture = new flash.display.BitmapData(550, 400, false, 0);
        context3D.drawToBitmapData(capture);
        trace("drawToBitmapData captures magenta triangle: " + (capture.getPixel(275, 200) == 0xFF00FF));
        context3D.present();
        trace("Context3D state and frame calls: ok");
        var drawWithoutClearCaught = false;
        try {
            context3D.drawTriangles(indexBuffer, 0, 1);
        } catch (error) {
            drawWithoutClearCaught = true;
        }
        trace("Draw without clear rejected: " + drawWithoutClearCaught);
        disposeOnNextFrame = true;
    }
};
