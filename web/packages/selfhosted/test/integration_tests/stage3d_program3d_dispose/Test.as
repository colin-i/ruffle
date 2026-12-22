var stage3d = Stage.stage3Ds[0];
stage3d.requestContext3D();
var vertexShader = new Array(160,1,0,0,0,161,0,0,0,0,0,0,0,15,3,0,0,0,228,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,15,4,1,0,0,228,0,0,0,0,0,0,0,0,0,0,0,0);
var fragmentShader = new Array(160,1,0,0,0,161,1,0,0,0,0,0,0,15,3,0,0,0,228,4,0,0,0,0,0,0,0,0,0,0,0);

_root.onEnterFrame = function() {
   var context3D = stage3d.context3D;
   if(context3D == null)
   {
      return null;
   }
   context3D.configureBackBuffer(100,100,0,true);
   var program = context3D.createProgram();
   program.upload(vertexShader,fragmentShader);
   program.dispose();
   var selectionRejected = false;
   try
   {
      context3D.setProgram(program);
   }
   catch(e)
   {
      selectionRejected = true;
   }
   var uploadRejected = false;
   try
   {
      program.upload(vertexShader,fragmentShader);
   }
   catch(e)
   {
      uploadRejected = true;
   }
   trace("Program3D dispose selection rejected: " + selectionRejected);
   trace("Program3D dispose upload rejected: " + uploadRejected);
   trace("Program3D dispose test completed");
   _root.onEnterFrame = null;
   return null;
};
