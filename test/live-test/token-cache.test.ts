import { execFile } from "node:child_process";
import { chmod, mkdir, mkdtemp, readFile, readdir, rm, stat, writeFile } from "node:fs/promises";
import { createServer } from "node:http";
import { tmpdir } from "node:os";
import { delimiter, join } from "node:path";
import { promisify } from "node:util";
import { afterEach, beforeEach, expect, it } from "vitest";
import { readCachedToken, writeCachedToken } from "../../scripts/token-cache.ts";

const run = promisify(execFile);
const token = "fixture-app-token";

const fakeAge = `#!/usr/bin/env node
const { readFileSync } = require("node:fs");
const [mode, flag, identity, file] = process.argv.slice(2);
if (mode === "--version") process.exit(0);
if (flag !== "-i" || !readFileSync(identity, "utf8")) process.exit(2);
if (mode === "-e") {
  process.stdout.write("sealed:" + readFileSync(0).toString("base64"));
} else {
  const sealed = readFileSync(file, "utf8");
  if (!sealed.startsWith("sealed:")) process.exit(1);
  process.stdout.write(Buffer.from(sealed.slice(7), "base64"));
}
`;

let root: string;
let cache: string;
const saved = { identity: process.env.FNOX_AGE_KEY_FILE, path: process.env.PATH };

beforeEach(async () => {
  root = await mkdtemp(join(tmpdir(), "putio-roku-cache-"));
  cache = join(root, "cache", "1-3776.token.age");
  await mkdir(join(root, "bin"));
  await writeFile(join(root, "bin", "age"), fakeAge);
  await chmod(join(root, "bin", "age"), 0o755);
  await writeFile(join(root, "age.txt"), "identity");
  process.env.FNOX_AGE_KEY_FILE = join(root, "age.txt");
  process.env.PATH = [join(root, "bin"), saved.path].join(delimiter);
});

afterEach(async () => {
  process.env.PATH = saved.path;
  if (saved.identity === undefined) delete process.env.FNOX_AGE_KEY_FILE;
  else process.env.FNOX_AGE_KEY_FILE = saved.identity;
  await rm(root, { force: true, recursive: true });
});

async function appToken(env: NodeJS.ProcessEnv = {}) {
  const requests: string[] = [];
  const server = createServer((request, response) => {
    requests.push(`${request.method} ${request.url?.split("?")[0]}`);
    response.setHeader("content-type", "application/json");
    response.end(JSON.stringify({ result: true, token_scope: "default", user_id: 1 }));
  });
  await new Promise<void>((resolve) => server.listen(0, "127.0.0.1", resolve));
  try {
    const address = server.address();
    if (!address || typeof address === "string") throw new Error("Expected loopback address");
    const result = await run(
      process.execPath,
      ["scripts/putio-auth-harness.ts", "app-token", "fixture"],
      {
        env: {
          FNOX_AGE_KEY_FILE: process.env.FNOX_AGE_KEY_FILE,
          PATH: process.env.PATH,
          PUTIO_CLI_API_BASE_URL: `http://127.0.0.1:${address.port}`,
          PUTIO_CLI_TOKEN: "fixture-token",
          PUTIO_ROKU_TOKEN_CACHE: join(root, "cache"),
          ...env,
        },
      },
    ).then(
      ({ stdout }) => ({ output: stdout, ok: true }),
      (error: unknown) => ({ output: String(error), ok: false }),
    );
    return { ...result, requests };
  } finally {
    server.close();
  }
}

it("keeps only the encrypted token on disk", async () => {
  writeCachedToken(cache, token);

  expect(await readdir(join(root, "cache"))).toEqual(["1-3776.token.age"]);
  expect(await readFile(cache, "utf8")).not.toContain(token);
  expect((await stat(cache)).mode & 0o777).toBe(0o600);
  expect(readCachedToken(cache)).toBe(token);
});

it("reuses the encrypted token without a device code", async () => {
  writeCachedToken(cache, token);
  const { ok, output, requests } = await appToken();

  expect(ok).toBe(true);
  expect(JSON.parse(output)).toMatchObject({ source: "cache", tokenFile: cache });
  expect(output).not.toContain(token);
  expect(new Set(requests)).toEqual(new Set(["GET /v2/oauth2/validate"]));
});

it("stops before a device code when the cache cannot be decrypted", async () => {
  await mkdir(join(root, "cache"));
  await writeFile(cache, "damaged");
  const { ok, output, requests } = await appToken();

  expect(ok).toBe(false);
  expect(output).toContain("could not decrypt");
  expect(new Set(requests)).toEqual(new Set(["GET /v2/oauth2/validate"]));
});

it.each(["missing.txt", "empty.txt"])("stops before any request with %s", async (identity) => {
  await writeFile(join(root, "empty.txt"), "");
  const { ok, output, requests } = await appToken({ FNOX_AGE_KEY_FILE: join(root, identity) });

  expect(ok).toBe(false);
  expect(output).toContain("no usable age identity");
  expect(requests).toEqual([]);
});
