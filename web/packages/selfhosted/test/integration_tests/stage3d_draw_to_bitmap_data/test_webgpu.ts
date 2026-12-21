import { expect } from "chai";
import {
    injectRuffleAndWait,
    openTest,
    setupAndPlay,
    waitForPlayerToLoad,
} from "../../utils.js";

describe("WebGPU deferred Stage3D readback", () => {
    it("resolves drawToBitmapData pixels after the GPU map completes", async () => {
        await openTest(
            browser,
            "integration_tests/stage3d_draw_to_bitmap_data",
            "index_webgpu.html",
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
        });
        await browser.execute(() => {
            window.RufflePlayer ??= {};
            window.RufflePlayer.config = {
                ...window.RufflePlayer.config,
                preferredRenderer: "webgpu",
                logLevel: "warn",
            };
        });
        await injectRuffleAndWait(browser);
        const player = await browser.$("<ruffle-object>").getElement();
        await waitForPlayerToLoad(browser, player);
        await setupAndPlay(browser, player);
        await browser.waitUntil(
            async () =>
                await browser.execute((playerElement) => {
                    const log = (playerElement as any).__ruffle_log__ ?? [];
                    return log.some((message) =>
                        message.startsWith("WebGPU deferred: done="),
                    );
                }, player),
            { timeout: 30000 },
        );
        const traces: string[] = await browser.execute(
            (playerElement) => (playerElement as any).__ruffle_log__ ?? [],
            player,
        );
        expect(traces).to.include("WebGPU deferred: drawn");
        expect(traces).to.include("WebGPU deferred: overlay=-16776961");
        expect(traces).to.include("WebGPU deferred: overlay later=-16776961");
        expect(traces).to.include("WebGPU deferred: preserve alpha later=-65281");
        expect(traces[traces.length - 1]).to.equal(
            "WebGPU deferred: done=-16711936",
        );
        const logs: string[] = await browser.execute(
            () => (window as any).__testLogs ?? [],
        );
        expect(
            logs.some((message) => message.includes("Used renderer: webgpu")),
            `webgpu renderer not selected. Logs:\n${logs.join("\n")}`,
        ).to.equal(true);
    });
});
