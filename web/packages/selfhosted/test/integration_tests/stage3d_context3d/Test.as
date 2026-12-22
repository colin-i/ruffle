trace("Stage3D constructor exists: " + (flash.display.Stage3D != undefined));
var constructedStage3D = null;
var stage3dConstructorRejected = false;
try
{
   constructedStage3D = new flash.display.Stage3D();
}
catch(e)
{
   stage3dConstructorRejected = true;
}
trace("Stage3D constructor rejected: " + stage3dConstructorRejected);
var blendFactor = flash.display3D.Context3DBlendFactor;
trace("Context3DBlendFactor constants: " + (blendFactor != undefined && blendFactor.DESTINATION_ALPHA == "destinationAlpha" && blendFactor.DESTINATION_COLOR == "destinationColor" && blendFactor.ONE == "one" && blendFactor.ONE_MINUS_DESTINATION_ALPHA == "oneMinusDestinationAlpha" && blendFactor.ONE_MINUS_DESTINATION_COLOR == "oneMinusDestinationColor" && blendFactor.ONE_MINUS_SOURCE_ALPHA == "oneMinusSourceAlpha" && blendFactor.ONE_MINUS_SOURCE_COLOR == "oneMinusSourceColor" && blendFactor.SOURCE_ALPHA == "sourceAlpha" && blendFactor.SOURCE_COLOR == "sourceColor" && blendFactor.ZERO == "zero"));
var bufferUsage = flash.display3D.Context3DBufferUsage;
trace("Context3DBufferUsage constants: " + (bufferUsage != undefined && bufferUsage.DYNAMIC_DRAW == "dynamicDraw" && bufferUsage.STATIC_DRAW == "staticDraw"));
var clearMask = flash.display3D.Context3DClearMask;
trace("Context3DClearMask constants: " + (clearMask != undefined && clearMask.ALL == 7 && clearMask.COLOR == 1 && clearMask.DEPTH == 2 && clearMask.STENCIL == 4));
var compareMode = flash.display3D.Context3DCompareMode;
trace("Context3DCompareMode constants: " + (compareMode != undefined && compareMode.ALWAYS == "always" && compareMode.EQUAL == "equal" && compareMode.GREATER == "greater" && compareMode.GREATER_EQUAL == "greaterEqual" && compareMode.LESS == "less" && compareMode.LESS_EQUAL == "lessEqual" && compareMode.NEVER == "never" && compareMode.NOT_EQUAL == "notEqual"));
var mipFilter = flash.display3D.Context3DMipFilter;
trace("Context3DMipFilter constants: " + (mipFilter != undefined && mipFilter.MIPLINEAR == "miplinear" && mipFilter.MIPNEAREST == "mipnearest" && mipFilter.MIPNONE == "mipnone"));
var profile = flash.display3D.Context3DProfile;
trace("Context3DProfile constants: " + (profile != undefined && profile.BASELINE == "baseline" && profile.BASELINE_CONSTRAINED == "baselineConstrained" && profile.BASELINE_EXTENDED == "baselineExtended" && profile.STANDARD == "standard" && profile.STANDARD_CONSTRAINED == "standardConstrained" && profile.STANDARD_EXTENDED == "standardExtended"));
var programType = flash.display3D.Context3DProgramType;
trace("Context3DProgramType constants: " + (programType != undefined && programType.FRAGMENT == "fragment" && programType.VERTEX == "vertex"));
var renderMode = flash.display3D.Context3DRenderMode;
trace("Context3DRenderMode constants: " + (renderMode != undefined && renderMode.AUTO == "auto" && renderMode.SOFTWARE == "software"));
var stencilAction = flash.display3D.Context3DStencilAction;
trace("Context3DStencilAction constants: " + (stencilAction != undefined && stencilAction.DECREMENT_SATURATE == "decrementSaturate" && stencilAction.DECREMENT_WRAP == "decrementWrap" && stencilAction.INCREMENT_SATURATE == "incrementSaturate" && stencilAction.INCREMENT_WRAP == "incrementWrap" && stencilAction.INVERT == "invert" && stencilAction.KEEP == "keep" && stencilAction.SET == "set" && stencilAction.ZERO == "zero"));
var textureFilter = flash.display3D.Context3DTextureFilter;
trace("Context3DTextureFilter constants: " + (textureFilter != undefined && textureFilter.ANISOTROPIC16X == "anisotropic16x" && textureFilter.ANISOTROPIC2X == "anisotropic2x" && textureFilter.ANISOTROPIC4X == "anisotropic4x" && textureFilter.ANISOTROPIC8X == "anisotropic8x" && textureFilter.LINEAR == "linear" && textureFilter.NEAREST == "nearest"));
var textureFormat = flash.display3D.Context3DTextureFormat;
trace("Context3DTextureFormat constants: " + (textureFormat != undefined && textureFormat.BGRA == "bgra" && textureFormat.BGRA_PACKED == "bgraPacked4444" && textureFormat.BGR_PACKED == "bgrPacked565" && textureFormat.COMPRESSED == "compressed" && textureFormat.COMPRESSED_ALPHA == "compressedAlpha" && textureFormat.RGBA_HALF_FLOAT == "rgbaHalfFloat"));
var triangleFace = flash.display3D.Context3DTriangleFace;
trace("Context3DTriangleFace constants: " + (triangleFace != undefined && triangleFace.BACK == "back" && triangleFace.FRONT == "front" && triangleFace.FRONT_AND_BACK == "frontAndBack" && triangleFace.NONE == "none"));
var vertexBufferFormat = flash.display3D.Context3DVertexBufferFormat;
trace("Context3DVertexBufferFormat constants: " + (vertexBufferFormat != undefined && vertexBufferFormat.BYTES_4 == "bytes4" && vertexBufferFormat.FLOAT_1 == "float1" && vertexBufferFormat.FLOAT_2 == "float2" && vertexBufferFormat.FLOAT_3 == "float3" && vertexBufferFormat.FLOAT_4 == "float4"));
var wrapMode = flash.display3D.Context3DWrapMode;
trace("Context3DWrapMode constants: " + (wrapMode != undefined && wrapMode.CLAMP == "clamp" && wrapMode.CLAMP_U_REPEAT_V == "clamp_u_repeat_v" && wrapMode.REPEAT == "repeat" && wrapMode.REPEAT_U_CLAMP_V == "repeat_u_clamp_v"));
var stage3d = Stage.stage3Ds[0];
var stage3dErrorEventCount = 0;
var stage3dErrorListener = function(event) {
   stage3dErrorEventCount++;
   trace("Stage3D error event fields: " + (event.type == "error" && event.target == stage3d && event.currentTarget == stage3d && !event.bubbles && !event.cancelable && event.eventPhase == 2 && event.text == "test error" && event.errorID == 0));
};
stage3d.addEventListener("error", stage3dErrorListener);
stage3d._dispatchContext3DError("test error");
trace("Stage3D error event count: " + (stage3dErrorEventCount == 1));
var context3DCreateEventCount = 0;
var removedContext3DListenerFired = false;
var removedContext3DListener = function(event) {
   removedContext3DListenerFired = true;
};
stage3d.addEventListener("context3DCreate", removedContext3DListener);
stage3d.removeEventListener("context3DCreate", removedContext3DListener);
var context3DCreateListener = function(event) {
   context3DCreateEventCount++;
   trace("Stage3D context3DCreate event: " + (event.type == "context3DCreate" && event.target == stage3d && event.currentTarget == stage3d && !event.bubbles && !event.cancelable && event.eventPhase == 2));
};
stage3d.addEventListener("context3DCreate", context3DCreateListener);
stage3d.addEventListener("context3DCreate", context3DCreateListener);
stage3d.onContext3DCreate = function() {
   trace("Stage3D onContext3DCreate callback: " + (this == stage3d && this.context3D != null));
};
stage3d.visible = false;
trace("Stage3D visible false: " + (stage3d.visible == false));
stage3d.visible = true;
trace("Stage3D visible true: " + (stage3d.visible == true));
stage3d.x = 10;
trace("Stage3D x property: " + (stage3d.x == 10));
var invalidXRejected = false;
try
{
   stage3d.x = -8193;
}
catch(e)
{
   invalidXRejected = true;
}
trace("Stage3D invalid x rejected: " + invalidXRejected);
stage3d.x = 0;
stage3d.y = 20;
trace("Stage3D y property: " + (stage3d.y == 20));
var invalidYRejected = false;
try
{
   stage3d.y = -8193;
}
catch(e)
{
   invalidYRejected = true;
}
trace("Stage3D invalid y rejected: " + invalidYRejected);
stage3d.y = 0;
trace("requestContext3DMatchingProfiles type: " + typeof stage3d.requestContext3DMatchingProfiles);
var emptyMatchingProfilesRejected = false;
try
{
   stage3d.requestContext3DMatchingProfiles(new Array());
}
catch(e)
{
   emptyMatchingProfilesRejected = true;
}
trace("Empty matching profiles rejected: " + emptyMatchingProfilesRejected);
var invalidMatchingProfileRejected = false;
try
{
   stage3d.requestContext3DMatchingProfiles(new Array("baseline", "invalidProfile"));
}
catch(e)
{
   invalidMatchingProfileRejected = true;
}
trace("Invalid matching profile entry rejected: " + invalidMatchingProfileRejected);
var matchingProfilesAccepted = false;
try
{
   stage3d.requestContext3DMatchingProfiles(new Array("baselineConstrained", "baseline"));
   matchingProfilesAccepted = true;
}
catch(e)
{
   matchingProfilesAccepted = false;
}
trace("Stage3D matching profiles accepted: " + matchingProfilesAccepted);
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
      trace("Stage3D removed listener not called: " + !removedContext3DListenerFired);
      trace("Stage3D context3DCreate count: " + (context3DCreateEventCount == 2));
      trace("Context3D dispose test completed");
      _root.onEnterFrame = null;
   }
   return null;
};
