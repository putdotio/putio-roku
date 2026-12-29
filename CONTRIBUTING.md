# Contributing

## Setup

Prerequisites: Node.js from `.node-version`, `pnpm`, and (for live harness tasks) the `putio` CLI on `PATH`.

```bash
pnpm install --frozen-lockfile
```

Run the same install in each worktree. `pnpm verify` needs no env file or device.
For device work, supply `ROKU_DEV_TARGET` and `ROKU_DEV_PASSWORD` to the command.
For live tests, also supply the account and fixture variables from
[`.env.example`](./.env.example). Local `.env` and `.env.local` files are optional.

### Enable Developer Mode

On the Roku remote, press `HOME` three times, then `UP`, `UP`, `RIGHT`, `LEFT`,
`RIGHT`, `LEFT`, `RIGHT`. Enable Developer Mode, set the web installer
password, and note the IP address; the Roku reboots. To install a ZIP by hand,
open that IP in a browser, sign in as `rokudev`, and upload the ZIP unextracted.

## Run Locally

Run `pnpm roku fonts-setup` in each checkout that needs GT America.
Without the fonts, local builds use the Roku system font.

Check that the Roku developer endpoint is reachable:

```bash
pnpm roku check-roku-dev-target
```

Build and reinstall the app on the configured Roku:

```bash
pnpm sideload
```

Use a dedicated test profile or supply `PUTIO_CLI_TOKEN` to the process.
Check access with `node scripts/putio-auth-harness.ts auth-prepare`.
It validates the token without changing the device or saving credentials.
If it fails, replace the token at its source before installing.

Install this checkout as put.io Dev, already signed in to the test account:

```bash
pnpm roku harness-install
```

This needs `age` and the identity that unlocks fnox (`~/.config/fnox/age.txt`).
The first run on a host spends one device code and caches the app token,
encrypted, in `~/.cache/putio-roku`; later installs and `pnpm roku live-test-flow-smoke` or
`pnpm roku live-test-flow-full` reuse it. put.io limits device codes per IP. Signing out
in the app keeps the cached token valid.

`pnpm roku help --all` lists every task.

## Checks

Run before opening or updating a pull request:

```bash
pnpm verify
```

For docs or copy-only changes, `pnpm verify` is enough. Check the edited
strings and placeholders. No device, screenshot or sideload is needed for
wording alone. For behavior changes, exercise the affected path on Roku,
including seek and resume when playback changes. Check the
[sideload precautions](./AGENTS.md#ways-to-hurt-yourself) first.

- Modal or component UI: an isolated Lab story whenever it can show the change. `STORY=<story-id> pnpm roku lab-screenshot` installs the story and captures it; `STORY=<story-id> pnpm roku lab-install` installs it without taking a screenshot
- Auth, files, history, dialogs, settings or get-new-code: `pnpm roku live-test-flow-smoke`; broad routing, player or image refactors: `pnpm roku live-test-flow-full`
- Fast unit and contract suite (BrightScript playback/account/Sentry/update logic, Alchemy headers/state, live-test helpers): `pnpm roku test-live` (`vitest run`); for TypeScript-only tooling edits, iterate with `pnpm exec vitest run --since-last-run` (`.brs` changes are read via `fs` and require a full `vitest run`)

Fix formatting failures with `pnpm exec oxfmt "**/*.md" "scripts/**/*.ts"` (Markdown and scripts) or `pnpm exec bsfmt "source/**/*.{brs,bs}" "components/**/*.{brs,bs}"` (BrightScript).

Build the production release ZIP at `dist/apps/putio-roku-v2.zip`:

```bash
pnpm artifact
```

Source conventions and hazards: [AGENTS.md](./AGENTS.md).

## Pull Requests

Upload proof screenshots or recordings with `gh pr create --attach ./file.png` or `gh pr comment <n> --attach ./file.mp4`; never commit them.
