import { existsSync, readFileSync, rmSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { parseBrandFontManifest } from "../../scripts/sync-brand-fonts.ts";
import {
  defaultTitleForVariant,
  packageRokuApp,
  parseVariant,
  renderBuildConfig,
  renderVariantManifest,
  validatedSentryDsn,
} from "../../scripts/package-roku.ts";

const repoRoot = process.cwd();
const packageTestDir = "dist/tmp/package-tests";

describe("Roku package variants", () => {
  it("keeps Lab files out of production and development packages", { timeout: 30_000 }, async () => {
    rmSync(join(repoRoot, packageTestDir), { recursive: true, force: true });

    const production = await packageRokuApp({
      outFile: `${packageTestDir}/put.io-test.zip`,
      repoRoot,
      variant: "production",
    });
    const development = await packageRokuApp({
      outFile: `${packageTestDir}/put.io-dev-test.zip`,
      repoRoot,
      variant: "development",
    });
    const lab = await packageRokuApp({
      outFile: `${packageTestDir}/put.io-lab-test.zip`,
      repoRoot,
      variant: "lab",
    });

    expect(production.files.some((file) => file.startsWith("components/lab/"))).toBe(false);
    expect(development.files.some((file) => file.startsWith("components/lab/"))).toBe(false);
    expect(lab.files.some((file) => file.startsWith("components/lab/"))).toBe(true);
  });

  it("maps variant aliases and default launcher titles", () => {
    expect(parseVariant(undefined)).toBe("production");
    expect(parseVariant("dev")).toBe("development");
    expect(parseVariant("lab")).toBe("lab");
    expect(() => parseVariant("qa")).toThrow("Unsupported ROKU_VARIANT");

    expect(defaultTitleForVariant("production")).toBe("put.io");
    expect(defaultTitleForVariant("development")).toBe("put.io Dev");
    expect(defaultTitleForVariant("lab")).toBe("put.io Lab");
  });

  it("stamps only the production ZIP and preserves the source manifest", async () => {
    const source = readFileSync(join(repoRoot, "manifest"), "utf8");
    const result = await renderVariantManifest(repoRoot, "production", "put.io", "3.10.8");
    expect(result).toMatch(/^major_version=3$/m);
    expect(result).toMatch(/^minor_version=10$/m);
    expect(result).toMatch(/^build_version=00008$/m);
    expect(readFileSync(join(repoRoot, "manifest"), "utf8")).toBe(source);
    await expect(
      renderVariantManifest(repoRoot, "production", "put.io", "3.10.08"),
    ).rejects.toThrow();
    await expect(renderVariantManifest(repoRoot, "lab", "Lab", "3.10.8")).rejects.toThrow();
  });

  it("renders variant manifest and build config overrides", async () => {
    const manifest = await renderVariantManifest(repoRoot, "lab", "put.io Lab");
    const buildConfig = renderBuildConfig("lab", "9999", true);

    expect(manifest).toContain("title=put.io Lab");
    expect(buildConfig).toContain('return "lab"');
    expect(buildConfig).toContain("return true");
    expect(buildConfig).toContain('return "9999"');
  });

  it("compiles brand font availability into the build config", () => {
    expect(renderBuildConfig("production", "3776", true)).toContain(
      "function buildConfigBrandFontsAvailable() as boolean\n    return true",
    );
    expect(renderBuildConfig("production", "3776", false)).toContain(
      "function buildConfigBrandFontsAvailable() as boolean\n    return false",
    );
  });

  it("compiles the Sentry DSN into the build config and rejects malformed values", () => {
    expect(renderBuildConfig("production", "3776", false)).toContain(
      'function buildConfigSentryDsn() as string\n    return ""',
    );
    expect(
      renderBuildConfig("production", "3776", false, "https://abc123@o804.ingest.us.sentry.io/4509999"),
    ).toContain('return "https://abc123@o804.ingest.us.sentry.io/4509999"');
    expect(validatedSentryDsn("  ")).toBe("");
    expect(() => validatedSentryDsn("https://abc123@o804.ingest.us.sentry.io/")).toThrow("PUTIO_ROKU_SENTRY_DSN");
    expect(() => validatedSentryDsn("abc123@o804.ingest.us.sentry.io/1")).toThrow("PUTIO_ROKU_SENTRY_DSN");
    expect(() => validatedSentryDsn('https://a"b@host/1')).toThrow("PUTIO_ROKU_SENTRY_DSN");
  });

  it("compiles a harness token only into non-production builds", () => {
    expect(renderBuildConfig("development", "3776", false, "", "abc.DEF-123_x\n")).toContain(
      'function buildConfigHarnessToken() as string\n    return "abc.DEF-123_x"',
    );
    expect(renderBuildConfig("production", "3776", false)).toContain(
      'function buildConfigHarnessToken() as string\n    return ""',
    );
    expect(() => renderBuildConfig("production", "3776", false, "", "abc")).toThrow(
      "Production builds must not carry a harness token",
    );
    expect(() => renderBuildConfig("development", "3776", false, "", 'a"b')).toThrow("Harness token");
  });

  it("writes a variant package ZIP", async () => {
    rmSync(join(repoRoot, packageTestDir), { recursive: true, force: true });

    const outFile = `${packageTestDir}/put.io-lab-test.zip`;
    const result = await packageRokuApp({
      outFile,
      putioAppId: "9999",
      repoRoot,
      variant: "lab",
    });

    expect(result.outFile).toBe(join(repoRoot, outFile));
    expect(result.files).toContain("source/BuildConfig.brs");
    expect(existsSync(join(repoRoot, outFile))).toBe(true);

    // The compiled availability flag and the payload must agree: a build advertising the
    // brand face without bundling it leaves every migrated label resolving a missing
    // pkg:/fonts URI. Holds in both states, so it is meaningful on a fonts-less CI checkout
    // and on a maintainer machine with the faces synced.
    const bundledFaces = result.files.filter((file) => file.startsWith("fonts/"));
    expect(result.brandFontsBundled).toBe(bundledFaces.length > 0);
    if (result.brandFontsBundled) {
      const manifest = parseBrandFontManifest(JSON.parse(readFileSync(join(repoRoot, "config/brand-fonts.json"), "utf8")));
      expect(bundledFaces.slice().sort()).toEqual(manifest.files.map((name) => `fonts/${name}`).sort());
    }
  });

  it("defaults lab-enabled builds to Lab on normal app launch", () => {
    const main = readFileSync(join(repoRoot, "source/Main.brs"), "utf8");
    const shouldLaunchLab = main.match(/function shouldLaunchLab\(args as object\) as boolean([\s\S]*?)end function/);

    expect(shouldLaunchLab?.[1]).toContain("if args = invalid\n        return true");
    expect(shouldLaunchLab?.[1]).toContain("if lab <> invalid");
    expect(shouldLaunchLab?.[1]).toContain("return isTruthyLaunchArg(lab) or story <> invalid");
  });
});
