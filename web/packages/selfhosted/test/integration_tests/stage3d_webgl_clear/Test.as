var stage3d = Stage.stage3Ds[0];
stage3d.requestContext3D();

_root.onEnterFrame = function() {
    var context3D = stage3d.context3D;
    if (context3D != null) {
        trace(typeof(context3D));
        context3D.configureBackBuffer(100, 100, 0);
        context3D.clear(0, 0, 1, 1, 1, 0, 1);

        var vertexBuffer = context3D.createVertexBuffer(3, 7);
        vertexBuffer.uploadFromVector(new Array(-0.75, -0.75, 0, 1, 0, 1, 1, 0.75, -0.75, 0, 1, 0, 1, 1, 0, 0.75, 0, 1, 0, 1, 1), 0, 3);
        var indexBuffer = context3D.createIndexBuffer(3);
        indexBuffer.uploadFromVector(new Array(0, 1, 2), 0, 3);
        trace("Stage3D vertex and index buffer uploads completed");
        var program = context3D.createProgram();
        var vertexShader = new Array(
            160, 1, 0, 0, 0, 161, 0,
            0, 0, 0, 0, 0, 0, 15, 3, 0, 0, 0, 228, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 15, 4, 1, 0, 0, 228, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0
        );
        var fragmentShader = new Array(
            160, 1, 0, 0, 0, 161, 1,
            0, 0, 0, 0, 0, 0, 15, 3,
            0, 0, 0, 228, 4, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0
        );
        program.upload(vertexShader, fragmentShader);
        context3D.setProgram(program);
        context3D.setVertexBufferAt(0, vertexBuffer, 0, "float3");
        context3D.setVertexBufferAt(1, vertexBuffer, 3, "float4");
        context3D.drawTriangles(indexBuffer, 0, 1);
        trace("Stage3D triangle draw completed");
        context3D.present();
        trace("Stage3D clear and present completed");
        _root.onEnterFrame = null;
    }
};
