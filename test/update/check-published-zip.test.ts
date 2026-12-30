import { execFileSync, spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { expect, it } from "vitest";
import { activePublicKeyPath } from "../../scripts/sign-update.ts";
import { readRepoFile, repoRoot } from "../live-test/repo-files.ts";

const backup = activePublicKeyPath.replace("active", "backup");
const current = readRepoFile(activePublicKeyPath);
const other = readRepoFile(backup);

// Stub only GitHub. The release script still reads a real ZIP and writes its own outputs.
function checkRelease(active: string, standby: string, ref = "refs/heads/main", legacy = false) {
  const dir = mkdtempSync(join(tmpdir(), "roku-release-"));
  try {
    const build = legacy ? 8 : 9;
    const tag = `v2.28.${build}`;
    const zip = `putio-roku-${tag}.zip`;
    mkdirSync(join(dir, dirname(activePublicKeyPath)), { recursive: true });
    writeFileSync(join(dir, activePublicKeyPath), active);
    writeFileSync(join(dir, backup), standby);
    writeFileSync(
      join(dir, "manifest"),
      `major_version=2\nminor_version=28\nbuild_version=0000${build}\n`,
    );
    execFileSync("zip", ["-q", zip, "manifest", activePublicKeyPath, backup], { cwd: dir });
    const digest = createHash("sha256")
      .update(readFileSync(join(dir, zip)))
      .digest("hex");
    const output = join(dir, "output");
    writeFileSync(output, "");
    const result = spawnSync("bash", ["test/update/mock-release.sh"], {
      cwd: repoRoot,
      encoding: "utf8",
      env: {
        PATH: process.env.PATH,
        GITHUB_OUTPUT: output,
        GITHUB_REPOSITORY: "example/roku",
        GITHUB_EVENT_NAME: "workflow_dispatch",
        GITHUB_SHA: "1".repeat(40),
        REQUESTED_TAG: tag,
        FIXTURE_SHA: legacy ? "b6eb0ceba38643242ee1313d1d6a4f3cfac76a8f" : "2".repeat(40),
        FIXTURE_REF: ref,
        FIXTURE_ZIP: join(dir, zip),
      },
    });
    if (result.error) throw result.error;
    return {
      status: result.status,
      stderr: result.stderr,
      output: readFileSync(output, "utf8"),
      digest,
    };
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

it.each([
  ["active", current, other],
  ["backup", other, current],
])("recovers a main release trusting the signer in its %s slot", (_, active, standby) => {
  const result = checkRelease(active, standby);
  expect(result.status, result.stderr).toBe(0);
  expect(result.output).toBe(`version=2.28.9\ndigest=${result.digest}\n`);
});

it("withholds signing inputs when neither packaged key matches", () => {
  const result = checkRelease(other, other);
  expect(result.stderr).toContain("Neither update key");
  expect(result.status).toBeGreaterThan(0);
  expect(result.output).toBe("");
});

it("rejects provenance from another ref at the same commit", () => {
  const result = checkRelease(current, other, "refs/heads/other");
  expect(result.status).toBeGreaterThan(0);
  expect(result.output).toBe("");
});

it("rejects different ZIP bytes even at the pinned v2.28.8 commit", () => {
  const result = checkRelease(current, other, "refs/heads/main", true);
  expect(result.status).toBeGreaterThan(0);
  expect(result.output).toBe("");
});
