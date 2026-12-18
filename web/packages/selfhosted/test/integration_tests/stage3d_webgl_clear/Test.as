var stage3d = Stage.stage3Ds[0];
stage3d.requestContext3D();

_root.onEnterFrame = function() {
    var context3D = stage3d.context3D;
    if (context3D != null) {
        trace(typeof(context3D));
        context3D.configureBackBuffer(100, 100, 0);
        context3D.clear(0, 0, 1, 1, 1, 0, 1);
        context3D.present();
        trace("Stage3D clear and present completed");
        _root.onEnterFrame = null;
    }
};
