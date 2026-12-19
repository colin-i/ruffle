import {
    assertNoMoreTraceOutput,
    injectRuffleAndWait,
    openTest,
    playAndMonitor,
} from "../../utils.js";
import { expect } from "chai";

describe("WebGL Stage3D rendering state", () => {
    it("applies WebGL Stage3D render state, textures, stencil, and MSAA", async () => {
        await openTest(browser, "integration_tests/stage3d_webgl_clear");
        await browser.execute(() => {
            // Keep the WebGL drawing buffer available for the pixel assertion below.
            const canvasPrototype = HTMLCanvasElement.prototype as any;
            const originalGetContext = canvasPrototype.getContext;
            canvasPrototype.getContext = function (
                this: HTMLCanvasElement,
                contextId: string,
                options?: Record<string, unknown>,
            ) {
                if (contextId === "webgl" || contextId === "webgl2") {
                    options = { ...options, preserveDrawingBuffer: true };
                }
                const context = originalGetContext.call(this, contextId, options);
                if ((contextId === "webgl" || contextId === "webgl2") && context) {
                    const gl = context as any;
                    if (gl.__stage3dUploadHookInstalled) {
                        return context;
                    }
                    gl.__stage3dUploadHookInstalled = true;
                    const originalBufferSubData = gl.bufferSubData.bind(gl);
                    gl.bufferSubData = function (target: number, offset: number, data: any) {
                        if (target === 0x8892 || target === 0x8893) {
                            (window as any).__stage3dBufferUploads.push({
                                target,
                                offset,
                                byteLength: data.byteLength,
                            });
                        }
                        return originalBufferSubData(target, offset, data);
                    };
                    const originalDrawElements = gl.drawElements.bind(gl);
                    gl.drawElements = function (
                        mode: number,
                        count: number,
                        type: number,
                        offset: number,
                    ) {
                        originalDrawElements(mode, count, type, offset);
                        if (mode === gl.TRIANGLES && type === gl.UNSIGNED_SHORT) {
                            const samples = gl.getParameter(gl.SAMPLES);
                            if (samples > 0) {
                                (window as any).__stage3dDrawPixels.push({
                                    samples,
                                    center: null,
                                    scissor: null,
                                    outside: null,
                                });
                                return;
                            }
                            const centerPixel = new Uint8Array(4);
                            const scissorPixel = new Uint8Array(4);
                            const outsidePixel = new Uint8Array(4);
                            gl.readPixels(50, 50, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, centerPixel);
                            gl.readPixels(42, 50, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, scissorPixel);
                            gl.readPixels(15, 50, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, outsidePixel);
                            (window as any).__stage3dDrawPixels.push({
                                center: [...centerPixel],
                                scissor: [...scissorPixel],
                                outside: [...outsidePixel],
                            });
                        }
                    };
                }
                return context;
            };

            (window as any).__stage3dBufferUploads = [];
            (window as any).__stage3dDrawPixels = [];

            window.RufflePlayer ??= {};
            window.RufflePlayer.config = {
                ...window.RufflePlayer.config,
                preferredRenderer: "webgl",
                logLevel: "warn",
            };
        });
        await injectRuffleAndWait(browser);
        const player = await browser.$("<ruffle-object>").getElement();
        await playAndMonitor(browser, player, [
            "object",
            "Stage3D vertex and index buffer uploads completed",
            "Stage3D triangle draw completed",
            "Stage3D clear and present completed",
        ]);

        const canvas = await player.shadow$("canvas");
        const pixel = await browser.execute((element) => {
            const canvas = element as HTMLCanvasElement;
            const gl = canvas.getContext("webgl") || canvas.getContext("webgl2");
            if (!gl) {
                throw new Error("Ruffle did not create a WebGL context");
            }
            const pixel = new Uint8Array(4);
            // Stage3D is rendered at (0, 0) with a 100x100 back buffer.
            // WebGL readPixels uses a bottom-left origin, so sample its center.
            gl.readPixels(
                Math.floor(canvas.width / 2),
                Math.floor(canvas.height / 2),
                1,
                1,
                gl.RGBA,
                gl.UNSIGNED_BYTE,
                pixel,
            );
            return [...pixel];
        }, canvas);
        expect(pixel).to.deep.equal([0, 255, 0, 255]);

        const drawPixels = await browser.execute(() => (window as any).__stage3dDrawPixels);
        expect(drawPixels.map((draw: any) => draw.center)).to.deep.equal([
            [255, 0, 255, 255],
            [255, 0, 255, 255],
            [191, 0, 255, 255],
            [255, 0, 0, 255],
            [255, 0, 0, 255],
            [0, 0, 255, 255],
            [0, 255, 0, 255],
            [255, 0, 0, 255],
            null,
            [255, 255, 0, 255],
            [255, 0, 0, 255],
            [0, 0, 255, 255],
            [0, 0, 255, 255],
            [0, 255, 0, 255],
            null,
        ]);
        expect(drawPixels[5].scissor).to.deep.equal([255, 0, 0, 255]);
        expect(drawPixels[6].scissor).to.deep.equal([0, 255, 0, 255]);
        expect(drawPixels[7].scissor).to.deep.equal([255, 0, 0, 255]);
        expect(drawPixels[8].samples).to.be.greaterThan(1);
        expect(drawPixels[8].scissor).to.equal(null);
        expect(drawPixels[9].scissor).to.deep.equal([255, 255, 0, 255]);
        expect(drawPixels[10].center).to.deep.equal([255, 0, 0, 255]);
        expect(drawPixels[11].center).to.deep.equal([0, 0, 255, 255]);
        expect(drawPixels[12].center).to.deep.equal([0, 0, 255, 255]);
        expect(drawPixels[13].center).to.deep.equal([0, 255, 0, 255]);
        expect(drawPixels[13].outside).to.deep.equal([0, 0, 255, 255]);
        expect(drawPixels[14].samples).to.be.greaterThan(1);

        const uploads = await browser.execute(() => (window as any).__stage3dBufferUploads);
        expect(uploads).to.deep.include({ target: 0x8892, offset: 0, byteLength: 84 });
        expect(uploads).to.deep.include({ target: 0x8893, offset: 0, byteLength: 6 });

        assertNoMoreTraceOutput(browser, player);
    });
});
