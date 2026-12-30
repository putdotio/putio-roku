import { spawnSync } from "node:child_process";
import { createHash, createPublicKey, generateKeyPairSync } from "node:crypto";
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { readRepoFile, repoRoot } from "../live-test/repo-files.ts";
import {
  activePublicKeyPath,
  buildSignedMessage,
  signUpdate,
  verifyUpdate,
} from "../../scripts/sign-update.ts";

function keyPair() {
  return generateKeyPairSync("rsa", {
    modulusLength: 3072,
    publicKeyEncoding: { type: "spki", format: "pem" },
    privateKeyEncoding: { type: "pkcs8", format: "pem" },
  });
}

describe("update signing", () => {
  const signer = keyPair();
  const zip = Buffer.from("PK\u0003\u0004 release bytes");
  const manifest = signUpdate(zip, "2.28.0", signer.privateKey);

  describe("production signer", () => {
    // Read the literal Bash block from the workflow; never pass through the caller's secrets.
    const workflow = readRepoFile(".github/workflows/release.yml");
    const step = workflow.split("        id: sign_manifest\n");
    expect(step).toHaveLength(2);
    const signerStep = step[1].split("\n      - ", 1)[0];
    const script = signerStep.split("\n        run: |\n")[1];
    if (!script) throw new Error("Expected inline sign_manifest script");
    const bash = script.replace(/^          /gm, "");
    const digest = createHash("sha256").update(zip).digest("hex");

    function runSigner(version: string, sha256: string, active = signer.publicKey) {
      const cwd = mkdtempSync(join(tmpdir(), "roku-sign-"));
      try {
        writeFileSync(join(cwd, "active.pem"), active);
        const result = spawnSync("bash", ["-e", "-c", bash], {
          cwd,
          env: {
            PATH: process.env.PATH,
            VERSION: version,
            DIGEST: sha256,
            SIGNING_KEY: signer.privateKey,
          },
          encoding: "utf8",
        });
        if (result.error) throw result.error;
        const path = join(cwd, "version.json");
        return {
          status: result.status,
          stderr: result.stderr,
          output: existsSync(path) ? JSON.parse(readFileSync(path, "utf8")) : undefined,
        };
      } finally {
        rmSync(cwd, { recursive: true, force: true });
      }
    }

    it("produces a manifest accepted by the independent Node verifier", () => {
      const { status, stderr, output } = runSigner("2.28.0", digest);
      expect(status, stderr).toBe(0);
      expect(output).toEqual({
        version: "2.28.0",
        sha256: digest,
        signature: expect.stringMatching(/^[A-Za-z0-9+/]+={0,2}$/),
      });
      expect(verifyUpdate(output, zip, signer.publicKey)).toBe(true);
      expect(verifyUpdate({ ...output, version: "2.28.1" }, zip, signer.publicKey)).toBe(false);
      expect(verifyUpdate(output, Buffer.from("changed"), signer.publicKey)).toBe(false);
    });

    it.each([
      ["padded version", "2.28.00", digest, signer.publicKey],
      ["short digest", "2.28.0", digest.slice(1), signer.publicKey],
      ["uppercase digest", "2.28.0", digest.toUpperCase(), signer.publicKey],
      ["wrong active key", "2.28.0", digest, readRepoFile(activePublicKeyPath)],
    ])("refuses %s without emitting a manifest", (_, version, sha256, active) => {
      const { status, output } = runSigner(version, sha256, active);
      expect(status).toBeGreaterThan(0);
      expect(output).toBeUndefined();
    });
  });

  it("binds version and ZIP hash in the message the device rebuilds", () => {
    expect(buildSignedMessage("2.19.0", "ab").split("\n")).toEqual([
      "putio-roku-update-v1",
      "2.19.0",
      "ab",
      "",
    ]);
    expect(manifest.sha256).toMatch(/^[0-9a-f]{64}$/);
    expect(manifest.signature).toMatch(/^[A-Za-z0-9+/]+={0,2}$/);
  });

  it("accepts the signed ZIP and refuses every tampered input", () => {
    const flipped = Buffer.from(manifest.signature, "base64");
    flipped[0] ^= 1;

    expect(verifyUpdate(manifest, zip, signer.publicKey)).toBe(true);
    expect(verifyUpdate(manifest, Buffer.concat([zip, Buffer.from("x")]), signer.publicKey)).toBe(
      false,
    );
    expect(verifyUpdate({ ...manifest, version: "2.29.0" }, zip, signer.publicKey)).toBe(false);
    expect(
      verifyUpdate({ ...manifest, signature: flipped.toString("base64") }, zip, signer.publicKey),
    ).toBe(false);
    expect(verifyUpdate(manifest, zip, keyPair().publicKey)).toBe(false);
  });

  it("refuses a version the device would not parse", () => {
    expect(() => signUpdate(zip, "2.28", signer.privateKey)).toThrow("invalid release version");
  });

  it("refuses padded versions the device normalizes before verifying", () => {
    expect(() => signUpdate(zip, "2.28.07", signer.privateKey)).toThrow("invalid release version");
  });

  it("ships two distinct RSA-3072 public keys in the SPKI PEM form roRSA loads", () => {
    const paths = [activePublicKeyPath, activePublicKeyPath.replace("active", "backup")];
    const pems = paths.map((path) => readFileSync(join(repoRoot, path), "utf8"));

    expect(new Set(pems).size).toBe(2);
    for (const pem of pems) {
      expect(pem.startsWith("-----BEGIN PUBLIC KEY-----\n")).toBe(true);
      const key = createPublicKey(pem);
      expect(key.asymmetricKeyType).toBe("rsa");
      expect(key.asymmetricKeyDetails?.modulusLength).toBe(3072);
    }
  });
});
