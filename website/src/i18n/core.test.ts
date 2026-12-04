import assert from "node:assert/strict";
import { test } from "node:test";
import { formatDate, formatDateWithWeekday, interpolate, pluralForm, rich } from "./core.ts";

test("dates are day/month/year in every case", () => {
  assert.equal(formatDate("2026-12-03"), "03/12/2026");
  assert.equal(formatDate("2026-01-31"), "31/01/2026");
  assert.equal(formatDateWithWeekday("en", "2026-12-03"), "Thu 03/12/2026");
});

test("interpolate fills variables and fails loudly on a missing one", () => {
  assert.equal(
    interpolate("Quota {version} for {os}", { version: "1.5.0", os: "macOS" }),
    "Quota 1.5.0 for macOS",
  );
  assert.throws(() => interpolate("Hello {name}"), /name/);
});

test("rich escapes HTML and renders the inline markup", () => {
  assert.equal(rich("<script>"), "&lt;script&gt;");
  assert.equal(rich("**Bold.** Then `code`."), "<strong>Bold.</strong> Then <code>code</code>.");
  assert.equal(rich("==today?=="), '<mark class="marker">today?</mark>');
  assert.equal(
    rich("[Go](/download/)", { link: (p) => `/quota${p}` }),
    '<a class="link" href="/quota/download/">Go</a>',
  );
  assert.equal(
    rich("[Repo](https://example.com)"),
    '<a class="link" href="https://example.com" target="_blank" rel="noopener noreferrer">Repo</a>',
  );
  assert.equal(rich("`a`", { codeClass: "code-inline" }), '<code class="code-inline">a</code>');
});

test("plural form follows the locale", () => {
  assert.equal(pluralForm("en", 1), "one");
  assert.equal(pluralForm("en", 2), "other");
});
