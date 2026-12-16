import { execFile } from "node:child_process";
import { createServer } from "node:http";
import { promisify } from "node:util";
import { expect, it } from "vitest";

const run = promisify(execFile);

it.each(["default", "two_factor", "expired"])(
  "auth-prepare only validates a %s token",
  async (scope) => {
    const requests: string[] = [];
    const server = createServer((request, response) => {
      requests.push(request.method + " " + request.url?.split("?")[0]);
      response.setHeader("content-type", "application/json");
      response.end(JSON.stringify({ result: scope !== "expired", token_scope: scope, user_id: 1 }));
    });
    await new Promise<void>((resolve) => server.listen(0, "127.0.0.1", resolve));
    try {
      const address = server.address();
      if (!address || typeof address === "string") throw new Error("Expected loopback address");
      const result = run(
        process.execPath,
        ["scripts/putio-auth-harness.ts", "auth-prepare", "fixture"],
        {
          env: {
            PUTIO_CLI_TOKEN: "fixture-token",
            PUTIO_CLI_API_BASE_URL: `http://127.0.0.1:${address.port}`,
          },
        },
      );
      if (scope === "default") {
        const { stdout } = await result;
        expect(JSON.parse(stdout)).toMatchObject({ authenticated: true, profile: "fixture" });
        expect(stdout).not.toContain("fixture-token");
      } else {
        await expect(result).rejects.toThrow("fully authorized");
      }
      expect(requests).toEqual(["GET /v2/oauth2/validate"]);
    } finally {
      server.close();
    }
  },
);
