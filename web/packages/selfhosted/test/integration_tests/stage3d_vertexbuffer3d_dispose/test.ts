import {
    injectRuffleAndWait,
    openTest,
    setupAndPlay,
    waitForPlayerToLoad,
} from "../../utils.js";
import { expect } from "chai";

const EXPECTED_TRACES = [
    "VertexBuffer3D ByteArray upload completed",
    "VertexBuffer3D dispose vector upload rejected: true",
    "VertexBuffer3D dispose byte array upload rejected: true",
    "VertexBuffer3D dispose binding rejected: true",
    "VertexBuffer3D dispose test completed",
];

for (const renderer of ["webgl", "wgpu-webgl", "webgpu"]) {
    it(`supports ByteArray upload and rejects VertexBuffer3D use after dispose with ${renderer}`, async function () {
        await openTest(
            browser,
            "integration_tests/stage3d_vertexbuffer3d_dispose",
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
                    return log.includes("VertexBuffer3D dispose test completed");
                }, player),
            { timeout: 60000 },
        );
        const traces: string[] = await browser.execute((playerElement) => {
            return (playerElement as any).__ruffle_log__ ?? [];
        }, player);
        expect(traces).to.deep.equal(EXPECTED_TRACES);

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
                // The dispose assertions above still ran on the fallback.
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
