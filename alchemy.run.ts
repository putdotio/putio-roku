import { readdirSync } from "node:fs";
import { join, relative } from "node:path";
import * as AWS from "@alchemy.run/aws";
import * as Alchemy from "alchemy";
import { Stage } from "alchemy/Stage";
import * as Config from "effect/Config";
import * as Effect from "effect/Effect";

const domain = "roku.put.io";
const sitePath = "dist/public";
const tags = { Project: "putio-roku", Repo: "putdotio/putio-roku", ManagedBy: "Alchemy" };

export default Alchemy.Stack(
  "putio-roku",
  {
    providers: AWS.providers(),
    state: AWS.state({ backend: "s3", name: "putio-frontend" }),
  },
  Effect.gen(function* () {
    const stage = yield* Stage;
    if (stage !== "production") {
      return yield* Effect.die(`putio-roku only deploys the production stage, not ${stage}.`);
    }

    const hostedZoneId = yield* Config.NonEmptyString("AWS_ROUTE53_ZONE_ID");
    const cert = yield* Config.NonEmptyString("AWS_WILDCARD_CERT_ARN");
    const bucketName = yield* Config.NonEmptyString("AWS_SITE_BUCKET_NAME");
    const runId = yield* Config.String("GITHUB_RUN_ID").pipe(Config.withDefault("local"));

    const site = yield* AWS.Website.StaticSite("Site", {
      path: sitePath,
      build: {
        command: "true",
        output: ".",
        env: { ROKU_DEPLOY_RUN: runId },
      },
      bucketName,
      errorPage: "index.html",
      assets: { fileOptions: fileOptions() },
      invalidation: {
        paths: ["/", "/index.html", "/v2.zip", "/version.json", "/releases/v2/*"],
        wait: true,
      },
      domain: { name: domain, cert, hostedZoneId },
      tags,
    });

    return { url: site.url };
  }),
);

function fileOptions() {
  const files = readdirSync(sitePath, { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile())
    .map((entry) => relative(sitePath, join(entry.parentPath, entry.name)));
  const releases = files.filter((file) => file.startsWith("releases/") && file.endsWith(".zip"));
  return [
    { files: "index.html", cacheControl: "public,max-age=300" },
    { files: "v2.zip", cacheControl: "public,max-age=300", contentType: "application/zip" },
    {
      files: "version.json",
      cacheControl: "public,max-age=300",
      contentType: "application/json",
    },
    ...(releases.length > 0
      ? [
          {
            files: releases,
            cacheControl: "public,max-age=31536000,immutable",
            contentType: "application/zip",
          },
        ]
      : []),
  ];
}
