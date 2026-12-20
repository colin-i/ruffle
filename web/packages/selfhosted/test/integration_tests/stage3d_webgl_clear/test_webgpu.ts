import {
    assertNoMoreTraceOutput,
    injectRuffleAndWait,
    openTest,
    playAndMonitor,
} from "../../utils.js";
import { expect } from "chai";

describe("WebGPU Stage3D rendering state", () => {
    it("renders the same Stage3D scene with the webgpu renderer", async () => {
        await openTest(browser, "integration_tests/stage3d_webgl_clear");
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
        await playAndMonitor(browser, player, [
            "object",
            "Stage3D vertex and index buffer uploads completed",
            "Stage3D triangle draw completed",
            "Stage3D clear and present completed",
        ]);

        // Confirm the player actually selected webgpu, not a fallback renderer.
        const logs: string[] = await browser.execute(
            () => (window as any).__testLogs ?? [],
        );
        const usedWebGpu = logs.some((message) =>
            message.includes("Used renderer: webgpu"),
        );
        const rendererLogLines = logs.filter((message) =>
            /renderer|webgpu|panic|error/i.test(message),
        );
        expect(
            usedWebGpu,
            `webgpu renderer not selected. Relevant logs:\n${rendererLogLines.join("\n")}`,
        ).to.equal(true);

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
    });
});
