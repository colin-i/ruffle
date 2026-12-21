var stage3dClass = flash.display.Stage3D;
var context3dClass = flash.display3D.Context3D;
var indexBufferClass = flash.display3D.IndexBuffer3D;
var vertexBufferClass = flash.display3D.VertexBuffer3D;
var programClass = flash.display3D.Program3D;

trace("Stage3D classes: " +
    (typeof(stage3dClass) == "function" &&
    typeof(context3dClass) == "function" &&
    typeof(indexBufferClass) == "function" &&
    typeof(vertexBufferClass) == "function" &&
    typeof(programClass) == "function"));

trace("Context3D constants: " +
    (flash.display3D.Context3DBlendFactor.ONE == "one" &&
    flash.display3D.Context3DBufferUsage.STATIC_DRAW == "staticDraw" &&
    flash.display3D.Context3DClearMask.ALL == 7 &&
    flash.display3D.Context3DCompareMode.NOT_EQUAL == "notEqual" &&
    flash.display3D.Context3DMipFilter.MIPLINEAR == "miplinear" &&
    flash.display3D.Context3DProfile.STANDARD_EXTENDED == "standardExtended" &&
    flash.display3D.Context3DProgramType.VERTEX == "vertex" &&
    flash.display3D.Context3DRenderMode.AUTO == "auto" &&
    flash.display3D.Context3DStencilAction.KEEP == "keep" &&
    flash.display3D.Context3DTextureFilter.LINEAR == "linear" &&
    flash.display3D.Context3DTextureFormat.BGRA == "bgra" &&
    flash.display3D.Context3DTriangleFace.FRONT_AND_BACK == "frontAndBack" &&
    flash.display3D.Context3DVertexBufferFormat.FLOAT_3 == "float3" &&
    flash.display3D.Context3DWrapMode.REPEAT == "repeat"));

var stage3d = Stage.stage3Ds[0];
trace("Stage3D prototype: " + (stage3d instanceof stage3dClass));
stage3d.requestContext3D();

_root.onEnterFrame = function() {
    var context3D = stage3d.context3D;
    if (context3D != null) {
        var indexBuffer = context3D.createIndexBuffer(3);
        var vertexBuffer = context3D.createVertexBuffer(3, 3);
        var program = context3D.createProgram();
        trace("Context3D prototypes: " +
            (context3D instanceof context3dClass &&
            indexBuffer instanceof indexBufferClass &&
            vertexBuffer instanceof vertexBufferClass &&
            program instanceof programClass));
        _root.onEnterFrame = null;
    }
};
