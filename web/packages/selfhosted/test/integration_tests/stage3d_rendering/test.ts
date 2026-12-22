import {
    assertNoMoreTraceOutput,
    injectRuffleAndWait,
    openTest,
    playAndMonitor,
} from "../../utils.js";
import { expect } from "chai";

const TRACES = [
    "object",
    "Stage3D vertex and index buffer uploads completed",
    "Stage3D triangle draw completed",
    "Stage3D clear and present completed",
];

const expectCloseTo = (
    actual: number[],
    expected: number[],
    tolerance: number,
) => {
    expect(actual).to.have.length(4);
    for (let i = 0; i < 4; i++) {
        expect(actual[i]).to.be.closeTo(expected[i], tolerance);
    }
};

async function installStage3dHooks(browser: WebdriverIO.Browser) {
    await browser.execute(() => {
        // Keep the WebGL drawing buffer available for the pixel assertions below.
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
                gl.bufferSubData = function (
                    target: number,
                    offset: number,
                    data: any,
                ) {
                    if (target === 0x8892 || target === 0x8893) {
                        (window as any).__stage3dBufferUploads.push({
                            target,
                            offset,
                            byteLength: data.byteLength,
                        });
                    }
                    return originalBufferSubData(target, offset, data);
                };
                const originalCompressedTexImage2D =
                    gl.compressedTexImage2D.bind(gl);
                gl.compressedTexImage2D = function (
                    target: number,
                    level: number,
                    internalformat: number,
                    width: number,
                    height: number,
                    border: number,
                    data: Uint8Array,
                ) {
                    if (internalformat === 0x83f3) {
                        (window as any).__stage3dCompressedUploads.push({
                            level,
                            width,
                            height,
                            byteLength: data.byteLength,
                        });
                    }
                    return originalCompressedTexImage2D(
                        target,
                        level,
                        internalformat,
                        width,
                        height,
                        border,
                        data,
                    );
                };
                // wgpu's GL backend may use instanced draws, so wrap both variants.
                const wrapDraw = (name: string) => {
                    if (typeof gl[name] !== "function") {
                        return;
                    }
                    const original = gl[name].bind(gl);
                    gl[name] = function (...args: any[]) {
                        const hasSeparateBindings =
                            typeof gl.READ_FRAMEBUFFER_BINDING === "number" &&
                            typeof gl.DRAW_FRAMEBUFFER_BINDING === "number";
                        const previousReadFbo = hasSeparateBindings
                            ? gl.getParameter(gl.READ_FRAMEBUFFER_BINDING)
                            : gl.getParameter(gl.FRAMEBUFFER_BINDING);
                        const previousDrawFbo = hasSeparateBindings
                            ? gl.getParameter(gl.DRAW_FRAMEBUFFER_BINDING)
                            : previousReadFbo;
                        const restoreFramebuffers = () => {
                            if (hasSeparateBindings) {
                                gl.bindFramebuffer(
                                    gl.READ_FRAMEBUFFER,
                                    previousReadFbo,
                                );
                                gl.bindFramebuffer(
                                    gl.DRAW_FRAMEBUFFER,
                                    previousDrawFbo,
                                );
                            } else {
                                gl.bindFramebuffer(
                                    gl.FRAMEBUFFER,
                                    previousDrawFbo,
                                );
                            }
                        };
                        try {
                            original(...args);
                            const mode = args[0];
                            const type = args[2];
                            if (
                                mode === gl.TRIANGLES &&
                                type === gl.UNSIGNED_SHORT
                            ) {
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
                                // wgpu may leave a different draw framebuffer
                                // bound after the draw. Read from that target,
                                // then restore both bindings exactly.
                                const targetFbo = hasSeparateBindings
                                    ? gl.getParameter(gl.DRAW_FRAMEBUFFER_BINDING)
                                    : gl.getParameter(gl.FRAMEBUFFER_BINDING);
                                if (hasSeparateBindings) {
                                    gl.bindFramebuffer(
                                        gl.READ_FRAMEBUFFER,
                                        targetFbo,
                                    );
                                }
                                const centerPixel = new Uint8Array(4);
                                const scissorPixel = new Uint8Array(4);
                                const outsidePixel = new Uint8Array(4);
                                gl.readPixels(
                                    50,
                                    50,
                                    1,
                                    1,
                                    gl.RGBA,
                                    gl.UNSIGNED_BYTE,
                                    centerPixel,
                                );
                                gl.readPixels(
                                    42,
                                    50,
                                    1,
                                    1,
                                    gl.RGBA,
                                    gl.UNSIGNED_BYTE,
                                    scissorPixel,
                                );
                                gl.readPixels(
                                    15,
                                    50,
                                    1,
                                    1,
                                    gl.RGBA,
                                    gl.UNSIGNED_BYTE,
                                    outsidePixel,
                                );
                                (window as any).__stage3dDrawPixels.push({
                                    center: [...centerPixel],
                                    scissor: [...scissorPixel],
                                    outside: [...outsidePixel],
                                });
                            }
                        } finally {
                            restoreFramebuffers();
                        }
                    };
                };
                wrapDraw("drawElements");
                wrapDraw("drawElementsInstanced");
            }
            return context;
        };

        (window as any).__stage3dBufferUploads = [];
        (window as any).__stage3dCompressedUploads = [];
        (window as any).__stage3dDrawPixels = [];
    });
}

