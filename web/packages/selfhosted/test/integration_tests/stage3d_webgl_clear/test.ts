import {
    assertNoMoreTraceOutput,
    injectRuffleAndWait,
    openTest,
    playAndMonitor,
} from "../../utils.js";
import { expect } from "chai";

describe("WebGL Stage3D clear", () => {
    it("creates a context and presents the cleared back buffer", async () => {
        await openTest(browser, "integration_tests/stage3d_webgl_clear");
        await injectRuffleAndWait(browser);
        const player = await browser.$("<ruffle-object>").getElement();
        await playAndMonitor(browser, player, [
            "object",
            "Stage3D clear and present completed",
        ]);

        const canvas = await player.shadow$("canvas");
        const pixel = await browser.execute(async (element) => {
            const canvas = element as HTMLCanvasElement;
            await new Promise<void>((resolve) => {
                requestAnimationFrame(() => resolve());
            });
            const gl = canvas.getContext("webgl") || canvas.getContext("webgl2");
            if (!gl) {
                throw new Error("Ruffle did not create a WebGL context");
            }
            const pixel = new Uint8Array(4);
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
        expect(pixel).to.deep.equal([0, 0, 255, 255]);

        assertNoMoreTraceOutput(browser, player);
    });
});
