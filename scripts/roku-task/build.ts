import { copyFileSync, existsSync, readdirSync, rmSync } from "node:fs";
import { join } from "node:path";
import process from "node:process";
import { generateRokuAssets } from "../generate-roku-assets.ts";
import { generateRokuDesign } from "../generate-roku-design.ts";
import { generateRokuIcons } from "../generate-roku-icons.ts";
import { packageRokuApp } from "../package-roku.ts";
import { checkBrandFonts, syncBrandFonts } from "../sync-brand-fonts.ts";
import { readCachedToken } from "../token-cache.ts";
import {
  appZipFile,
  artifactName,
  assertFile,
  repoRoot,
  run,
  runCapture,
  runPnpm,
  selectedVariantConfig,
  tmpDir,
  withEnv,
  zipDir,
  type VariantConfig,
} from "./runtime.ts";

function readHarnessToken(): string | undefined {
  const path = process.env.PUTIO_ROKU_HARNESS_TOKEN_FILE?.trim();
  if (!path) {
    return undefined;
  }
  const token = readCachedToken(path);
  if (token === undefined) {
    throw new Error(`no cached token at ${path}; run pnpm roku harness-install`);
  }
  return token;
}

export async function packageRoku(config: VariantConfig): Promise<void> {
  const outFile = appZipFile(config);
  const result = await packageRokuApp({
    appTitle: process.env.ROKU_APP_TITLE ?? config.title,
    harnessToken: readHarnessToken(),
    outFile,
    putioAppId: process.env.PUTIO_ROKU_APP_ID,
    releaseVersion: process.env.PUTIO_ROKU_RELEASE_VERSION,
    repoRoot,
    sentryDsn: process.env.PUTIO_ROKU_SENTRY_DSN,
    variant: config.variant,
  });
  assertFile(outFile);
  console.log(
    `Packaged ${result.title} (${result.variant}) with ${result.fileCount} source files: ${result.outFile}`,
  );
  if (!result.sentryEnabled) {
    console.log("Packaged without a Sentry DSN; runtime error reporting is disabled.");
  }
  if (!result.brandFontsBundled) {
    console.log(
      "Packaged without licensed brand fonts; labels render in the Roku system font. Run pnpm roku fonts-setup to bundle GT America.",
    );
  }
}

export async function fontsSetup(): Promise<void> {
  await syncBrandFonts(repoRoot);
}

export async function fontsCheck(): Promise<void> {
  await checkBrandFonts(repoRoot);
}

export function checkRokuFontBinaries(): void {
  // :(icase) matters: git pathspecs are case-sensitive, so a tracked GT-America.OTF would
  // slip past a lowercase-only glob and land in this public repo.
  const tracked = runCapture("git", [
    "ls-files",
    "--",
    ":(icase)*.otf",
    ":(icase)*.ttf",
    ":(icase)*.ttc",
  ]).trim();
  if (tracked !== "") {
    throw new Error(
      `Licensed font binaries must never be committed to this public repo:\n${tracked}`,
    );
  }
}

export function clean(): void {
  rmSync("build", { force: true, recursive: true });
  rmSync(tmpDir, { force: true, recursive: true });
  if (existsSync(zipDir)) {
    for (const entry of readdirSync(zipDir)) {
      if (entry.endsWith(".zip")) {
        rmSync(join(zipDir, entry), { force: true });
      }
    }
  }
}

export function checkRokuStatic(): void {
  console.log("*** Running Roku static checks ***");
  runPnpm(["exec", "bslint", "--project", "bsconfig.json"]);
}

export function checkRokuFormat(): void {
  runPnpm(["exec", "bsfmt", "source/**/*.{brs,bs}", "components/**/*.{brs,bs}", "--check"]);
}

export function checkMarkdownFormat(): void {
  runPnpm(["exec", "oxfmt", "--check", "**/*.md"]);
}

export function checkScriptsFormat(): void {
  runPnpm(["exec", "oxfmt", "--check", "scripts/**/*.ts"]);
}

export function checkRokuLive(): void {
  runPnpm(["exec", "tsc", "-p", "tsconfig.live.json"]);
}

export function testLive(): void {
  runPnpm(["exec", "vitest", "run"]);
}

export async function checkRokuDesign(): Promise<void> {
  const outputPath = "source/DesignTokens.brs";
  await generateRokuDesign(repoRoot);
  assertFile(outputPath);
  run("git", ["diff", "--exit-code", "--", outputPath]);
}

export async function checkRokuAssets(): Promise<void> {
  await generateRokuAssets(repoRoot);
  assertFile("images/generated/overhangLogo.png");
  assertFile("images/generated/switch-off.png");
  assertFile("images/generated/switch-on.png");
  for (const variant of ["production", "development", "lab"]) {
    for (const fileName of [
      "channel-poster_fhd.png",
      "channel-poster_hd.png",
      "channel-poster_sd.png",
      "Splash-FHD.png",
      "Splash-HD.png",
      "Splash-SD.png",
    ]) {
      assertFile(`images/generated/${variant}/${fileName}`);
    }
  }
  run("git", ["diff", "--exit-code", "--", "images/generated"]);
}

export async function icons(): Promise<void> {
  const outputs = await generateRokuIcons(repoRoot);
  console.log(`Generated ${outputs.length} Roku icon assets from config/phosphor-icons.json`);
}

export async function checkRokuIcons(): Promise<void> {
  const outputs = await generateRokuIcons(repoRoot);
  for (const outputPath of outputs) {
    assertFile(outputPath);
  }
  assertFile("third-party/phosphor-icons/LICENSE");
  run("git", ["diff", "--exit-code", "--", "images/icons", "third-party/phosphor-icons"]);
}

export async function verify(): Promise<void> {
  clean();
  checkRokuFontBinaries();
  checkRokuLive();
  await checkRokuDesign();
  await checkRokuAssets();
  await checkRokuIcons();
  testLive();
  checkRokuFormat();
  checkMarkdownFormat();
  checkScriptsFormat();
  checkRokuStatic();
  await packageRoku(selectedVariantConfig());
}

export async function artifact(): Promise<void> {
  await withEnv(
    {
      PUTIO_ROKU_APP_ID: "3776",
      ROKU_APP_TITLE: "put.io",
      ROKU_VARIANT: "production",
    },
    verify,
  );
  const sourceZip = join(zipDir, "put.io.zip");
  const artifactZip = join(zipDir, artifactName);
  assertFile(sourceZip);
  rmSync(artifactZip, { force: true });
  copyFileSync(sourceZip, artifactZip);
  rmSync(sourceZip, { force: true });
  assertFile(artifactZip);
}
