import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import { parseChangelog } from "./changelog.ts";

const SOURCE = readFileSync(new URL("../../../CHANGELOG.md", import.meta.url), "utf8");

test("every released heading in CHANGELOG.md becomes one release, in order", () => {
  const headings = [...SOURCE.matchAll(/^## \[([^\]]+)\]/gm)].map((m) => m[1]);
  const parsed = parseChangelog(SOURCE).map((r) => r.version);
  assert.deepEqual(parsed, headings);
});

test("every bullet in the Markdown is rendered exactly once", () => {
  const bullets = SOURCE.split("\n").filter((l) => /^- /.test(l)).length;
  const rendered = parseChangelog(SOURCE)
    .flatMap((r) => r.sections)
    .flatMap((s) => s.items).length;
  assert.equal(rendered, bullets);
});

test("dates, categories and anchors are kept", () => {
  const [unreleased, latest] = parseChangelog(SOURCE);
  assert.equal(unreleased!.unreleased, true);
  assert.equal(unreleased!.date, null);
  assert.equal(unreleased!.anchor, "unreleased");
  assert.match(latest!.date!, /^\d{4}-\d{2}-\d{2}$/);
  assert.match(latest!.anchor, /^v\d+-\d+-\d+$/);
  assert.ok(latest!.sections.every((s) => s.category.length > 0));
});

test("continuation lines are joined and links become absolute", () => {
  const [release] = parseChangelog(
    "## [1.0.0] - 2026-01-01\n\n### Fixed\n\n- First line\n  continues [spec](spec/a.md) here.\n- Second.\n",
  );
  assert.equal(release!.sections[0]!.items.length, 2);
  assert.match(
    release!.sections[0]!.items[0]!,
    /^First line continues <a href="https:\/\/github\.com\/enegalan\/quota\/blob\/main\/spec\/a\.md"/,
  );
});
