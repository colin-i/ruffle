var stage3d = Stage.stage3Ds[0];
stage3d.requestContext3D();

_root.onEnterFrame = function() {
   var context3D = stage3d.context3D;
   if(context3D == null)
   {
      return null;
   }
   context3D.configureBackBuffer(100,100,0,true);
   var buffer = context3D.createIndexBuffer(3,"dynamicDraw");
   buffer.uploadFromVector(new Array(0,1,2),0,3);
   var bytes = new flash.utils.ByteArray();
   bytes.writeShort(0);
   bytes.writeShort(1);
   bytes.writeShort(2);
   buffer.uploadFromByteArray(bytes,0,0,3);
   trace("IndexBuffer3D ByteArray upload completed");
   buffer.dispose();

   var vectorUploadRejected = false;
   try
   {
      buffer.uploadFromVector(new Array(0,1,2),0,3);
   }
   catch(e)
   {
      vectorUploadRejected = true;
   }
   var byteArrayUploadRejected = false;
   try
   {
      buffer.uploadFromByteArray(bytes,0,0,3);
   }
   catch(e)
   {
      byteArrayUploadRejected = true;
   }
   var drawRejected = false;
   try
   {
      context3D.drawTriangles(buffer,0,1);
   }
   catch(e)
   {
      drawRejected = true;
   }

   trace("IndexBuffer3D dispose vector upload rejected: " + vectorUploadRejected);
   trace("IndexBuffer3D dispose byte array upload rejected: " + byteArrayUploadRejected);
   trace("IndexBuffer3D dispose draw rejected: " + drawRejected);
   trace("IndexBuffer3D dispose test completed");
   _root.onEnterFrame = null;
   return null;
};
