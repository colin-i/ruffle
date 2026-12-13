var stage3d = Stage.stage3Ds[0];
trace("Context3D before request is null: " + (stage3d.context3D == null));

stage3d.requestContext3D();
_root.onEnterFrame = function() {
    var context3D = Stage.stage3Ds[0].context3D;
    if (context3D != null) {
        trace("Context3D after request: " + typeof context3D);
        _root.onEnterFrame = null;
    }
};
