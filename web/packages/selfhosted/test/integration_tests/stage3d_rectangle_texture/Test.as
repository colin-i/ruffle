var stage3d = Stage.stage3Ds[0];
stage3d.requestContext3D();
var textureVertexShader = new Array(160,1,0,0,0,161,0,0,0,0,0,0,0,15,3,0,0,0,228,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,15,4,2,0,0,228,0,0,0,0,0,0,0,0,0,0,0,0);
var textureFragmentShader = new Array(160,1,0,0,0,161,1,40,0,0,0,0,0,15,2,0,0,0,228,4,0,0,0,0,0,0,0,5,0,0,0,3,0,0,0,1,0,15,2,0,0,0,228,2,0,0,0,0,0,0,228,1,0,0,0,0,0,0,0,0,0,15,3,1,0,0,228,2,0,0,0,0,0,0,0,0,0,0,0);

_root.onEnterFrame = function() {
   var context3D = stage3d.context3D;
   if(context3D == null)
   {
      return null;
   }
   context3D.configureBackBuffer(100,100,0,true);
   context3D.clear(0,0,0,1);
   context3D.setCulling("none");

   var vertexBuffer = context3D.createVertexBuffer(3,3);
   vertexBuffer.uploadFromVector(new Array(-0.75,-0.75,0,0.75,-0.75,0,0,0.75,0),0,3);
   context3D.setVertexBufferAt(0,vertexBuffer,0,"float3");
   var indexBuffer = context3D.createIndexBuffer(3);
   indexBuffer.uploadFromVector(new Array(0,2,1),0,3);

   var rectangleTexture = context3D.createRectangleTexture(2,2,"bgra",false);
   var rectangleBitmap = new flash.display.BitmapData(2,2,false,0xFFFF0000);
   rectangleTexture.uploadFromBitmapData(rectangleBitmap);
   context3D.setTextureAt(0,rectangleTexture);

   var textureProgram = context3D.createProgram();
   textureProgram.upload(textureVertexShader,textureFragmentShader);
   context3D.setProgram(textureProgram);
   var constantBytes = new flash.utils.ByteArray();
   constantBytes.endian = "littleEndian";
   constantBytes.writeByte(0);
   constantBytes.writeFloat(1);
   constantBytes.writeFloat(1);
   constantBytes.writeFloat(1);
   constantBytes.writeFloat(1);
   context3D.setProgramConstantsFromByteArray("fragment",0,1,constantBytes,1);
   trace("Rectangle texture ByteArray constants: true");
   var shortConstantBytes = new flash.utils.ByteArray();
   shortConstantBytes.writeFloat(1);
   var shortConstantsRejected = false;
   try
   {
      context3D.setProgramConstantsFromByteArray("fragment",0,1,shortConstantBytes,0);
   }
   catch(e)
   {
      shortConstantsRejected = true;
   }
   trace("Rectangle texture short ByteArray constants rejected: " + shortConstantsRejected);
   var constantMatrix = new Object();
   constantMatrix.rawData = new Array(1,1,1,1,0,1,0,0,0,0,1,0,0,0,0,1);
   context3D.setProgramConstantsFromMatrix("fragment",0,constantMatrix,false);
   trace("Rectangle texture matrix constants: true");
   var shortMatrix = new Object();
   shortMatrix.rawData = new Array(1,0,0);
   var shortMatrixRejected = false;
   try
   {
      context3D.setProgramConstantsFromMatrix("fragment",0,shortMatrix,false);
   }
   catch(e)
   {
      shortMatrixRejected = true;
   }
   trace("Rectangle texture short matrix rejected: " + shortMatrixRejected);
   var outOfRangeMatrixRejected = false;
   try
   {
      context3D.setProgramConstantsFromMatrix("fragment",26,constantMatrix,false);
   }
   catch(e)
   {
      outOfRangeMatrixRejected = true;
   }
   trace("Rectangle texture out-of-range matrix rejected: " + outOfRangeMatrixRejected);
   context3D.setSamplerStateAt(0,"clamp","nearest","mipnone");
   var textureCoordinates = context3D.createVertexBuffer(3,2);
   textureCoordinates.uploadFromVector(new Array(0.5,0.5,0.5,0.5,0.5,0.5),0,3);
   context3D.setVertexBufferAt(2,textureCoordinates,0,"float2");

   context3D.drawTriangles(indexBuffer,0,1);
   context3D.present();
   trace("Rectangle texture draw completed");
   _root.onEnterFrame = null;
   return null;
};
