/**
 * One worked example, shared by the product illustration and the "How it works"
 * page, so every figure on the site comes from the same numbers.
 *
 * The period is the current calendar month. Today is the real local date. Usage
 * for earlier days in the month is invented; plans use an even policy so product
 * illustrations stay readable on weekends. How-it-works keeps a separate
 * weekdays-only plan for the shape comparison. Rules: `src/lib/allowance.ts`.
 */
import { WEEKDAYS_ONLY_WEIGHTS, plan, type Weekday } from "../lib/allowance.ts";

const DAY_MS = 86_400_000;

/** Local calendar date as `YYYY-MM-DD`. */
export function todayIso(): string {
  const now = new Date();
  return `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, "0")}-${String(now.getDate()).padStart(2, "0")}`;
}

export function addDays(iso: string, days: number): string {
  return new Date(Date.parse(`${iso}T00:00:00Z`) + days * DAY_MS).toISOString().slice(0, 10);
}

function monthBounds(iso: string): { start: string; end: string } {
  const [year, month] = iso.split("-").map(Number) as [number, number];
  const start = `${year}-${String(month).padStart(2, "0")}-01`;
  const end = new Date(Date.UTC(year, month, 0)).toISOString().slice(0, 10);
  return { start, end };
}

function weekdayOf(iso: string): Weekday {
  return (new Date(`${iso}T00:00:00Z`).getUTCDay() + 1) as Weekday;
}

const dayOf = (date: string) => Number(date.slice(8));

/** Invented weekday usage samples, scaled later so the month totals ~40% used. */
const WEEKDAY_SAMPLES = [5.0, 6.5, 4.0, 5.5, 6.5, 6.0, 6.5];
const TARGET_USED_BEFORE_TODAY = 40;

export const TODAY = todayIso();
const bounds = monthBounds(TODAY);
export const PERIOD_START = bounds.start;
export const PERIOD_END = bounds.end;

function inventPastUsage(): Record<string, number> {
  const raw: { date: string; weight: number }[] = [];
  let sample = 0;
  for (
    let ms = Date.parse(`${PERIOD_START}T00:00:00Z`);
    ms < Date.parse(`${TODAY}T00:00:00Z`);
    ms += DAY_MS
  ) {
    const date = new Date(ms).toISOString().slice(0, 10);
    const weekday = weekdayOf(date);
    const weekend = weekday === 1 || weekday === 7;
    raw.push({
      date,
      weight: weekend ? 0 : WEEKDAY_SAMPLES[sample++ % WEEKDAY_SAMPLES.length]!,
    });
  }
  const weightSum = raw.reduce((sum, day) => sum + day.weight, 0);
  if (weightSum === 0) {
    return Object.fromEntries(raw.map((day) => [day.date, 0]));
  }
  const used: Record<string, number> = {};
  let assigned = 0;
  const lastWeighted = [...raw].reverse().find((day) => day.weight > 0);
  for (const day of raw) {
    if (day.weight === 0) {
      used[day.date] = 0;
      continue;
    }
    if (day === lastWeighted) {
      used[day.date] = Number((TARGET_USED_BEFORE_TODAY - assigned).toFixed(2));
      continue;
    }
    const value = Number(((TARGET_USED_BEFORE_TODAY * day.weight) / weightSum).toFixed(2));
    used[day.date] = value;
    assigned += value;
  }
  return used;
}

const USED = inventPastUsage();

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

const pastDates = Object.keys(USED).sort();

export const PAST: PastDay[] = pastDates.map((date, index) => {
  const usedBefore = pastDates.slice(0, index).reduce((sum, d) => sum + USED[d]!, 0);
  const morning = plan({
    remaining: 100 - usedBefore,
    asOf: date,
    periodEnd: PERIOD_END,
  });
  const today = morning.days[0];
  const planned = today?.percentage ?? 0;
  const used = USED[date]!;
  return {
    date,
    day: dayOf(date),
    weekday: today?.weekday ?? weekdayOf(date),
    used,
    planned,
    over: used > planned,
  };
});

export const USED_BEFORE_TODAY = pastDates.reduce((sum, d) => sum + USED[d]!, 0);
export const REMAINING_AT_DAY_START = 100 - USED_BEFORE_TODAY;

/** The plan as it stood when today began (even policy). */
export const TODAY_PLAN = plan({
  remaining: REMAINING_AT_DAY_START,
  asOf: TODAY,
  periodEnd: PERIOD_END,
});

export const TODAY_PLANNED = TODAY_PLAN.days[0]?.percentage ?? 0;
export const DAYS_LEFT = TODAY_PLAN.days.length;
export const USED_OVERALL = USED_BEFORE_TODAY + USED_TODAY;

/** Same leftover under an even policy (alias of `TODAY_PLAN`). */
export const EVEN_PLAN = TODAY_PLAN;

/** Same leftover with weekends at weight 0, for the how-it-works shapes. */
export const WEEKDAYS_PLAN = plan({
  remaining: REMAINING_AT_DAY_START,
  asOf: TODAY,
  periodEnd: PERIOD_END,
  weights: WEEKDAYS_ONLY_WEIGHTS,
});

export const fmt = (value: number): string => value.toFixed(2);
