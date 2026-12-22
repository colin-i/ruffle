function renderSolid(context3D, red, green, blue) {
   context3D.configureBackBuffer(50,100,0,true);
   context3D.clear(red,green,blue,1);
   var vertexBuffer = context3D.createVertexBuffer(3,7);
   vertexBuffer.uploadFromVector(new Array(-0.75,-0.75,0,1,0,1,1,0.75,-0.75,0,1,0,1,1,0,0.75,0,1,0,1,1),0,3);
   var indexBuffer = context3D.createIndexBuffer(3);
   indexBuffer.uploadFromVector(new Array(0,2,1),0,3);
   var program = context3D.createProgram();
   var vertexShader = new Array(
      160,1,0,0,0,161,0,
      24,0,0,0,0,0,15,3,0,0,0,228,0,0,0,0,
      0,0,0,228,1,0,0,0,
      0,0,0,0,0,0,15,4,1,0,0,228,0,0,0,0,
      0,0,0,0,0,0,0,0
   );
   var fragmentShader = new Array(
      160,1,0,0,0,161,1,
      3,0,0,0,0,0,15,3,
      0,0,0,228,4,0,0,0,
      0,0,0,228,1,0,0,0
   );
   program.upload(vertexShader,fragmentShader);
   context3D.setProgram(program);
   context3D.setProgramConstantsFromVector("vertex",0,new Array(
      0.5,0,0,0,
      0,0.5,0,0,
      0,0,1,0,
      0,0,0,1
   ));
   context3D.setProgramConstantsFromVector("fragment",0,new Array(red,green,blue,1));
   context3D.setVertexBufferAt(0,vertexBuffer,0,"float3");
   context3D.setVertexBufferAt(1,vertexBuffer,3,"float4");
   context3D.setCulling("none");
   context3D.drawTriangles(indexBuffer,0,1);
   context3D.present();
}

var hiddenStage3d = Stage.stage3Ds[0];
var visibleStage3d = Stage.stage3Ds[1];
hiddenStage3d.visible = false;
hiddenStage3d.x = 0;
visibleStage3d.visible = true;
visibleStage3d.x = 50;
visibleStage3d.y = 50;
hiddenStage3d.requestContext3D();
visibleStage3d.requestContext3D();
var frame = 0;
_root.onEnterFrame = function() {
   var hiddenContext = hiddenStage3d.context3D;
   var visibleContext = visibleStage3d.context3D;
   if(hiddenContext == null || visibleContext == null)
   {
      return null;
   }
   frame++;
   if(frame == 1)
   {
      renderSolid(hiddenContext,0,1,0);
      renderSolid(visibleContext,1,0,0);
      trace("Stage3D visibility render completed");
      _root.onEnterFrame = null;
   }
   return null;
};
