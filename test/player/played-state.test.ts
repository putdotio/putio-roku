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
  missing_start_from_is_unplayed: { input: { check: "state", threshold: 90 }, expected: { kind: "unplayed" } },
  zero_is_unplayed: { input: { check: "state", startFrom: 0, threshold: 90 }, expected: { kind: "unplayed" } },
  below_one_is_unplayed: { input: { check: "state", startFrom: 0.5, threshold: 0 }, expected: { kind: "unplayed" } },
  text_start_from_is_unplayed: { input: { check: "state", startFrom: "300", threshold: 90 }, expected: { kind: "unplayed" } },
  one_is_played: { input: { check: "state", startFrom: 1, threshold: 90 }, expected: { kind: "played" } },
  position_is_started: { input: { check: "state", startFrom: 300, threshold: 90 }, expected: { kind: "started", position: 300 } },
  short_position_is_started: { input: { check: "state", startFrom: 2, threshold: 90 }, expected: { kind: "started", position: 2 } },
  fractional_position_floors: { input: { check: "state", startFrom: 600.9, threshold: 90 }, expected: { kind: "started", position: 600 } },
  any_progress_position_is_played: { input: { check: "state", startFrom: 300, threshold: 0 }, expected: { kind: "played" } },
  threshold_100_position_is_started: { input: { check: "state", startFrom: 300, threshold: 100 }, expected: { kind: "started", position: 300 } },
  missing_threshold_counts_as_90: { input: { check: "state", startFrom: 300 }, expected: { kind: "started", position: 300 } },
  negative_threshold_counts_as_90: { input: { check: "state", startFrom: 300, threshold: -1 }, expected: { kind: "started", position: 300 } },
  video_unplayed_has_no_mark: { input: { check: "rowMark", fileType: "VIDEO", threshold: 90 }, expected: "none" },
  video_started_dims_the_eye: {
    input: { check: "rowMark", fileType: "VIDEO", startFrom: 300, threshold: 90 },
    expected: { uri: "pkg:/images/icons/eye.png", opacity: 0.55, label: "Started" },
  },
  video_played_shows_the_eye: {
    input: { check: "rowMark", fileType: "VIDEO", startFrom: 1, threshold: 90 },
    expected: { uri: "pkg:/images/icons/eye.png", opacity: 1, label: "Played" },
  },
  audio_started_dims_the_headphones: {
    input: { check: "rowMark", fileType: "AUDIO", startFrom: 300, threshold: 90 },
    expected: { uri: "pkg:/images/icons/headphones.png", opacity: 0.55, label: "Started" },
  },
  audio_played_shows_the_headphones: {
    input: { check: "rowMark", fileType: "AUDIO", startFrom: 1, threshold: 90 },
    expected: { uri: "pkg:/images/icons/headphones.png", opacity: 1, label: "Played" },
  },
  any_progress_audio_position_is_played: {
    input: { check: "rowMark", fileType: "AUDIO", startFrom: 300, threshold: 0 },
    expected: { uri: "pkg:/images/icons/headphones.png", opacity: 1, label: "Played" },
  },
  account_negative_threshold_row_is_started: {
    input: { check: "accountRowMark", fileType: "VIDEO", startFrom: 300, settings: { played_threshold_percent: -1 } },
    expected: { uri: "pkg:/images/icons/eye.png", opacity: 0.55, label: "Started" },
  },
  account_fractional_threshold_row_is_started: {
    input: { check: "accountRowMark", fileType: "AUDIO", startFrom: 300, settings: { played_threshold_percent: 0.5 } },
    expected: { uri: "pkg:/images/icons/headphones.png", opacity: 0.55, label: "Started" },
  },
  account_any_progress_row_is_played: {
    input: { check: "accountRowMark", fileType: "VIDEO", startFrom: 300, settings: { played_threshold_percent: 0 } },
    expected: { uri: "pkg:/images/icons/eye.png", opacity: 1, label: "Played" },
  },
  account_missing_threshold_row_is_started: {
    input: { check: "accountRowMark", fileType: "VIDEO", startFrom: 300, settings: {} },
    expected: { uri: "pkg:/images/icons/eye.png", opacity: 0.55, label: "Started" },
  },
  missing_file_type_has_no_mark: { input: { check: "rowMark", startFrom: 1, threshold: 90 }, expected: "none" },
  folder_has_no_mark: { input: { check: "rowMark", fileType: "FOLDER", startFrom: 1, threshold: 90 }, expected: "none" },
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
