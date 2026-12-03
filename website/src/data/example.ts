/**
 * One worked example, shared by the product illustration and the "How it works"
 * page, so every figure on the site comes from the same numbers.
 *
 * A 100% plan renews on 31 December. Today is Thursday 10 December and the policy
 * is "weekdays only". Usage for 1 to 9 December is invented, but everything derived
 * from it (each day’s plan, today’s share) is computed with the real allocation
 * rules, see `src/lib/allowance.ts`.
 */
import { WEEKDAYS_ONLY_WEIGHTS, plan, type Weekday } from "../lib/allowance.ts";

export const PERIOD_START = "2026-12-01";
export const PERIOD_END = "2026-12-31";
export const TODAY = "2026-12-10";

/** Invented usage per day, in percent of the plan. Weekend days are 0. */
const USED: Record<string, number> = {
  "2026-12-01": 5.0,
  "2026-12-02": 6.5,
  "2026-12-03": 4.0,
  "2026-12-04": 5.5,
  "2026-12-05": 0,
  "2026-12-06": 0,
  "2026-12-07": 6.5,
  "2026-12-08": 6.0,
  "2026-12-09": 6.5,
};

export const USED_TODAY = 1.5;

export interface PastDay {
  date: string;
  day: number;
  weekday: Weekday;
  used: number;
  /** What the plan said that morning, from the last reading before the day began. */
  planned: number;
  over: boolean;
}

const dayOf = (date: string) => Number(date.slice(8));

const pastDates = Object.keys(USED).sort();

export const PAST: PastDay[] = pastDates.map((date, index) => {
  const usedBefore = pastDates.slice(0, index).reduce((sum, d) => sum + USED[d]!, 0);
  const morning = plan({
    remaining: 100 - usedBefore,
    asOf: date,
    periodEnd: PERIOD_END,
    weights: WEEKDAYS_ONLY_WEIGHTS,
  });
  const today = morning.days[0]!;
  const planned = today.percentage;
  const used = USED[date]!;
  return { date, day: dayOf(date), weekday: today.weekday, used, planned, over: used > planned };
});

export const USED_BEFORE_TODAY = pastDates.reduce((sum, d) => sum + USED[d]!, 0);
export const REMAINING_AT_DAY_START = 100 - USED_BEFORE_TODAY;

/** The plan as it stood when today began. */
export const TODAY_PLAN = plan({
  remaining: REMAINING_AT_DAY_START,
  asOf: TODAY,
  periodEnd: PERIOD_END,
  weights: WEEKDAYS_ONLY_WEIGHTS,
});

export const TODAY_PLANNED = TODAY_PLAN.days[0]!.percentage;
export const DAYS_LEFT = TODAY_PLAN.days.length;
export const USED_OVERALL = USED_BEFORE_TODAY + USED_TODAY;

/** The same remaining allowance under an even policy, for comparison. */
export const EVEN_PLAN = plan({
  remaining: REMAINING_AT_DAY_START,
  asOf: TODAY,
  periodEnd: PERIOD_END,
});

export const fmt = (value: number): string => value.toFixed(2);
