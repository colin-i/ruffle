import {
    injectRuffleAndWait,
    openTest,
    setupAndPlay,
    throwIfError,
    waitForPlayerToLoad,
} from "../../utils.js";
import { expect } from "chai";

const EXPECTED_TRACES = ["Stage3D visibility render completed"];

for (const renderer of ["webgl", "wgpu-webgl", "webgpu"]) {
    it(`applies Stage3D visible to rendering with ${renderer}`, async function () {
        await openTest(browser, "integration_tests/stage3d_visible");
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
                    return log.includes("Stage3D visibility render completed");
                }, player),
            { timeout: 60000 },
        );
        await throwIfError(browser);
        const traces: string[] = await browser.execute((playerElement) => {
            return (playerElement as any).__ruffle_log__ ?? [];
        }, player);
        expect(traces).to.deep.equal(EXPECTED_TRACES);

        const canvas = await player.shadow$("canvas");
        const pixels = await browser.execute((element) => {
            const source = element as HTMLCanvasElement;
            const copy = document.createElement("canvas");
            copy.width = source.width;
            copy.height = source.height;
            const context = copy.getContext("2d")!;
            context.drawImage(source, 0, 0);
            const sample = (x: number, y: number) => [
                ...context.getImageData(
                    Math.floor(source.width * x),
                    Math.floor(source.height * y),
                    1,
                    1,
                ).data,
            ];
            return {
                hidden: sample(0.25, 0.25),
                visible: sample(0.75, 0.75),
                visibleAbove: sample(0.75, 0.25),
            };
        }, canvas);
        expect(pixels.visible).to.deep.equal([255, 0, 0, 255]);
        expect(pixels.hidden).to.deep.equal([255, 255, 255, 255]);
        expect(pixels.visibleAbove).to.deep.equal([255, 255, 255, 255]);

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
                // The functional pixel assertions above still ran on the fallback.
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
