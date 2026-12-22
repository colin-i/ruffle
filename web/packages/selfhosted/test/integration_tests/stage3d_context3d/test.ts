import {
    injectRuffleAndWait,
    openTest,
    setupAndPlay,
    throwIfError,
    waitForPlayerToLoad,
} from "../../utils.js";
import { expect } from "chai";

const EXPECTED_TRACES = [
    "Stage3D constructor exists: true",
    "Stage3D constructor rejected: true",
    "Context3DBlendFactor constants: true",
    "Context3DBufferUsage constants: true",
    "Context3DClearMask constants: true",
    "Context3DCompareMode constants: true",
    "Context3DMipFilter constants: true",
    "Context3DProfile constants: true",
    "Context3DProgramType constants: true",
    "Context3DRenderMode constants: true",
    "Context3DStencilAction constants: true",
    "Context3DTextureFilter constants: true",
    "Context3DTextureFormat constants: true",
    "Context3DTriangleFace constants: true",
    "Context3DVertexBufferFormat constants: true",
    "Context3DWrapMode constants: true",
    "Stage3D error event fields: true",
    "Stage3D error event count: true",
    "Stage3D visible false: true",
    "Stage3D visible true: true",
    "Stage3D x property: true",
    "Stage3D invalid x rejected: true",
    "Stage3D y property: true",
    "Stage3D invalid y rejected: true",
    "requestContext3DMatchingProfiles type: function",
    "Empty matching profiles rejected: true",
    "Invalid matching profile entry rejected: true",
    "Stage3D matching profiles accepted: true",
    "Stage3D context3DCreate event: true",
    "Stage3D onContext3DCreate callback: true",
    "Context3D enableErrorChecking true: true",
    "Context3D enableErrorChecking false: false",
    "Context3D profile: baseline",
    "Context3D back buffer: 100x80",
    "Context3D driverInfo available: true",
    "Context3D max back buffer sufficient: true",
    "Context3D rectangle texture upload and binding: true",
    "Context3D default dispose clears: true",
    "Context3D old context rejects calls: true",
    "Stage3D context3DCreate event: true",
    "Stage3D onContext3DCreate callback: true",
    "Context3D dispose recreated: true",
    "Context3D recreated back buffer: 100x80",
    "Context3D dispose(false) clears: true",
    "Stage3D removed listener not called: true",
    "Stage3D context3DCreate count: true",
    "Context3D dispose test completed",
];

for (const renderer of ["webgl", "wgpu-webgl", "webgpu"]) {
    it(`checks Stage3D visible and Context3D properties/dispose with ${renderer}`, async function () {
        await openTest(
            browser,
            "integration_tests/stage3d_context3d",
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
                    return log.includes("Context3D dispose test completed");
                }, player),
            { timeout: 60000 },
        );
        await throwIfError(browser);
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
