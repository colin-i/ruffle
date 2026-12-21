import {
    injectRuffleAndWait,
    openTest,
    setupAndPlay,
    waitForPlayerToLoad,
} from "../../utils.js";
import { expect } from "chai";

const EXPECTED_TRACES = [
    "Readback: frame 1 context3D=[object Object]",
    "Readback: frame1 texture draw completed",
    "Readback: frame1 drawn",
    "Readback: frame1 pixel:-16711936",
    "Readback: frame 2 context3D=[object Object]",
    "Readback: frame2 texture draw completed",
    "Readback: frame2 bitmap2 pixel:-16711936",
];

for (const renderer of ["webgl", "wgpu-webgl"]) {
    it(`reads back the AVM1 Stage3D back buffer with ${renderer}`, async () => {
        await openTest(
            browser,
            "integration_tests/stage3d_draw_to_bitmap_data",
        );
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
                    return log.some((message: string) =>
                        message.includes("Readback: frame2 bitmap2 pixel:"),
                    );
                }, player),
            { timeout: 60000 },
        );
        const traces: string[] = await browser.execute((playerElement) => {
            return (playerElement as any).__ruffle_log__ ?? [];
        }, player);
        expect(traces).to.deep.equal(EXPECTED_TRACES);
    });
}
