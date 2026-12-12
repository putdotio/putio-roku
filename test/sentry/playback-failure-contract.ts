const NONE = "none";
const UNKNOWN = "unknown";

const number = /^[0-9]+$/;
const resolution = /^[0-9]+x[0-9]+$/;
const mediaInfoValue = /^[a-z0-9_]+(?:[ -][a-z0-9_]+)*$/;

type Rule = (value: string) => boolean;

const oneOf =
  (...values: string[]): Rule =>
  (value) =>
    values.includes(value);

const mediaFact =
  (shape: RegExp): Rule =>
  (value) =>
    value === NONE || value === UNKNOWN || shape.test(value);

const httpStatus: Rule = (value) => number.test(value) && Number(value) >= 100 && Number(value) <= 599;

export const playbackFailureRules: Record<string, Rule> = {
  telemetry_event: oneOf("playback_failure"),
  schema_version: oneOf("2"),
  platform: oneOf("roku"),
  player: oneOf("roku"),
  playback_outcome: oneOf("failed", "rescued"),
  playback_terminal: oneOf("true", "false"),
  playback_started: oneOf("true", "false"),
  failure_mode: oneOf(
    "source_gone",
    "entitlement",
    "throttled",
    "server_transient",
    "network",
    "load",
    "decode",
    "unsupported_source",
    "drm",
    UNKNOWN,
    NONE,
  ),
  streaming_method: oneOf("hls", "file", UNKNOWN),
  source_kind: oneOf("hls", "converted", "original", UNKNOWN),
  device_check: oneOf("pass", "fail", "skipped", UNKNOWN),
  rescue_reason: oneOf(
    "audio_unsupported",
    "container_unsupported",
    "conversion_failed",
    "decoder_error",
    "not_ready",
    "playback_issue",
    "video_unsupported",
    NONE,
  ),
  rescue_to: oneOf("converted", "hls", NONE),
  engine_error_domain: (value) => /^[a-z]+$/.test(value),
  engine_error_category: oneOf(NONE),
  engine_error_code: (value) => value === NONE || /^-[0-9]+$/.test(value),
  source_request_status: (value) => value === NONE || value === UNKNOWN || httpStatus(value),
  file_id: (value) => value === UNKNOWN || number.test(value),
  container_family: oneOf("matroska", "mp4", "avi", "mpeg-ts", "webm", "ogg", "other", UNKNOWN),
  video_codec: mediaFact(mediaInfoValue),
  video_profile: mediaFact(mediaInfoValue),
  video_level: mediaFact(number),
  video_bit_depth: mediaFact(number),
  video_resolution: mediaFact(resolution),
  video_hdr: oneOf("true", "false", UNKNOWN, NONE),
  audio_codec: mediaFact(mediaInfoValue),
  audio_channels: mediaFact(number),
};

const noneOnARescue = ["engine_error_category", "engine_error_code", "source_request_status"];

const videoFacts = ["video_codec", "video_profile", "video_level", "video_bit_depth", "video_resolution", "video_hdr"];
const audioFacts = ["audio_codec", "audio_channels"];

export type MediaInfoFixture = "missing" | "no_streams" | "audio_only" | "video_only" | "full";

export function playbackFailureViolations(tags: Record<string, string>, mediaInfo: MediaInfoFixture): string[] {
  const rules = Object.keys(playbackFailureRules);
  const missing = rules.filter((tag) => !(tag in tags)).map((tag) => `${tag} is missing`);
  const outside = Object.entries(tags)
    .filter(([tag, value]) => playbackFailureRules[tag]?.(value) !== true)
    .map(([tag, value]) => `${tag}=${value}`);
  const statusOnFailure =
    tags.playback_outcome === "failed" && tags.source_request_status === NONE
      ? ["source_request_status=none with playback_outcome failed"]
      : [];
  return [...missing, ...outside, ...statusOnFailure, ...rescueViolations(tags), ...mediaFactViolations(tags, mediaInfo)];
}

function rescueViolations(tags: Record<string, string>): string[] {
  const rescued = tags.playback_outcome === "rescued";
  return [
    ...["rescue_reason", "rescue_to"].filter((tag) => (tags[tag] === NONE) === rescued),
    ...["playback_terminal"].filter((tag) => tags[tag] === String(rescued)),
    ...noneOnARescue.filter((tag) => rescued && tags[tag] !== NONE),
  ].map((tag) => `${tag}=${tags[tag]} with playback_outcome ${tags.playback_outcome}`);
}

function mediaFactViolations(tags: Record<string, string>, mediaInfo: MediaInfoFixture): string[] {
  const expected: Record<string, string> = {};
  const expect = (facts: string[], value: string) => facts.forEach((fact) => (expected[fact] = value));
  if (mediaInfo === "missing") {
    expect([...videoFacts, ...audioFacts, "container_family"], UNKNOWN);
  } else if (mediaInfo === "no_streams") {
    expect([...videoFacts, ...audioFacts], UNKNOWN);
  } else if (mediaInfo === "audio_only") {
    expect(videoFacts, NONE);
  } else if (mediaInfo === "video_only") {
    expect(audioFacts, NONE);
  }
  const absentWithoutMediaInfo = mediaInfo === "missing" || mediaInfo === "no_streams" ? [] : [...videoFacts, ...audioFacts];
  return [
    ...Object.entries(expected)
      .filter(([tag, value]) => tags[tag] !== value)
      .map(([tag]) => `${tag}=${tags[tag]} with media_info ${mediaInfo}`),
    ...absentWithoutMediaInfo
      .filter((tag) => !(tag in expected) && tags[tag] === NONE)
      .map((tag) => `${tag}=none with media_info ${mediaInfo}`),
  ];
}
