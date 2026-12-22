var stage3d = Stage.stage3Ds[0];
stage3d.requestContext3D();

_root.onEnterFrame = function() {
   var context3D = stage3d.context3D;
   if(context3D == null)
   {
      return null;
   }
   context3D.configureBackBuffer(100,100,0,true);
   var buffer = context3D.createVertexBuffer(3,3,"dynamicDraw");
   buffer.uploadFromVector(new Array(0,0,0,1,0,0,0,1,0),0,3);
   var bytes = new flash.utils.ByteArray();
   bytes.writeFloat(1);
   bytes.writeFloat(0);
   bytes.writeFloat(0);
   buffer.uploadFromByteArray(bytes,0,0,1);
   trace("VertexBuffer3D ByteArray upload completed");
   buffer.dispose();

   var vectorUploadRejected = false;
   try
   {
      buffer.uploadFromVector(new Array(0,0,0,1,0,0,0,1,0),0,3);
   }
   catch(e)
   {
      vectorUploadRejected = true;
   }
   var byteArrayUploadRejected = false;
   try
   {
      buffer.uploadFromByteArray(bytes,0,0,1);
   }
   catch(e)
   {
      byteArrayUploadRejected = true;
   }
   var bindingRejected = false;
   try
   {
      context3D.setVertexBufferAt(0,buffer,0,"float3");
   }
   catch(e)
   {
      bindingRejected = true;
   }

   trace("VertexBuffer3D dispose vector upload rejected: " + vectorUploadRejected);
   trace("VertexBuffer3D dispose byte array upload rejected: " + byteArrayUploadRejected);
   trace("VertexBuffer3D dispose binding rejected: " + bindingRejected);
   trace("VertexBuffer3D dispose test completed");
   _root.onEnterFrame = null;
   return null;
};
