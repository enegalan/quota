import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { marked } from "marked";
import { SITE } from "./site.ts";

export interface ChangelogSection {
  category: string;
  /** Inline HTML of each entry, rendered from the Markdown of CHANGELOG.md. */
  items: string[];
}

export interface ChangelogRelease {
  /** `Unreleased` or a semantic version such as `1.5.0`. */
  version: string;
  /** ISO date, or null for `Unreleased`. */
  date: string | null;
  unreleased: boolean;
  /** Stable anchor, for example `v1-5-0` or `unreleased`. */
  anchor: string;
  sections: ChangelogSection[];
}

const RELEASE_HEADING = /^## \[([^\]]+)\](?: - (\d{4}-\d{2}-\d{2}))?\s*$/;

/** The repository root, one folder above `website/` where the build runs. */
export function repoFile(...parts: string[]): string {
  return resolve(process.cwd(), "..", ...parts);
}

export function anchorFor(version: string): string {
  return version.toLowerCase() === "unreleased" ? "unreleased" : `v${version.replaceAll(".", "-")}`;
}

/** Relative links in the changelog point into the repository, so make them absolute. */
function absolutise(markdown: string): string {
  return markdown.replace(/\]\((?!https?:|#|mailto:)([^)\s]+)\)/g, (_m, path: string) => {
    return `](${SITE.repoUrl}/blob/main/${path.replace(/^\.?\//, "")})`;
  });
}

function renderInline(markdown: string): string {
  const html = marked.parseInline(absolutise(markdown), { async: false }) as string;
  return html.replace(/<a href="(https?:[^"]+)"/g, '<a href="$1" rel="noopener"');
}

/** Parses Keep a Changelog Markdown. Pure, so it can be tested without the filesystem. */
export function parseChangelog(markdown: string): ChangelogRelease[] {
  const releases: ChangelogRelease[] = [];
  let release: ChangelogRelease | undefined;
  let section: ChangelogSection | undefined;
  let item: string[] | undefined;

  const flushItem = () => {
    if (item && section) section.items.push(renderInline(item.join(" ").trim()));
    item = undefined;
  };

  for (const line of markdown.split(/\r?\n/)) {
    const heading = RELEASE_HEADING.exec(line);
    if (heading) {
      flushItem();
      const version = heading[1]!;
      release = {
        version,
        date: heading[2] ?? null,
        unreleased: version.toLowerCase() === "unreleased",
        anchor: anchorFor(version),
        sections: [],
      };
      section = undefined;
      releases.push(release);
      continue;
    }
    if (!release) continue;

    const category = /^### (.+?)\s*$/.exec(line);
    if (category) {
      flushItem();
      section = { category: category[1]!, items: [] };
      release.sections.push(section);
      continue;
    }
    if (!section) continue;

    const bullet = /^- (.*)$/.exec(line);
    if (bullet) {
      flushItem();
      item = [bullet[1]!];
    } else if (item && /^\s+\S/.test(line)) {
      item.push(line.trim());
    } else if (line.trim() === "") {
      flushItem();
    }
  }
  flushItem();
  return releases;
}

let cached: ChangelogRelease[] | undefined;

/** Parsed once per build: the footer and most pages all ask for it. */
export function loadChangelog(): ChangelogRelease[] {
  cached ??= parseChangelog(readFileSync(repoFile("CHANGELOG.md"), "utf8"));
  return cached;
}

/** The newest released version (not `Unreleased`). */
export function latestVersion(releases = loadChangelog()): ChangelogRelease {
  const latest = releases.find((r) => !r.unreleased);
  if (!latest) throw new Error("CHANGELOG.md has no released version");
  return latest;
}
