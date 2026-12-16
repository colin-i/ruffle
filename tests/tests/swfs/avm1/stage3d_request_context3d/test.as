var stage3d = Stage.stage3Ds[0];
trace("Context3D before request is null: " + (stage3d.context3D == null));
trace("Stage3D identity preserved: " + (Stage.stage3Ds[0] == stage3d));
stage3d.x = 0;
stage3d.y = 0;
stage3d.visible = false;
var stage3dProperties = stage3d.x == 0 && stage3d.y == 0 && !stage3d.visible;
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
        var byteArrayReadTest = new flash.utils.ByteArray();
        byteArrayReadTest.endian = "littleEndian";
        byteArrayReadTest.writeByte(1);
        byteArrayReadTest.writeByte(255);
        byteArrayReadTest.writeByte(128);
        byteArrayReadTest.writeShort(-1234);
        byteArrayReadTest.writeShort(-11215);
        byteArrayReadTest.writeInt(-1234567);
        byteArrayReadTest.writeUnsignedInt(305419896);
        byteArrayReadTest.writeFloat(1.5);
        byteArrayReadTest.writeDouble(2.25);
        byteArrayReadTest.position = 0;
        var booleanRead = byteArrayReadTest.readBoolean();
        var signedByteRead = byteArrayReadTest.readByte();
        var unsignedByteRead = byteArrayReadTest.readUnsignedByte();
        var signedShortRead = byteArrayReadTest.readShort();
        var unsignedShortRead = byteArrayReadTest.readUnsignedShort();
        var signedIntRead = byteArrayReadTest.readInt();
        var unsignedIntRead = byteArrayReadTest.readUnsignedInt();
        var floatRead = byteArrayReadTest.readFloat();
        var doubleRead = byteArrayReadTest.readDouble();
        trace("ByteArray primitive reads, endian, and position: " +
            (booleanRead && signedByteRead == -1 && unsignedByteRead == 128 &&
            signedShortRead == -1234 && unsignedShortRead == 54321 &&
            signedIntRead == -1234567 && unsignedIntRead == 305419896 &&
            Math.abs(floatRead - 1.5) < 0.001 && doubleRead == 2.25 &&
            byteArrayReadTest.position == 27));
        var bigEndianReadTest = new flash.utils.ByteArray();
        bigEndianReadTest.writeShort(4660);
        bigEndianReadTest.position = 0;
        trace("ByteArray default big endian read: " + (bigEndianReadTest.readUnsignedShort() == 4660));
        var byteArrayReadSource = new flash.utils.ByteArray();
        byteArrayReadSource.writeByte(10);
        byteArrayReadSource.writeByte(20);
        byteArrayReadSource.writeByte(30);
        byteArrayReadSource.position = 1;
        var byteArrayReadDestination = new flash.utils.ByteArray();
        byteArrayReadDestination.writeByte(99);
        byteArrayReadSource.readBytes(byteArrayReadDestination, 1, 2);
        byteArrayReadDestination.position = 0;
        trace("ByteArray readBytes offset and position: " +
            (byteArrayReadDestination.readUnsignedByte() == 99 &&
            byteArrayReadDestination.readUnsignedByte() == 20 &&
            byteArrayReadDestination.readUnsignedByte() == 30 &&
            byteArrayReadSource.position == 3));
        var selfCopyByteArray = new flash.utils.ByteArray();
        selfCopyByteArray.writeByte(1);
        selfCopyByteArray.writeByte(2);
        selfCopyByteArray.writeByte(3);
        selfCopyByteArray.position = 0;
        selfCopyByteArray.readBytes(selfCopyByteArray, 1, 2);
        selfCopyByteArray.position = 0;
        trace("ByteArray readBytes supports overlapping self-copy: " +
            (selfCopyByteArray.readUnsignedByte() == 1 &&
            selfCopyByteArray.readUnsignedByte() == 1 &&
            selfCopyByteArray.readUnsignedByte() == 2));
        var remainingBytesSource = new flash.utils.ByteArray();
        remainingBytesSource.writeByte(40);
        remainingBytesSource.writeByte(50);
        remainingBytesSource.position = 1;
        var remainingBytesDestination = new flash.utils.ByteArray();
        remainingBytesSource.readBytes(remainingBytesDestination);
        trace("ByteArray readBytes reads remaining bytes by default: " +
            (remainingBytesDestination.length == 1 && remainingBytesDestination.readUnsignedByte() == 50));
        var shortByteArrayRead = new flash.utils.ByteArray();
        shortByteArrayRead.writeByte(1);
        shortByteArrayRead.position = 0;
        var byteArrayReadOutOfRangeCaught = false;
        try {
            shortByteArrayRead.readUnsignedInt();
        } catch (error) {
            byteArrayReadOutOfRangeCaught = true;
        }
        trace("ByteArray out-of-range read rejected: " + byteArrayReadOutOfRangeCaught);
        trace("ByteArray position preserved after failed read: " + (shortByteArrayRead.position == 0));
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
        var prefixedAtfBytes = new flash.utils.ByteArray();
        prefixedAtfBytes.writeByte(255);
        prefixedAtfBytes.writeBytes(validAtfBytes, 0, validAtfBytes.length);
        var offsetAtfUploadFailed = false;
        try {
            validAtfTexture.uploadCompressedTextureFromByteArray(prefixedAtfBytes, 1);
        } catch (error) {
            offsetAtfUploadFailed = true;
            trace("Compressed ATF upload with nonzero offset error: " + error);
        }
        trace("Compressed ATF upload with nonzero offset succeeded: " + !offsetAtfUploadFailed);
        var invalidAtfOffsetCaught = false;
        try {
            validAtfTexture.uploadCompressedTextureFromByteArray(prefixedAtfBytes, prefixedAtfBytes.length + 1);
        } catch (error) {
            invalidAtfOffsetCaught = true;
        }
        trace("Out-of-range compressed ATF offset rejected: " + invalidAtfOffsetCaught);
        var atfDimensionMismatchCaught = false;
        try {
            texture.uploadCompressedTextureFromByteArray(validAtfBytes, 0);
        } catch (error) {
            atfDimensionMismatchCaught = true;
        }
        trace("Compressed ATF dimension mismatch rejected: " + atfDimensionMismatchCaught);
        var invalidMipCountAtfBytes = new flash.utils.ByteArray();
        invalidMipCountAtfBytes.writeByte(65);
        invalidMipCountAtfBytes.writeByte(84);
        invalidMipCountAtfBytes.writeByte(70);
        invalidMipCountAtfBytes.writeByte(0);
        invalidMipCountAtfBytes.writeByte(1);
        invalidMipCountAtfBytes.writeByte(196);
        invalidMipCountAtfBytes.writeByte(0);
        invalidMipCountAtfBytes.writeByte(0);
        invalidMipCountAtfBytes.writeByte(0);
        invalidMipCountAtfBytes.writeByte(2);
        for (var invalidMipIndex = 0; invalidMipIndex < 2;) {
            invalidMipCountAtfBytes.writeByte(0);
            invalidMipCountAtfBytes.writeByte(0);
            invalidMipCountAtfBytes.writeByte(218);
            invalidMipCountAtfBytes.writeBytes(validAtfBytes, 13, 218);
            invalidMipIndex++;
        }
        var invalidAtfMipCountCaught = false;
        try {
            validAtfTexture.uploadCompressedTextureFromByteArray(invalidMipCountAtfBytes, 0);
        } catch (error) {
            invalidAtfMipCountCaught = true;
        }
        trace("Invalid compressed ATF mip count rejected: " + invalidAtfMipCountCaught);
        var jpegxrMipHex =
            "4949bc012000000024c3dd6f034efe4bb1853d77768dc90d0000000000000000080001bc" +
            "0100100000000800000002bc0400010000000000000080bc0400010000000200000081bc" +
            "0400010000000200000082bc0b00010000000000c04283bc0b00010000000000c042c0bc" +
            "04000100000086000000c1bc0400010000005e00000000000000574d50484f544f001145" +
            "c071000100017000cb8b8b8cb8b8b8cb8b8b800001000000080024ffff0000010181a191" +
            "600000010200000000000000000000000000000009394000000000000000000103230896" +
            "de47a583b6a622466d96ecc4";
        var validCubeAtfBytes = new flash.utils.ByteArray();
        validCubeAtfBytes.writeByte(65);
        validCubeAtfBytes.writeByte(84);
        validCubeAtfBytes.writeByte(70);
        validCubeAtfBytes.writeByte(0);
        validCubeAtfBytes.writeByte(10);
        validCubeAtfBytes.writeByte(162);
        validCubeAtfBytes.writeByte(128);
        validCubeAtfBytes.writeByte(1);
        validCubeAtfBytes.writeByte(1);
        validCubeAtfBytes.writeByte(2);
        var cubeFaceIndex = 0;
        while (cubeFaceIndex < 6) {
            validCubeAtfBytes.writeByte(0);
            validCubeAtfBytes.writeByte(0);
            validCubeAtfBytes.writeByte(228);
            for (var mipHexOffset = 0; mipHexOffset < jpegxrMipHex.length;) {
                validCubeAtfBytes.writeByte(parseInt(jpegxrMipHex.substr(mipHexOffset, 2), 16));
                mipHexOffset += 2;
            }
            validCubeAtfBytes.writeByte(0);
            validCubeAtfBytes.writeByte(0);
            validCubeAtfBytes.writeByte(218);
            for (var baseHexOffset = 0; baseHexOffset < jpegxrHex.length;) {
                validCubeAtfBytes.writeByte(parseInt(jpegxrHex.substr(baseHexOffset, 2), 16));
                baseHexOffset += 2;
            }
            cubeFaceIndex++;
        }
        var validAtfCubeTexture = context3D.createCubeTexture(2, "bgra", false, 0);
        var validCubeAtfUploadFailed = false;
        try {
            validAtfCubeTexture.uploadCompressedTextureFromByteArray(validCubeAtfBytes, 0);
        } catch (error) {
            validCubeAtfUploadFailed = true;
            trace("Valid compressed cube ATF upload error: " + error);
        }
        trace("Valid compressed cube ATF upload succeeded: " + !validCubeAtfUploadFailed);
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
        var atfCubeFaceHex = new Array(
            "4949bc012000000024c3dd6f034efe4bb1853d77768dc90d0000000000000000080001bc" +
                "0100100000000800000002bc0400010000000000000080bc0400010000000100000081bc" +
                "0400010000000100000082bc0b00010000000000c04283bc0b00010000000000c042c0bc" +
                "04000100000086000000c1bc0400010000005000000000000000574d50484f544f001145" +
                "c071000000007000cb8b8b8cb8b8b8cb8b8b800001000000080023ffff0000010181a191" +
                "98000001020000000000000000000000000000000000000000000000000001034720",
            "4949bc012000000024c3dd6f034efe4bb1853d77768dc90d0000000000000000080001bc" +
                "0100100000000800000002bc0400010000000000000080bc0400010000000100000081bc" +
                "0400010000000100000082bc0b00010000000000c04283bc0b00010000000000c042c0bc" +
                "04000100000086000000c1bc0400010000005000000000000000574d50484f544f001145" +
                "c071000000007000cb8b8b8cb8b8b8cb8b8b800001000000080023ffff00000101800640" +
                "00000001020000000000000000000000000000000000000000000000000001034720",
            "4949bc012000000024c3dd6f034efe4bb1853d77768dc90d0000000000000000080001bc" +
                "0100100000000800000002bc0400010000000000000080bc0400010000000100000081bc" +
                "0400010000000100000082bc0b00010000000000c04283bc0b00010000000000c042c0bc" +
                "04000100000086000000c1bc0400010000005000000000000000574d50484f544f001145" +
                "c071000000007000cb8b8b8cb8b8b8cb8b8b800001000000080023ffff0000010181a191" +
                "90000001020000000000000000000000000000000000000000000000000001034720",
            "4949bc012000000024c3dd6f034efe4bb1853d77768dc90d0000000000000000080001bc" +
                "0100100000000800000002bc0400010000000000000080bc0400010000000100000081bc" +
                "0400010000000100000082bc0b00010000000000c04283bc0b00010000000000c042c0bc" +
                "04000100000086000000c1bc0400010000005000000000000000574d50484f544f001145" +
                "c071000000007000cb8b8b8cb8b8b8cb8b8b800001000000080023ffff00000101818181" +
                "98000001020000000000000000000000000000000000000000000000000001034720",
            "4949bc012000000024c3dd6f034efe4bb1853d77768dc90d0000000000000000080001bc" +
                "0100100000000800000002bc0400010000000000000080bc0400010000000100000081bc" +
                "0400010000000100000082bc0b00010000000000c04283bc0b00010000000000c042c0bc" +
                "04000100000086000000c1bc0400010000005000000000000000574d50484f544f001145" +
                "c071000000007000cb8b8b8cb8b8b8cb8b8b800001000000080023ffff00000101800660" +
                "00000001020000000000000000000000000000000000000000000000000001034720",
            "4949bc012000000024c3dd6f034efe4bb1853d77768dc90d0000000000000000080001bc" +
                "0100100000000800000002bc0400010000000000000080bc0400010000000100000081bc" +
                "0400010000000100000082bc0b00010000000000c04283bc0b00010000000000c042c0bc" +
                "04000100000086000000c1bc0400010000005000000000000000574d50484f544f001145" +
                "c071000000007000cb8b8b8cb8b8b8cb8b8b800001000000080023ffff00000101818181" +
                "90000001020000000000000000000000000000000000000000000000000001034720"
        );
        var coloredCubeAtfBytes = new flash.utils.ByteArray();
        coloredCubeAtfBytes.writeByte(65);
        coloredCubeAtfBytes.writeByte(84);
        coloredCubeAtfBytes.writeByte(70);
        coloredCubeAtfBytes.writeByte(0);
        coloredCubeAtfBytes.writeByte(5);
        coloredCubeAtfBytes.writeByte(32);
        coloredCubeAtfBytes.writeByte(128);
        coloredCubeAtfBytes.writeByte(0);
        coloredCubeAtfBytes.writeByte(0);
        coloredCubeAtfBytes.writeByte(1);
        var coloredFaceIndex = 0;
        while (coloredFaceIndex < 6) {
            var coloredFaceHex = atfCubeFaceHex[coloredFaceIndex];
            coloredCubeAtfBytes.writeByte(0);
            coloredCubeAtfBytes.writeByte(0);
            coloredCubeAtfBytes.writeByte(214);
            for (var coloredHexOffset = 0; coloredHexOffset < coloredFaceHex.length;) {
                coloredCubeAtfBytes.writeByte(parseInt(coloredFaceHex.substr(coloredHexOffset, 2), 16));
                coloredHexOffset += 2;
            }
            coloredFaceIndex++;
        }
        var coloredAtfCubeTexture = context3D.createCubeTexture(1, "bgra", false, 0);
        coloredAtfCubeTexture.uploadCompressedTextureFromByteArray(coloredCubeAtfBytes, 0);
        context3D.setTextureAt(0, coloredAtfCubeTexture);
        var cubeDirectionBuffer = context3D.createVertexBuffer(3, 6, "dynamicDraw");
        context3D.setVertexBufferAt(0, cubeDirectionBuffer, 0, "float3");
        context3D.setVertexBufferAt(2, cubeDirectionBuffer, 3, "float3");
        var cubeDirections = new Array(
            1, 0, 0,
            -1, 0, 0,
            0, 1, 0,
            0, -1, 0,
            0, 0, 1,
            0, 0, -1
        );
        var atfCubeCapture = new flash.display.BitmapData(550, 400, false, 0);
        var atfCubeFacesSampledCorrectly = true;
        for (var sampleFace = 0; sampleFace < 6;) {
            var directionX = cubeDirections[sampleFace * 3];
            var directionY = cubeDirections[sampleFace * 3 + 1];
            var directionZ = cubeDirections[sampleFace * 3 + 2];
            cubeDirectionBuffer.uploadFromVector(new Array(
                -1, -1, 0, directionX, directionY, directionZ,
                 1, -1, 0, directionX, directionY, directionZ,
                 0,  1, 0, directionX, directionY, directionZ
            ), 0, 3);
            context3D.clear(0, 0, 0, 1);
            context3D.drawTriangles(indexBuffer, 0, 1);
            context3D.drawToBitmapData(atfCubeCapture);
            var sampledCubeColor = atfCubeCapture.getPixel(275, 200);
            var sampledRed = Math.floor(sampledCubeColor / 65536);
            var sampledGreen = Math.floor(sampledCubeColor / 256) % 256;
            var sampledBlue = sampledCubeColor % 256;
            var sampledFaceColorIsCorrect = false;
            if (sampleFace == 0) {
                sampledFaceColorIsCorrect = sampledRed > 200 && sampledGreen < 64 && sampledBlue < 64;
            } else if (sampleFace == 1) {
                sampledFaceColorIsCorrect = sampledGreen > 200 && sampledRed < 64 && sampledBlue < 64;
            } else if (sampleFace == 2) {
                sampledFaceColorIsCorrect = sampledBlue > 200 && sampledRed < 64 && sampledGreen < 64;
            } else if (sampleFace == 3) {
                sampledFaceColorIsCorrect = sampledRed > 200 && sampledGreen > 200 && sampledBlue < 64;
            } else if (sampleFace == 4) {
                sampledFaceColorIsCorrect = sampledRed > 200 && sampledBlue > 200 && sampledGreen < 64;
            } else {
                sampledFaceColorIsCorrect = sampledGreen > 200 && sampledBlue > 200 && sampledRed < 64;
            }
            if (!sampledFaceColorIsCorrect) {
                atfCubeFacesSampledCorrectly = false;
                trace("ATF cubemap face " + sampleFace + " sampled unexpected color: " + sampledCubeColor);
            }
            sampleFace++;
        }
        trace("ATF cubemap samples all six face colors: " + atfCubeFacesSampledCorrectly);
        context3D.setVertexBufferAt(2, vertexBuffer, 7, "float2");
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
