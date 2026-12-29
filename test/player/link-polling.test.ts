import { expect, it } from "vitest";
import { runBrsCases } from "./brs-cases.ts";

it("keeps polling through a lost connection and clears the warning on recovery", async () => {
  const results = await runBrsCases(
    ["components/screens/Auth/Auth.brs"],
    "test/player/link-polling.brs",
    {
      empty: "",
      offline: JSON.stringify({ error_type: "NETWORK_ERROR" }),
      pending: JSON.stringify({ status: "OK" }),
      success: JSON.stringify({ oauth_token: "fixture" }),
    },
  );
  expect(results.empty).toEqual({ text: "No connection. Retrying…", timer: "start", delay: 3 });
  expect(results.offline).toEqual(results.empty);
  expect(results.pending).toEqual({ text: "Waiting for authentication…", timer: "start", delay: 3 });
  expect(results.success).toMatchObject({ timer: "stop" });
});
