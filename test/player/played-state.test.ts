import { beforeAll, describe, expect, it } from "vitest";
import { runBrsCases } from "./brs-cases.ts";

const session = (position: number | null, extra: Record<string, unknown> = {}) => ({
  check: "sessionEnd",
  position,
  duration: 600,
  threshold: 90,
  ...extra,
});

const cases: Record<string, { input: Record<string, unknown>; expected: unknown }> = {
  stop_at_3s_saves_nothing: { input: session(3), expected: "none" },
  stop_at_300s_saves_the_position: { input: session(300), expected: 300 },
  stop_at_560s_writes_played: { input: session(560), expected: 1 },
  stop_at_threshold_writes_played: { input: session(540), expected: 1 },
  seek_back_below_threshold_saves_the_position: { input: session(250), expected: 250 },
  unknown_duration_ended_writes_played: { input: session(null, { duration: 0, ended: true }), expected: 1 },
  unknown_duration_stop_saves_the_position: { input: session(300, { duration: 0 }), expected: 300 },
  threshold_100_stop_saves_the_position: { input: session(599, { threshold: 100 }), expected: 599 },
  threshold_100_ended_writes_played: { input: session(600, { threshold: 100, ended: true }), expected: 1 },
  any_progress_stop_keeps_resume: { input: session(300, { threshold: 0 }), expected: 300 },
  rewatch_stop_at_40s_stays_played: { input: session(40, { rewatching: true }), expected: "none" },
  rewatch_stop_at_90s_is_in_progress: { input: session(90, { rewatching: true }), expected: 90 },
  rewatch_past_threshold_writes_played: { input: session(560, { rewatching: true }), expected: 1 },
  eye_on_played: { input: { check: "eye", startFrom: 1, threshold: 90 }, expected: true },
  no_eye_on_position: { input: { check: "eye", startFrom: 300, threshold: 90 }, expected: false },
  no_eye_on_legacy_short_position: { input: { check: "eye", startFrom: 3, threshold: 90 }, expected: false },
  no_eye_without_start_from: { input: { check: "eye", threshold: 90 }, expected: false },
  any_progress_eye_on_position: { input: { check: "eye", startFrom: 300, threshold: 0 }, expected: true },
  any_progress_no_eye_on_short_position: { input: { check: "eye", startFrom: 3, threshold: 0 }, expected: false },
  played_resumes_at_0: { input: { check: "resume", startFrom: 1 }, expected: 0 },
  short_position_resumes_at_0: { input: { check: "resume", startFrom: 4 }, expected: 0 },
  position_resumes_in_place: { input: { check: "resume", startFrom: 300 }, expected: 300 },
  legacy_position_past_threshold_heals: {
    input: { check: "heal", startFrom: 580, duration: 600, threshold: 90 },
    expected: true,
  },
  position_below_threshold_does_not_heal: {
    input: { check: "heal", startFrom: 300, duration: 600, threshold: 90 },
    expected: false,
  },
  threshold_defaults_to_90: { input: { check: "threshold", settings: {} }, expected: 90 },
  threshold_reads_the_account: { input: { check: "threshold", settings: { played_threshold_percent: 85 } }, expected: 85 },
};

describe("played state", () => {
  let results: Record<string, unknown>;

  beforeAll(async () => {
    results = await runBrsCases(
      ["components/shared/PlayedState.brs"],
      "test/player/played-state.brs",
      Object.fromEntries(Object.entries(cases).map(([name, { input }]) => [name, input])),
    );
  });

  it.each(Object.entries(cases))("%s", (name, { expected }) => {
    expect(results[name]).toEqual(expected);
  });
});