async function setRenderer(
    browser: WebdriverIO.Browser,
    renderer: string,
) {
    await browser.execute((preferredRenderer) => {
        window.RufflePlayer ??= {};
        window.RufflePlayer.config = {
            ...window.RufflePlayer.config,
            preferredRenderer,
            logLevel: "warn",
        };
    }, renderer);
}

// Pixel-level assertions shared by all renderers. Upload-mechanics assertions
// are renderer-specific and stay in the webgl test only.
async function expectStage3dDrawState(browser: WebdriverIO.Browser) {
    const drawPixels = await browser.execute(
        () => (window as any).__stage3dDrawPixels,
    );
    const centers = drawPixels.map((draw: any) => draw.center);
    expect(centers.slice(0, 14)).to.deep.equal([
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
        [0, 255, 0, 255],
        [0, 0, 255, 255],
        [0, 0, 255, 255],
        [0, 255, 0, 255],
    ]);
    // CompressedAlpha ATF texture (real circle.atf data): flat opaque interior
    // texel and transparent background corner, within DXT5/JPEG-XR rounding.
    // The transparent corner keeps a dark residual RGB from the ATF block's
    // color averaging (invisible with alpha blending), but alpha is 0.
    expectCloseTo(centers[14], [154, 183, 243, 255], 16);
    expectCloseTo(centers[15], [33, 40, 49, 0], 16);
    expect(centers[16]).to.equal(null);
    // Compressed cubemap: six faces sampled in +X,-X,+Y,-Y,+Z,-Z order
    const cubemapFaceChecks: Array<(c: number[]) => boolean> = [
        (c) => c[0] > 200 && c[1] < 64 && c[2] < 64, // +X: red
        (c) => c[1] > 200 && c[0] < 64 && c[2] < 64, // -X: green
        (c) => c[2] > 200 && c[0] < 64 && c[1] < 64, // +Y: blue
        (c) => c[0] > 200 && c[1] > 200 && c[2] < 64, // -Y: yellow
        (c) => c[0] > 200 && c[2] > 200 && c[1] < 64, // +Z: magenta
        (c) => c[1] > 200 && c[2] > 200 && c[0] < 64, // -Z: cyan
    ];
    cubemapFaceChecks.forEach((check, face) => {
        expect(check(centers[17 + face]), `cubemap face ${face}`).to.equal(
            true,
        );
    });
    // Streaming levels: base level 1 (green), then lowered to level 0 (red)
    expectCloseTo(centers[23], [0, 255, 0, 255], 16);
    expectCloseTo(centers[24], [255, 0, 0, 255], 16);
    // Repeated compressed upload: a second uploadCompressedTextureFromByteArray
    // call on the same texture replaces level 0 content (red -> green)
    expectCloseTo(centers[25], [255, 0, 0, 255], 16);
    expectCloseTo(centers[26], [0, 255, 0, 255], 16);
    // Mipnearest with constant UVs: LOD 0, so level 0 (red) is sampled.
    // The UV-sweep draw with mipnearest (draw 10) selects level 1 (green)
    // through screen-space derivatives instead.
    expectCloseTo(centers[27], [255, 0, 0, 255], 16);
    // Final restored frame
    expectCloseTo(centers[28], [0, 255, 0, 255], 16);
    expect(drawPixels[5].scissor).to.deep.equal([255, 0, 0, 255]);
    expect(drawPixels[6].scissor).to.deep.equal([0, 255, 0, 255]);
    expect(drawPixels[7].scissor).to.deep.equal([255, 0, 0, 255]);
    expect(drawPixels[8].samples).to.be.greaterThan(1);
    expect(drawPixels[8].scissor).to.equal(null);
    expect(drawPixels[9].scissor).to.deep.equal([255, 255, 0, 255]);
    expect(drawPixels[10].center).to.deep.equal([0, 255, 0, 255]);
    expect(drawPixels[11].center).to.deep.equal([0, 0, 255, 255]);
    expect(drawPixels[12].center).to.deep.equal([0, 0, 255, 255]);
    expect(drawPixels[13].center).to.deep.equal([0, 255, 0, 255]);
    expect(drawPixels[13].outside).to.deep.equal([0, 0, 255, 255]);
    expect(drawPixels[16].samples).to.be.greaterThan(1);
}

