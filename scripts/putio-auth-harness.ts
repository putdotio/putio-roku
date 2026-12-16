#!/usr/bin/env node
import { chmod, mkdir, readFile, rm, writeFile } from "node:fs/promises";
import { homedir } from "node:os";
import { dirname, isAbsolute, join } from "node:path";
import process from "node:process";
import { promisify } from "node:util";
import { execFile as execFileCallback } from "node:child_process";

const execFile = promisify(execFileCallback);

const defaultProfile = "default";
const defaultApiBaseUrl = "https://api.put.io";

type AuthStatus = {
  authenticated: boolean;
  source: string | null;
  apiBaseUrl: string;
  configPath: string;
  profile?: string;
};

type PutioDescribe = {
  auth?: {
    profileEnv?: string;
  };
  commands?: ReadonlyArray<{
    command: string;
    input?: {
      flags?: ReadonlyArray<{
        name: string;
      }>;
    };
  }>;
};

type PutioConfig = {
  api_base_url: string;
  auth_token?: string;
  default_profile?: string;
  profiles?: Record<
    string,
    {
      api_base_url: string;
      auth_token: string;
    }
  >;
};

type ValidateTokenResponse = {
  result?: boolean;
  token_scope?: "default" | "two_factor" | string | null;
  user_id?: number;
};

function usage(): never {
  console.error(`usage:
  node scripts/putio-auth-harness.ts auth-status [profile]
  node scripts/putio-auth-harness.ts auth-prepare [profile]
  node scripts/putio-auth-harness.ts auth-approve-device <device-code> [profile]
  node scripts/putio-auth-harness.ts app-token [profile]
  node scripts/putio-auth-harness.ts files-fixture [profile]

environment:
  PUTIO_CLI_PROFILE="<profile-name>"
  PUTIO_CLI_CONFIG_PATH=".putio-cli/<profile-name>.json"
  PUTIO_CLI_TOKEN="<provisioned test token, overrides the profile>"
  PUTIO_ROKU_APP_ID="<roku-oauth-app-id>"
  PUTIO_ROKU_TOKEN_CACHE="<directory>"`);
  process.exit(1);
}

function profileFromArg(rawProfile?: string): string {
  return rawProfile?.trim() || process.env.PUTIO_CLI_PROFILE?.trim() || defaultProfile;
}

function apiBaseUrl(): string {
  return process.env.PUTIO_CLI_API_BASE_URL?.trim() || defaultApiBaseUrl;
}

function configPathForProfile(profile: string): string {
  const rawPath = process.env.PUTIO_CLI_CONFIG_PATH?.trim();

  if (rawPath) {
    return isAbsolute(rawPath) ? rawPath : join(process.cwd(), rawPath);
  }

  return join(process.cwd(), ".putio-cli", `${profile}.json`);
}

function commandEnv(profile: string): NodeJS.ProcessEnv {
  return {
    ...process.env,
    PUTIO_CLI_PROFILE: profile,
    PUTIO_CLI_CONFIG_PATH: configPathForProfile(profile),
  };
}

async function runJson(
  command: string,
  args: ReadonlyArray<string>,
  profile: string,
): Promise<unknown> {
  const { stdout } = await execFile(command, args, {
    env: commandEnv(profile),
    maxBuffer: 1024 * 1024,
  });

  return parseJsonText(stdout, `${command} ${args.join(" ")}`);
}

function parseJsonText(text: string, context: string): unknown {
  try {
    const value: unknown = JSON.parse(text);
    return value;
  } catch (error) {
    const message = error instanceof Error ? error.message : "unknown JSON parse error";
    throw new Error(`Could not parse JSON from ${context}: ${message}`);
  }
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}

function expectRecord(value: unknown, context: string): Record<string, unknown> {
  if (!isRecord(value)) {
    throw new Error(`Expected ${context} to be an object`);
  }

  return value;
}

function optionalString(record: Record<string, unknown>, key: string): string | undefined {
  const value = record[key];
  return typeof value === "string" ? value : undefined;
}

function optionalBoolean(record: Record<string, unknown>, key: string): boolean | undefined {
  const value = record[key];
  return typeof value === "boolean" ? value : undefined;
}

