import {
    injectRuffleAndWait,
    openTest,
    setupAndPlay,
    throwIfError,
    waitForPlayerToLoad,
} from "../../utils.js";
import { expect } from "chai";

const EXPECTED_TRACES = [
    "Rectangle texture ByteArray constants: true",
    "Rectangle texture short ByteArray constants rejected: true",
    "Rectangle texture matrix constants: true",
    "Rectangle texture short matrix rejected: true",
    "Rectangle texture out-of-range matrix rejected: true",
    "Rectangle texture draw completed",
];

for (const renderer of ["webgl", "wgpu-webgl", "webgpu"]) {
    it(`renders a rectangle texture with ByteArray and matrix constants using ${renderer}`, async function () {
        await openTest(
            browser,
            "integration_tests/stage3d_rectangle_texture",
        );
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
                return originalGetContext.call(this, contextId, options);
            };
        });
        await browser.execute((preferredRenderer) => {
            window.RufflePlayer ??= {};
            window.RufflePlayer.config = {
                ...window.RufflePlayer.config,
                preferredRenderer,
                logLevel: "warn",
            };
        }, renderer);
        await injectRuffleAndWait(browser);
        const player = await browser.$("<ruffle-object>").getElement();
        await waitForPlayerToLoad(browser, player);
        await setupAndPlay(browser, player);
        await browser.waitUntil(
            async () =>
                await browser.execute((playerElement) => {
                    const log = (playerElement as any).__ruffle_log__ ?? [];
                    return log.includes("Rectangle texture draw completed");
                }, player),
            { timeout: 60000 },
        );
        await throwIfError(browser);
        const traces: string[] = await browser.execute((playerElement) => {
            return (playerElement as any).__ruffle_log__ ?? [];
        }, player);
        expect(traces).to.deep.equal(EXPECTED_TRACES);

        const canvas = await player.shadow$("canvas");
        const pixel = await browser.execute((element) => {
            const source = element as HTMLCanvasElement;
            const copy = document.createElement("canvas");
            copy.width = source.width;
            copy.height = source.height;
            const context = copy.getContext("2d")!;
            context.drawImage(source, 0, 0);
            return [
                ...context.getImageData(
                    Math.floor(source.width / 2),
                    Math.floor(source.height / 2),
                    1,
                    1,
                ).data,
            ];
        }, canvas);
        expect(pixel).to.deep.equal([255, 0, 0, 255]);

        const logs: string[] = await browser.execute(
            () => (window as any).__testLogs ?? [],
        );
        if (renderer === "webgpu") {
            const usedWebGpu = logs.some((message) =>
                message.includes("Used renderer: webgpu"),
            );
            const usedFallback = logs.some(
                (message) =>
                    message.includes("Used renderer:") &&
                    !message.includes("Used renderer: webgpu"),
            );
            if (usedFallback && !usedWebGpu) {
                // The functional pixel assertion above still ran on the fallback.
                this.skip();
            }
            expect(
                usedWebGpu,
                `webgpu renderer not selected. Logs:\n${logs.join("\n")}`,
            ).to.equal(true);
        } else {
            expect(
                logs.some((message) =>
                    message.includes(`Used renderer: ${renderer}`),
                ),
            ).to.equal(true);
        }
    });
}
