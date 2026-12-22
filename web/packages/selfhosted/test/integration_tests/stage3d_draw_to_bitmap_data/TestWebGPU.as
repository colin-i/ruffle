var stage3d = Stage.stage3Ds[0];
stage3d.requestContext3D();
var phase = 1;
var frame = 0;
var bitmap = null;
var bitmap1 = null;
var bitmap2 = null;
var context3D = null;
var indexBuffer = null;
var textureVertexShader = new Array(160,1,0,0,0,161,0,0,0,0,0,0,0,15,3,0,0,0,228,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,15,4,2,0,0,228,0,0,0,0,0,0,0,0,0,0,0,0);
var textureFragmentShader = new Array(160,1,0,0,0,161,1,40,0,0,0,0,0,15,2,0,0,0,228,4,0,0,0,0,0,0,0,5,0,0,0,3,0,0,0,1,0,15,2,0,0,0,228,2,0,0,0,0,0,0,228,1,0,0,0,0,0,0,0,0,0,15,3,1,0,0,228,2,0,0,0,0,0,0,0,0,0,0,0);

_root.onEnterFrame = function() {
   context3D = stage3d.context3D;
   if(context3D == null)
   {
      return null;
   }

   if(phase == 1)
   {
      frame++;
      if(frame == 1)
      {
         context3D.configureBackBuffer(100,100,0,true);
         context3D.clear(0,1,0,1,1,0,3);
         bitmap = new flash.display.BitmapData(100,100,true,0);
         context3D.drawToBitmapData(bitmap);
         bitmap.setPixel32(10,10,0xFF0000FF);
         bitmap.setPixel(50,50,0xFF00FF);
         trace("WebGPU deferred: overlay=" + bitmap.getPixel32(10,10));
         trace("WebGPU deferred: drawn");
         context3D.present();
      }
      else
      {
         if(frame == 2)
         {
            trace("WebGPU deferred: overlay later=" + bitmap.getPixel32(10,10));
         }
         var pixel = bitmap.getPixel32(60,60);
         trace("WebGPU deferred: pixel " + frame + "=" + pixel);
         if(pixel == -16711936 || frame >= 30)
         {
            trace("WebGPU deferred: preserve alpha later=" + bitmap.getPixel32(50,50));
            trace("WebGPU deferred: done=" + pixel);
            phase = 2;
            frame = 0;
         }
      }
      return null;
   }

   frame++;
   trace("Readback: frame " + frame + " context3D=" + stage3d.context3D);
   if(frame == 1)
   {
      context3D.configureBackBuffer(100,100,0,true);
      context3D.clear(1,0,0,1,1,0,3);
      bitmap1 = new flash.display.BitmapData(100,100,true,0);
      var vertexBuffer = context3D.createVertexBuffer(3,3);
      vertexBuffer.uploadFromVector(new Array(-0.75,-0.75,0,0.75,-0.75,0,0,0.75,0),0,3);
      context3D.setVertexBufferAt(0,vertexBuffer,0,"float3");
      indexBuffer = context3D.createIndexBuffer(3);
      indexBuffer.uploadFromVector(new Array(0,2,1),0,3);
      var textureProgram = context3D.createProgram();
      textureProgram.upload(textureVertexShader,textureFragmentShader);
      context3D.setProgram(textureProgram);
      context3D.setProgramConstantsFromVector("fragment",0,new Array(1,1,1,1));
      context3D.setSamplerStateAt(0,"clamp","nearest","mipnone");
      var textureCoordinates = context3D.createVertexBuffer(3,2);
      textureCoordinates.uploadFromVector(new Array(0.5,0.5,0.5,0.5,0.5,0.5),0,3);
      context3D.setVertexBufferAt(2,textureCoordinates,0,"float2");
      var redPixel = new flash.display.BitmapData(1,1,true,0);
      redPixel.setPixel32(0,0,-65536);
      var redTexture = context3D.createTexture(1,1,"bgra",false,0);
      redTexture.uploadFromBitmapData(redPixel);
      context3D.setTextureAt(0,redTexture);
      context3D.drawTriangles(indexBuffer,0,1);
      trace("Readback: frame1 texture draw completed");
      context3D.clear(0,1,0,1,1,0,3);
      try
      {
         context3D.drawToBitmapData(bitmap1);
         trace("Readback: frame1 drawn");
         trace("Readback: frame1 pixel:" + bitmap1.getPixel32(50,50));
      }
      catch(e)
      {
         trace("Readback: drawToBitmapData unsupported");
         _root.onEnterFrame = null;
         return null;
      }
      context3D.present();
   }
   else if(frame == 2)
   {
      var stageTexture = context3D.createTexture(100,100,"bgra",false,0);
      stageTexture.uploadFromBitmapData(bitmap1);
      context3D.setTextureAt(0,stageTexture);
      context3D.clear(0,0,0,1);
      context3D.drawTriangles(indexBuffer,0,1);
      trace("Readback: frame2 texture draw completed");
      bitmap2 = new flash.display.BitmapData(100,100,true,0);
      context3D.drawToBitmapData(bitmap2);
      trace("Readback: frame2 bitmap2 pixel:" + bitmap2.getPixel32(50,50));
      context3D.present();
   }
   else if(frame > 2)
   {
      var laterPixel = bitmap2.getPixel32(50,50);
      trace("Readback: later bitmap2 pixel:" + laterPixel);
      if(laterPixel == -16711936)
      {
         trace("WebGPU deferred: upload done=" + laterPixel);
         _root.onEnterFrame = null;
      }
      else
      {
         context3D.present();
      }
   }
   return null;
};