function optionalNullableString(
  record: Record<string, unknown>,
  key: string,
): string | null | undefined {
  const value = record[key];
  if (value === null) {
    return null;
  }

  return typeof value === "string" ? value : undefined;
}

function requiredString(record: Record<string, unknown>, key: string, context: string): string {
  const value = optionalString(record, key);
  if (value === undefined) {
    throw new Error(`Expected ${context}.${key} to be a string`);
  }

  return value;
}

function parsePutioDescribe(value: unknown): PutioDescribe {
  const record = expectRecord(value, "putio describe response");
  const authValue = record.auth;
  const auth = isRecord(authValue)
    ? { profileEnv: optionalString(authValue, "profileEnv") }
    : undefined;
  const commandsValue = record.commands;
  const commands = Array.isArray(commandsValue)
    ? commandsValue.flatMap((commandValue) => {
        if (!isRecord(commandValue)) {
          return [];
        }

        const command = optionalString(commandValue, "command");
        if (command === undefined) {
          return [];
        }

        const inputValue = commandValue.input;
        const flagsValue = isRecord(inputValue) ? inputValue.flags : undefined;
        const flags = Array.isArray(flagsValue)
          ? flagsValue.flatMap((flagValue) => {
              if (!isRecord(flagValue)) {
                return [];
              }

              const name = optionalString(flagValue, "name");
              return name === undefined ? [] : [{ name }];
            })
          : undefined;

        return [
          {
            command,
            input: flags === undefined ? undefined : { flags },
          },
        ];
      })
    : undefined;

  return { auth, commands };
}

function parseAuthStatus(value: unknown): AuthStatus {
  const record = expectRecord(value, "putio auth status response");
  const source = optionalNullableString(record, "source");

  return {
    authenticated: optionalBoolean(record, "authenticated") ?? false,
    source: source === undefined ? null : source,
    apiBaseUrl: requiredString(record, "apiBaseUrl", "auth status"),
    configPath: requiredString(record, "configPath", "auth status"),
    profile: optionalString(record, "profile"),
  };
}

function parseValidateTokenResponse(value: unknown): ValidateTokenResponse {
  const record = isRecord(value) ? value : {};
  return {
    result: optionalBoolean(record, "result"),
    token_scope: optionalNullableString(record, "token_scope"),
    user_id: typeof record.user_id === "number" ? record.user_id : undefined,
  };
}

function parsePutioConfig(value: unknown): PutioConfig {
  const record = expectRecord(value, "put.io CLI config");
  const rawProfiles = record.profiles;
  const profiles: Record<string, { api_base_url: string; auth_token: string }> = {};

  if (isRecord(rawProfiles)) {
    for (const [profile, rawProfile] of Object.entries(rawProfiles)) {
      if (!isRecord(rawProfile)) {
        continue;
      }

      const authToken = optionalString(rawProfile, "auth_token");
      if (authToken === undefined) {
        continue;
      }

      profiles[profile] = {
        api_base_url: optionalString(rawProfile, "api_base_url") ?? apiBaseUrl(),
        auth_token: authToken,
      };
    }
  }

  return {
    api_base_url: optionalString(record, "api_base_url") ?? apiBaseUrl(),
    auth_token: optionalString(record, "auth_token"),
    default_profile: optionalString(record, "default_profile"),
    profiles: Object.keys(profiles).length === 0 ? undefined : profiles,
  };
}

function parseMessageResponse(value: unknown): { error_message?: string; message?: string } {
  const record = isRecord(value) ? value : {};
  return {
    error_message: optionalString(record, "error_message"),
    message: optionalString(record, "message"),
  };
}

function hasProfileSupport(describe: PutioDescribe): boolean {
  if (describe.auth?.profileEnv) {
    return true;
  }

  return (
    describe.commands?.some(
      (command) =>
        command.command === "auth status" &&
        command.input?.flags?.some((flag) => flag.name === "profile"),
    ) ?? false
  );
}

async function describePutio(profile: string): Promise<PutioDescribe> {
  return parsePutioDescribe(await runJson("putio", ["describe"], profile));
}

async function readAuthStatus(profile: string): Promise<AuthStatus> {
  const describe = await describePutio(profile);
  const args = hasProfileSupport(describe)
    ? ["auth", "status", "--profile", profile, "--output", "json"]
    : ["auth", "status", "--output", "json"];

  return parseAuthStatus(await runJson("putio", args, profile));
}

