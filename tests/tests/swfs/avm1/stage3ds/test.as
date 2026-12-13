var stage3ds = Stage.stage3Ds;
trace("Stage3D count: " + stage3ds.length);
trace("Stage3D[0] type: " + typeof stage3ds[0]);
trace("Stage3D[4] is undefined: " + (stage3ds[4] == undefined));
trace("requestContext3D type: " + typeof stage3ds[0].requestContext3D);
