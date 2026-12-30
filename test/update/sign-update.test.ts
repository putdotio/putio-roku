import { createPublicKey, generateKeyPairSync } from "node:crypto";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { repoRoot } from "../live-test/repo-files.ts";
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