async function readPreparedToken(profile: string): Promise<string> {
  const envToken = process.env.PUTIO_CLI_TOKEN?.trim();

  if (envToken) {
    return envToken;
  }

  const path = configPathForProfile(profile);
  const contents = await readFile(path, "utf8").catch((error: unknown) => {
    throw new Error("Supply PUTIO_CLI_TOKEN or a configured test profile.", { cause: error });
  });
  const config = parsePutioConfig(parseJsonText(contents, path));
  const token = config.profiles ? config.profiles[profile]?.auth_token : config.auth_token;

  if (!token) {
    throw new Error(`Supply PUTIO_CLI_TOKEN or a token for the selected test profile ${profile}.`);
  }

  return token;
}

async function approveDeviceCode(profile: string, code: string): Promise<void> {
  const token = await readPreparedToken(profile);
  const body = new URLSearchParams({ code: code.trim().toUpperCase() });
  const response = await fetch(new URL("/v2/oauth2/oob/code", apiBaseUrl()), {
    body,
    headers: {
      Authorization: `token ${token}`,
      "Content-Type": "application/x-www-form-urlencoded",
    },
    method: "POST",
  });
  const data = parseMessageResponse(await response.json().catch(() => ({})));

  if (!response.ok) {
    throw new Error(
      data.error_message ??
        data.message ??
        `device-code approval failed with HTTP ${response.status}`,
    );
  }
}

const defaultRokuAppId = "3776";
const filesFixtureName = "roku-files-fixture";
const deviceTokenPollIntervalMs = 2_000;
const deviceTokenPollAttempts = 15;

function rokuAppId(): string {
  return process.env.PUTIO_ROKU_APP_ID?.trim() || defaultRokuAppId;
}

function appTokenCachePath(userId: number): string {
  const root =
    process.env.PUTIO_ROKU_TOKEN_CACHE?.trim() ||
    join(process.env.XDG_CACHE_HOME?.trim() || join(homedir(), ".cache"), "putio-roku");
  return join(root, `${userId}-${rokuAppId()}.token`);
}

// Throws on 429, 5xx or a network failure so a transient outage never discards a good token.
async function validateTokenStrict(token: string): Promise<ValidateTokenResponse> {
  const url = new URL("/v2/oauth2/validate", apiBaseUrl());
  url.searchParams.set("oauth_token", token);
  const response = await fetch(url);

  if (response.status === 400 || response.status === 401 || response.status === 403) {
    return { result: false };
  }
  if (!response.ok) {
    throw new Error(`token validation unavailable: HTTP ${response.status}`);
  }

  return parseValidateTokenResponse(await response.json());
}

async function preparedUserId(profile: string): Promise<number> {
  const validation = await validateTokenStrict(await readPreparedToken(profile));
  if (
    validation.result !== true ||
    validation.token_scope === "two_factor" ||
    validation.user_id === undefined
  ) {
    throw new Error(`Supply a fully authorized test token for ${profile}.`);
  }
  return validation.user_id;
}

async function readCachedAppToken(path: string, userId: number): Promise<string | undefined> {
  const token = await readFile(path, "utf8")
    .then((text) => text.trim())
    .catch(() => "");
  if (token === "") {
    return undefined;
  }

  const validation = await validateTokenStrict(token);
  if (
    validation.result === true &&
    validation.token_scope !== "two_factor" &&
    validation.user_id === userId
  ) {
    return token;
  }

  await rm(path, { force: true });
  return undefined;
}

async function getJson(path: string, token?: string): Promise<Record<string, unknown>> {
  const response = await fetch(new URL(path, apiBaseUrl()), {
    headers: token === undefined ? {} : { Authorization: `token ${token}` },
  });
  const data = expectRecord(await response.json().catch(() => ({})), path);
  if (!response.ok) {
    throw new Error(
      optionalString(data, "error_message") ?? `${path} failed with HTTP ${response.status}`,
    );
  }
  return data;
}

