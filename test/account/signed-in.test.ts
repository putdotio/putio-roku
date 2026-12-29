import { expect, it } from "vitest";
import { runBrsCases } from "../player/brs-cases.ts";

it("opens deep links for the account that /account/info returns", async () => {
  const results = await runBrsCases<boolean>(["components/App.brs"], "test/account/signed-in.brs", {
    signed_in: { user: { user_id: 7, username: "tester" } },
    signed_out: { user: {} },
    starting: {},
  });
  expect(results).toEqual({ signed_in: true, signed_out: false, starting: false });
});
