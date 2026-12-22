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

it("runs deferred readback and texture upload with WebGPU when available", async function () {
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
                return log.includes("WebGPU deferred: upload done=-16711936");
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
    expect(traces).to.include("WebGPU deferred: done=-16711936");
    expect(traces).to.include("Readback: frame1 texture draw completed");
    expect(traces).to.include("Readback: frame2 texture draw completed");
    expect(traces).to.include("Readback: later bitmap2 pixel:-16711936");
    expect(traces).to.include("WebGPU deferred: upload done=-16711936");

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
        // The functional readback assertions above still ran on the fallback.
        this.skip();
    }
    expect(
        usedWebGpu,
        `webgpu renderer not selected. Logs:\n${logs.join("\n")}`,
    ).to.equal(true);
});
