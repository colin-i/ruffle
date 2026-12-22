import {
    injectRuffleAndWait,
    openTest,
    setupAndPlay,
    throwIfError,
    waitForPlayerToLoad,
} from "../../utils.js";
import { expect } from "chai";

const EXPECTED_TRACES = [
    "Stage3D renderer error event: true",
    "Stage3D renderer error completed: true",
];

it("dispatches Stage3D error when Context3D creation fails with canvas renderer", async function () {
    await openTest(browser, "integration_tests/stage3d_error");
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
            preferredRenderer: "canvas",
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
                return log.includes("Stage3D renderer error completed: true");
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
    expect(
        logs.some((message) => message.includes("Used renderer: canvas")),
    ).to.equal(true);
});
