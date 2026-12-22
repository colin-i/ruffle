var stage3d = Stage.stage3Ds[0];
var errorEventCount = 0;
var errorListener = function(event) {
    errorEventCount++;
    trace("Stage3D renderer error event: " +
        (event.type == "error" &&
        event.target == stage3d &&
        event.currentTarget == stage3d &&
        !event.bubbles &&
        !event.cancelable &&
        event.eventPhase == 2 &&
        event.text.length > 0 &&
        event.errorID == 0));
};
stage3d.addEventListener("error", errorListener);
stage3d.requestContext3D();
_root.onEnterFrame = function() {
    if (errorEventCount > 0) {
        trace("Stage3D renderer error completed: " +
            (errorEventCount == 1 && stage3d.context3D == null));
        _root.onEnterFrame = null;
    }
    return null;
};
