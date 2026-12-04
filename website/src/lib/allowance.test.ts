import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import { EVEN_WEIGHTS, plan, type Weekday, type WeekdayWeights } from "./allowance.ts";

interface Reference {
  name: string;
  policy: "even" | "weekly";
  weights: Record<string, number>;
  remaining: number;
  periodStart: string;
  periodEnd: string;
  asOf: string;
  validation: string;
  allocations: { date: string; percentage: number }[];
}

// Recorded from Sources/Core/AllocationEngine.swift, see fixtures/README.md.
const references = JSON.parse(
  readFileSync(new URL("./fixtures/engine-reference.json", import.meta.url), "utf8"),
) as Reference[];

for (const ref of references) {
  test(`matches the Swift engine: ${ref.name}`, () => {
    const weights =
      ref.policy === "weekly" ? (ref.weights as unknown as WeekdayWeights) : undefined;
    const result = plan({
      remaining: ref.remaining,
      periodStart: ref.periodStart,
      periodEnd: ref.periodEnd,
      asOf: ref.asOf,
      weights,
    });
    assert.deepEqual(
      result.days.map((d) => ({ date: d.date, percentage: d.percentage })),
      ref.allocations,
    );
    if (ref.validation.startsWith("noEligibleDays")) assert.equal(result.retained, ref.remaining);
  });
}

test("the shares always add up to the allowance", () => {
  for (const remaining of [0.01, 7, 33.33, 60, 99.99, 100]) {
    const result = plan({ remaining, asOf: "2026-12-10", periodEnd: "2026-12-31" });
    const sum = result.days.reduce((total, d) => total + d.percentage, 0);
    assert.ok(Math.abs(sum - remaining) < 1e-9, `${remaining} became ${sum}`);
  }
});

test("a period that has ended retains the allowance", () => {
  const result = plan({ remaining: 40, asOf: "2026-12-05", periodEnd: "2026-11-30" });
  assert.deepEqual(result, { days: [], retained: 40 });
});

test("weights that exclude every remaining day retain the allowance", () => {
  const weekendsOff: WeekdayWeights = { ...EVEN_WEIGHTS, 1: 0, 7: 0 };
  // 2026-12-12 and 2026-12-13 are a Saturday and a Sunday.
  const result = plan({
    remaining: 10,
    asOf: "2026-12-12",
    periodEnd: "2026-12-13",
    weights: weekendsOff,
  });
  assert.equal(result.retained, 10);
});

test("a weekday of 0 weight gets nothing and others share its portion", () => {
  const w: WeekdayWeights = { ...EVEN_WEIGHTS };
  (w as Record<Weekday, number>)[1] = 0;
  const result = plan({ remaining: 60, asOf: "2026-12-10", periodEnd: "2026-12-31", weights: w });
  assert.equal(result.days.find((d) => d.weekday === 1)?.percentage, 0);
});
