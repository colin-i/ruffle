import { expect } from "chai";
import {
    injectRuffleAndWait,
    openTest,
    setupAndPlay,
    waitForPlayerToLoad,
} from "../../utils.js";

describe("WebGPU deferred Stage3D texture upload", () => {
    it("uploads a BitmapData immediately after drawToBitmapData", async () => {
        await openTest(
            browser,
            "integration_tests/stage3d_draw_to_bitmap_data",
            "index_webgpu_upload.html",
        );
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
                    return log.includes("Readback: later bitmap2 pixel:-16711936");
                }, player),
            { timeout: 30000 },
        );
        const traces: string[] = await browser.execute(
            (playerElement) => (playerElement as any).__ruffle_log__ ?? [],
            player,
        );
        expect(traces).to.include("Readback: later bitmap2 pixel:-16711936");
    });
});
