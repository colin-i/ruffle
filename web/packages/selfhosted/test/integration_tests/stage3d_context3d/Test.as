var stage3d = Stage.stage3Ds[0];
stage3d.requestContext3D();
var phase = 0;
var oldContext = null;

_root.onEnterFrame = function() {
   var context3D = stage3d.context3D;
   if(context3D == null)
   {
      return null;
   }

   if(phase == 0)
   {
      phase = 1;
      oldContext = context3D;
      context3D.enableErrorChecking = true;
      trace("Context3D enableErrorChecking true: " + context3D.enableErrorChecking);
      context3D.enableErrorChecking = false;
      trace("Context3D enableErrorChecking false: " + context3D.enableErrorChecking);
      context3D.configureBackBuffer(100,80,0,true);
      trace("Context3D profile: " + context3D.profile);
      trace("Context3D back buffer: " + context3D.backBufferWidth + "x" + context3D.backBufferHeight);
      trace("Context3D driverInfo available: " + (context3D.driverInfo != null && context3D.driverInfo.length > 0));
      trace("Context3D max back buffer sufficient: " + (context3D.maxBackBufferWidth >= 100 && context3D.maxBackBufferHeight >= 80));
      var rectangleTexture = context3D.createRectangleTexture(2,2,"bgra",false);
      var rectangleBitmap = new flash.display.BitmapData(2,2,false,0xFF00FF00);
      rectangleTexture.uploadFromBitmapData(rectangleBitmap);
      context3D.setTextureAt(0,rectangleTexture);
      trace("Context3D rectangle texture upload and binding: true");
      context3D.dispose();
      trace("Context3D default dispose clears: " + (stage3d.context3D == null));
      var rejected = false;
      try
      {
         oldContext.clear();
      }
      catch(e)
      {
         rejected = true;
      }
      trace("Context3D old context rejects calls: " + rejected);
      return null;
   }

   if(phase == 1)
   {
      if(context3D == oldContext)
      {
         return null;
      }
      phase = 2;
      trace("Context3D dispose recreated: " + (context3D != oldContext));
      context3D.configureBackBuffer(100,80,0,true);
      trace("Context3D recreated back buffer: " + context3D.backBufferWidth + "x" + context3D.backBufferHeight);
      context3D.clear(0,0,1,1);
      context3D.present();
      context3D.dispose(false);
      trace("Context3D dispose(false) clears: " + (stage3d.context3D == null));
      trace("Context3D dispose test completed");
      _root.onEnterFrame = null;
   }
   return null;
};