// Upload-mechanics assertions, specific to the webgl renderer.
async function expectUploadState(browser: WebdriverIO.Browser) {
    const uploads = await browser.execute(
        () => (window as any).__stage3dBufferUploads,
    );
    expect(uploads).to.deep.include({
        target: 0x8892,
        offset: 0,
        byteLength: 84,
    });
    expect(uploads).to.deep.include({
        target: 0x8893,
        offset: 0,
        byteLength: 6,
    });

    const compressedUploads = await browser.execute(
        () => (window as any).__stage3dCompressedUploads,
    );
    expect(compressedUploads).to.deep.equal([
        { level: 0, width: 4, height: 4, byteLength: 16 },
        { level: 1, width: 2, height: 2, byteLength: 16 },
        { level: 0, width: 16, height: 16, byteLength: 256 },
        { level: 1, width: 8, height: 8, byteLength: 64 },
        { level: 2, width: 4, height: 4, byteLength: 16 },
        // Repeated compressed upload scenario: red then green level 0
        { level: 0, width: 4, height: 4, byteLength: 16 },
        { level: 0, width: 4, height: 4, byteLength: 16 },
    ]);
}

describe("WebGL Stage3D rendering state", () => {
    it("applies WebGL Stage3D render state, textures, stencil, and MSAA", async () => {
        await openTest(browser, "integration_tests/stage3d_rendering");
        await installStage3dHooks(browser);
        await setRenderer(browser, "webgl");
        await injectRuffleAndWait(browser);
        const player = await browser.$("<ruffle-object>").getElement();
        await playAndMonitor(browser, player, TRACES);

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

        await expectStage3dDrawState(browser);
        await expectUploadState(browser);

        assertNoMoreTraceOutput(browser, player);
    });

    it("renders the same Stage3D scene with the wgpu renderer (WebGL backend)", async () => {
        await openTest(browser, "integration_tests/stage3d_rendering");
        // Capture console output in a browser-agnostic way (browser.getLogs
        // depends on vendor-specific loggingPrefs configuration).
        await browser.execute(() => {
            const w = window as any;
            const c = console as any;
            w.__testLogs = [];
            for (const level of ["log", "info", "warn", "error"]) {
                const original = c[level].bind(c);
                c[level] = (...args: any[]) => {
                    w.__testLogs.push(args.map(String).join(" "));
                    original(...args);
                };
            }
        });
        await installStage3dHooks(browser);
        await setRenderer(browser, "wgpu-webgl");
        await injectRuffleAndWait(browser);
        const player = await browser.$("<ruffle-object>").getElement();
        await playAndMonitor(browser, player, TRACES);

        // Confirm the player actually selected wgpu-webgl, not a fallback renderer.
        const logs: string[] = await browser.execute(
            () => (window as any).__testLogs ?? [],
        );
        const usedWgpuWebGl = logs.some((message) =>
            message.includes("Used renderer: wgpu-webgl"),
        );
        expect(usedWgpuWebGl).to.equal(true);

        // Read the presented frame through a 2D canvas copy (renderer-agnostic).
        const canvas = await player.shadow$("canvas");
        const pixel = await browser.execute((element) => {
            const source = element as HTMLCanvasElement;
            const copy = document.createElement("canvas");
            copy.width = source.width;
            copy.height = source.height;
            const context = copy.getContext("2d")!;
            context.drawImage(source, 0, 0);
            const data = context.getImageData(
                Math.floor(source.width / 2),
                Math.floor(source.height / 2),
                1,
                1,
            ).data;
            return [...data];
        }, canvas);
        expect(pixel).to.deep.equal([0, 255, 0, 255]);

        await expectStage3dDrawState(browser);

        assertNoMoreTraceOutput(browser, player);
    });
});

