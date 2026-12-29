import { expect, it } from "vitest";
import { runBrsCases } from "./brs-cases.ts";

it("uses only a fresh download token for the active account", async () => {
  const info = { user_id: 7, download_token: "fresh" };
  const results = await runBrsCases<string | null>(
    ["components/shared/DownloadToken.brs"],
    "test/player/download-token.brs",
    {
      valid: { info },
      switched: { info: { ...info, user_id: 8 } },
      failed: { error_type: "NETWORK_ERROR", info },
      missing: { info: { user_id: 7 } },
      blank: { info: { ...info, download_token: " " } },
      malformed: { info: { ...info, download_token: 123 } },
      offline: null,
    },
  );
  expect(results).toEqual({
    valid: "fresh",
    switched: null,
    failed: null,
    missing: null,
    blank: null,
    malformed: null,
    offline: null,
  });
});
