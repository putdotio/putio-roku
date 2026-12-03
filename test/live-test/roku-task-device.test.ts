import { afterEach, describe, expect, it, vi } from "vitest";

const rokit = vi.hoisted(() => ({ checkDevice: vi.fn() }));

vi.mock("@putdotio/rokit", () => ({
  checkDevice: rokit.checkDevice,
  deleteInstalledChannel: vi.fn(),
  installPackage: vi.fn(),
  launchApp: vi.fn(),
  queryEcp: vi.fn(),
}));

const { checkRokuDevTarget } = await import("../../scripts/roku-task/device.ts");

describe("checkRokuDevTarget", () => {
  afterEach(() => {
    vi.unstubAllEnvs();
    vi.restoreAllMocks();
  });

  it("names the last ECP failure when the device never becomes ready", async () => {
    vi.stubEnv("ROKU_DEV_TARGET", "192.0.2.1");
    vi.stubEnv("ROKU_ECP_WAIT_ATTEMPTS", "1");
    vi.spyOn(console, "log").mockImplementation(() => undefined);
    const failure = new Error("GET /query/device-info failed: fetch failed");
    rokit.checkDevice.mockRejectedValue(failure);

    const result = checkRokuDevTarget();

    await expect(result).rejects.toThrow(
      "Roku ECP did not become ready after 1 attempt(s): GET /query/device-info failed: fetch failed",
    );
    await expect(result).rejects.toHaveProperty("cause", failure);
  });
});