describe("WebGPU Stage3D rendering state", () => {
    it("renders the same Stage3D scene with WebGPU when available", async function () {
        await openTest(browser, "integration_tests/stage3d_rendering");
        // Capture console output in a browser-agnostic way (browser.getLogs is
        // Chrome-only and does not exist on Firefox).
        await browser.execute(() => {
            const w = window as any;
            const c = console as any;
            w.__testLogs = [];
            for (const level of ["log", "info", "warn", "error"]) {
                const original = c[level].bind(c);
                c[level] = (...args: any[]) => {
                    w.__testLogs.push(args.map(String).join(" "));
                    original(...args);
                };
            }
        });
        await installStage3dHooks(browser);
        await setRenderer(browser, "webgpu");
        await injectRuffleAndWait(browser);
        const player = await browser.$("<ruffle-object>").getElement();
        await playAndMonitor(browser, player, TRACES);

        // Read the presented frame through a 2D canvas copy (renderer-agnostic).
        const canvas = await player.shadow$("canvas");
        const pixel = await browser.execute((element) => {
            const source = element as HTMLCanvasElement;
            const copy = document.createElement("canvas");
            copy.width = source.width;
            copy.height = source.height;
            const context = copy.getContext("2d")!;
            context.drawImage(source, 0, 0);
            const data = context.getImageData(
                Math.floor(source.width / 2),
                Math.floor(source.height / 2),
                1,
                1,
            ).data;
            return [...data];
        }, canvas);
        expect(pixel).to.deep.equal([0, 255, 0, 255]);
        assertNoMoreTraceOutput(browser, player);

        const logs: string[] = await browser.execute(
            () => (window as any).__testLogs ?? [],
        );
        const usedWebGpu = logs.some((message) =>
            message.includes("Used renderer: webgpu"),
        );
        const usedFallback = logs.some(
            (message) =>
                message.includes("Used renderer:") &&
                !message.includes("Used renderer: webgpu"),
        );
        if (usedFallback && !usedWebGpu) {
            // The functional scene and pixel assertions above still ran on
            // the fallback renderer.
            this.skip();
        }
        const rendererLogLines = logs.filter((message) =>
            /renderer|webgpu|panic|error/i.test(message),
        );
        expect(
            usedWebGpu,
            `webgpu renderer not selected. Relevant logs:\n${rendererLogLines.join("\n")}`,
        ).to.equal(true);
    });
});
