#!/usr/bin/env node
import { createHash, createPrivateKey, createPublicKey, sign, verify } from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";

export const activePublicKeyPath = "components/shared/UpdateCheck/update-signing-active.pem";

export type UpdateManifest = {
  version: string;
  sha256: string;
  signature: string;
};

export function buildSignedMessage(version: string, sha256: string): string {
  return `putio-roku-update-v1\n${version}\n${sha256}\n`;
}

export function signUpdate(zip: Buffer, version: string, privateKeyPem: string): UpdateManifest {
  if (!/^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$/.test(version)) {
    throw new Error(`invalid release version: ${version}`);
  }

  const sha256 = createHash("sha256").update(zip).digest("hex");
  const message = Buffer.from(buildSignedMessage(version, sha256));
  const signature = sign("sha256", message, createPrivateKey(privateKeyPem)).toString("base64");
  return { version, sha256, signature };
}

export function verifyUpdate(manifest: UpdateManifest, zip: Buffer, publicKeyPem: string): boolean {
  if (createHash("sha256").update(zip).digest("hex") !== manifest.sha256) {
    return false;
  }

  const message = Buffer.from(buildSignedMessage(manifest.version, manifest.sha256));
  return verify(
    "sha256",
    message,
    createPublicKey(publicKeyPem),
    Buffer.from(manifest.signature, "base64"),
  );
}

function main(): void {
  const [zipPath, version, outPath] = process.argv.slice(2);
  const privateKeyPem = process.env.PUTIO_ROKU_UPDATE_SIGNING_KEY;

  if (!zipPath || !version || !outPath) {
    throw new Error("usage: scripts/sign-update.ts <zip> <version> <version.json>");
  }
  if (!privateKeyPem) {
    throw new Error("PUTIO_ROKU_UPDATE_SIGNING_KEY is not set");
  }

  const zip = readFileSync(zipPath);
  const manifest = signUpdate(zip, version, privateKeyPem);
  if (!verifyUpdate(manifest, zip, readFileSync(activePublicKeyPath, "utf8"))) {
    throw new Error(`signature does not verify with ${activePublicKeyPath}`);
  }

  writeFileSync(outPath, `${JSON.stringify(manifest)}\n`);
  console.log(`Signed ${zipPath} as ${version} (sha256 ${manifest.sha256})`);
}

if (import.meta.main) {
  main();
}