// put.io limits device codes per IP, so one approval per host feeds every later install.
async function requestAppToken(profile: string): Promise<string> {
  const codeUrl = new URL("/v2/oauth2/oob/code", apiBaseUrl());
  codeUrl.searchParams.set("app_id", rokuAppId());
  codeUrl.searchParams.set("client_name", "putio-roku harness");
  const codeData = await getJson(`${codeUrl.pathname}${codeUrl.search}`);
  const code = requiredString(codeData, "code", "device code response");

  await approveDeviceCode(profile, code);

  for (let attempt = 0; attempt < deviceTokenPollAttempts; attempt += 1) {
    const tokenData = await getJson(`/v2/oauth2/oob/code/${encodeURIComponent(code)}`);
    const token = optionalNullableString(tokenData, "oauth_token");
    if (token) {
      return token;
    }
    await new Promise((resolve) => setTimeout(resolve, deviceTokenPollIntervalMs));
  }

  throw new Error("approved device code never returned a token");
}

async function appToken(profile: string): Promise<void> {
  const userId = await preparedUserId(profile);
  const path = appTokenCachePath(userId);
  let source = "cache";

  if ((await readCachedAppToken(path, userId)) === undefined) {
    const token = await requestAppToken(profile);
    await mkdir(dirname(path), { mode: 0o700, recursive: true });
    await writeFile(path, `${token}\n`, { mode: 0o600 });
    await chmod(path, 0o600);
    source = "device-code";
  }

  console.log(JSON.stringify({ status: "ok", profile, source, tokenFile: path }, null, 2));
}

async function filesFixture(profile: string): Promise<void> {
  const token = await readPreparedToken(profile);
  const findFixture = async () => {
    const data = await getJson("/v2/files/list?parent_id=0&per_page=1000", token);
    const files = Array.isArray(data.files) ? data.files : [];
    return files.findIndex(
      (file) => isRecord(file) && file.name === filesFixtureName && file.file_type === "FOLDER",
    );
  };

  let index = await findFixture();
  if (index < 0) {
    const response = await fetch(new URL("/v2/files/create-folder", apiBaseUrl()), {
      body: new URLSearchParams({ name: filesFixtureName, parent_id: "0" }),
      headers: {
        Authorization: `token ${token}`,
        "Content-Type": "application/x-www-form-urlencoded",
      },
      method: "POST",
    });
    if (!response.ok) {
      throw new Error(`files fixture folder creation failed with HTTP ${response.status}`);
    }
    index = await findFixture();
  }

  if (index < 0) {
    throw new Error(`files fixture folder ${filesFixtureName} is missing from the root list`);
  }

  console.log(JSON.stringify({ status: "ok", name: filesFixtureName, index }, null, 2));
}

async function authStatus(profile: string): Promise<void> {
  const status = await readAuthStatus(profile);
  const token = await readPreparedToken(profile).catch(() => undefined);
  const validation = token === undefined ? { result: false } : await validateTokenStrict(token);

  console.log(
    JSON.stringify(
      {
        ...status,
        authenticated:
          status.authenticated &&
          validation.result === true &&
          validation.token_scope !== "two_factor",
        configPath: configPathForProfile(profile),
        profile,
        tokenScope: validation.token_scope ?? null,
      },
      null,
      2,
    ),
  );
}

async function authPrepare(profile: string): Promise<void> {
  await preparedUserId(profile);
  console.log(JSON.stringify({ status: "ok", authenticated: true, profile }));
}

async function main(): Promise<void> {
  const [command, ...args] = process.argv.slice(2);

  if (command === "auth-status") {
    await authStatus(profileFromArg(args[0]));
  } else if (command === "auth-prepare") {
    await authPrepare(profileFromArg(args[0]));
  } else if (command === "app-token") {
    await appToken(profileFromArg(args[0]));
  } else if (command === "files-fixture") {
    await filesFixture(profileFromArg(args[0]));
  } else if (command === "auth-approve-device") {
    const [code, rawProfile] = args;

    if (!code) {
      usage();
    }

    const profile = profileFromArg(rawProfile);
    await approveDeviceCode(profile, code);
    console.log(
      JSON.stringify(
        {
          status: "ok",
          code: code.trim().toUpperCase(),
          message: "device code approved",
          profile,
        },
        null,
        2,
      ),
    );
  } else {
    usage();
  }
}

main().catch((error: unknown) => {
  console.error(`ERROR: ${error instanceof Error ? error.message : String(error)}`);
  process.exit(1);
});
