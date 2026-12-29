import { expect, it } from "vitest";
import { runBrsCases } from "../player/brs-cases.ts";

it("routes links for a ready account and queues them during startup and after logout", async () => {
  const user = { user_id: 7, username: "tester" };
  const movie = { fileId: 42, mediaType: "movie", startFromChoice: "continue" };
  const results = await runBrsCases(["components/App.brs"], "test/account/signed-in.brs", {
    signed_in: { user, screen: "homeScreen" },
    browsing: { user, screen: "filesScreen" },
    signed_out: { user: {}, screen: "authScreen" },
    starting: { screen: "splashScreen" },
    no_account: { user: {}, screen: "homeScreen" },
    awaiting_config: { user, screen: "splashScreen" },
    after_logout: { user, screen: "authScreen" },
  });
  expect(results).toEqual({
    signed_in: true,
    browsing: true,
    signed_out: false,
    starting: false,
    no_account: false,
    awaiting_config: false,
    after_logout: false,
    awaiting_config_queued: movie,
    after_logout_queued: movie,
  });
});
