import {
    assertNoMoreTraceOutput,
    injectRuffleAndWait,
    openTest,
    playAndMonitor,
} from "../../utils.js";
import { expect } from "chai";

describe("WebGL Stage3D buffers", () => {
    it("uploads buffers and draws a magenta triangle", async () => {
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
                    (window as any).__stage3dWebGlVersion = gl.getParameter(gl.VERSION);
                    const originalBufferSubData = gl.bufferSubData.bind(gl);
                    const originalBindBuffer = gl.bindBuffer.bind(gl);
                    gl.bindBuffer = function (target: number, buffer: WebGLBuffer | null) {
                        const errorBefore =
                            target === gl.ELEMENT_ARRAY_BUFFER ? gl.getError() : null;
                        originalBindBuffer(target, buffer);
                        if (target === gl.ELEMENT_ARRAY_BUFFER) {
                            (window as any).__stage3dElementBufferBindings.push({
                                bound: !!buffer,
                                isBuffer: !!buffer && gl.isBuffer(buffer),
                                vertexArray: !!gl.getParameter(gl.VERTEX_ARRAY_BINDING),
                                current: !!gl.getParameter(gl.ELEMENT_ARRAY_BUFFER_BINDING),
                                errorBefore,
                                errorAfter: gl.getError(),
                            });
                        }
                    };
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
                        if (mode === gl.TRIANGLES && type === gl.UNSIGNED_SHORT) {
                            const errorBefore = gl.getError();
                            const currentProgram = gl.getParameter(gl.CURRENT_PROGRAM);
                            const elementBuffer = gl.getParameter(gl.ELEMENT_ARRAY_BUFFER_BINDING);
                            const attributes = [0, 1].map((index) => ({
                                enabled: gl.getVertexAttrib(index, gl.VERTEX_ATTRIB_ARRAY_ENABLED),
                                buffer: !!gl.getVertexAttrib(
                                    index,
                                    gl.VERTEX_ATTRIB_ARRAY_BUFFER_BINDING,
                                ),
                                size: gl.getVertexAttrib(index, gl.VERTEX_ATTRIB_ARRAY_SIZE),
                                type: gl.getVertexAttrib(index, gl.VERTEX_ATTRIB_ARRAY_TYPE),
                                stride: gl.getVertexAttrib(index, gl.VERTEX_ATTRIB_ARRAY_STRIDE),
                                offset: gl.getVertexAttribOffset(
                                    index,
                                    gl.VERTEX_ATTRIB_ARRAY_POINTER,
                                ),
                            }));
                            const state = {
                                currentProgram: !!currentProgram,
                                programLinked:
                                    !!currentProgram &&
                                    gl.getProgramParameter(currentProgram, gl.LINK_STATUS),
                                vertexArray: !!gl.getParameter(gl.VERTEX_ARRAY_BINDING),
                                elementBuffer: !!elementBuffer,
                                elementBufferSize: elementBuffer
                                    ? gl.getBufferParameter(
                                          gl.ELEMENT_ARRAY_BUFFER,
                                          gl.BUFFER_SIZE,
                                      )
                                    : null,
                                framebufferStatus: gl.checkFramebufferStatus(gl.FRAMEBUFFER),
                                attributes,
                            };
                            const errorDuringStateQuery = gl.getError();
                            originalDrawElements(mode, count, type, offset);
                            (window as any).__stage3dDrawCalls.push({
                                count,
                                offset,
                                errorBefore,
                                errorDuringStateQuery,
                                errorAfter: gl.getError(),
                                state,
                            });
                        } else {
                            originalDrawElements(mode, count, type, offset);
                        }
                    };
                }
                return context;
            };

            (window as any).__stage3dBufferUploads = [];
            (window as any).__stage3dElementBufferBindings = [];
            (window as any).__stage3dDrawCalls = [];
            (window as any).__stage3dWebGlVersion = null;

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
        const diagnostics = await browser.execute(() => ({
            version: (window as any).__stage3dWebGlVersion,
            elementBufferBindings: (window as any).__stage3dElementBufferBindings,
            drawCalls: (window as any).__stage3dDrawCalls,
        }));
        expect(pixel, `WebGL diagnostics: ${JSON.stringify(diagnostics)}`)
            .to.deep.equal([255, 0, 255, 255]);

        const uploads = await browser.execute(() => (window as any).__stage3dBufferUploads);
        expect(uploads).to.deep.include({ target: 0x8892, offset: 0, byteLength: 84 });
        expect(uploads).to.deep.include({ target: 0x8893, offset: 0, byteLength: 6 });

        assertNoMoreTraceOutput(browser, player);
    });
});
