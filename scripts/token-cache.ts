import { execFileSync } from "node:child_process";
import { existsSync, mkdirSync, renameSync, writeFileSync } from "node:fs";
import { homedir } from "node:os";
import { dirname, join } from "node:path";
import process from "node:process";

function ageIdentity(): string {
  const configHome = process.env.XDG_CONFIG_HOME?.trim() || join(homedir(), ".config");
  return process.env.FNOX_AGE_KEY_FILE?.trim() || join(configHome, "fnox", "age.txt");
}

function age(args: ReadonlyArray<string>, input?: string): Buffer {
  return execFileSync("age", args, { input, stdio: ["pipe", "pipe", "pipe"] });
}

export function assertTokenCacheReady(): void {
  try {
    age(["--version"]);
  } catch (cause) {
    throw new Error("age is not on PATH; install it (https://github.com/FiloSottile/age)", {
      cause,
    });
  }
  const identity = ageIdentity();
  try {
    age(["-e", "-i", identity], "");
  } catch (cause) {
    throw new Error(
      `no usable age identity at ${identity}; restore the one that unlocks fnox, or create it with age-keygen -o ${identity}`,
      { cause },
    );
  }
}

export function readCachedToken(path: string): string | undefined {
  if (!existsSync(path)) {
    return undefined;
  }
  const identity = ageIdentity();
  try {
    return age(["-d", "-i", identity, path]).toString("utf8").trim() || undefined;
  } catch (cause) {
    throw new Error(
      `could not decrypt ${path} with ${identity}; use the identity that wrote it, or delete the file to approve a new code`,
      { cause },
    );
  }
}

export function writeCachedToken(path: string, token: string): void {
  const sealed = age(["-e", "-i", ageIdentity()], token);
  const pending = `${path}.${process.pid}.tmp`;
  mkdirSync(dirname(path), { mode: 0o700, recursive: true });
  writeFileSync(pending, sealed, { mode: 0o600 });
  renameSync(pending, path);
}
