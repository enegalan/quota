import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import { assertConsistent, parseProvidersMd } from "./catalogue.ts";

const SOURCE = readFileSync(new URL("../../../PROVIDERS.md", import.meta.url), "utf8");

test("PROVIDERS.md rows are parsed with their group and status", () => {
  const rows = parseProvidersMd(SOURCE);
  assert.ok(rows.length >= 15);
  assert.equal(rows.find((r) => r.name === "Cursor")?.status, "Implemented");
  assert.equal(rows.find((r) => r.name === "Claude Code")?.group, "Coding command-line tools");
});

test("the provider data matches PROVIDERS.md", () => {
  assert.doesNotThrow(() => assertConsistent(parseProvidersMd(SOURCE)));
});

test("an Implemented provider missing from the data is reported", () => {
  const rows = parseProvidersMd(SOURCE);
  rows.push({ name: "Brand New", website: "", status: "Implemented", paces: "", group: "x" });
  assert.throws(() => assertConsistent(rows), /Brand New/);
});
