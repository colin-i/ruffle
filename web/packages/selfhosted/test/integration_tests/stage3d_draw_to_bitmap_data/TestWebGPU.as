var stage3d = Stage.stage3Ds[0];
stage3d.requestContext3D();
var frame = 0;
var bitmap = null;
var context3D = null;
_root.onEnterFrame = function() {
   context3D = stage3d.context3D;
   if(context3D == null)
   {
      return null;
   }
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
         _root.onEnterFrame = null;
      }
   }
   return null;
};
