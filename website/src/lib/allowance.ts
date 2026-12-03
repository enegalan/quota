/**
 * Daily allowance, as Quota's AllocationEngine computes it.
 *
 * This is a port of `Sources/Core/AllocationEngine.swift` for the `even` and
 * `weekly` policies. It exists so the site can show worked examples and a
 * calculator. `allowance.test.ts` compares it with output recorded from the Swift
 * engine, so the two cannot drift apart silently.
 *
 * Dates are plain `YYYY-MM-DD` strings and all date arithmetic is UTC, which keeps
 * the result identical in every visitor's time zone.
 */

/** Weekday numbers follow Apple's Calendar: 1 is Sunday and 7 is Saturday. */
export type Weekday = 1 | 2 | 3 | 4 | 5 | 6 | 7;
export type WeekdayWeights = Record<Weekday, number>;

/** Weekdays in display order, Monday first. Their names come from `Intl`, per locale. */
export const WEEKDAYS: readonly Weekday[] = [2, 3, 4, 5, 6, 7, 1];

export const EVEN_WEIGHTS: WeekdayWeights = { 1: 1, 2: 1, 3: 1, 4: 1, 5: 1, 6: 1, 7: 1 };
/** Weekends excluded, weekdays weighted one. */
export const WEEKDAYS_ONLY_WEIGHTS: WeekdayWeights = { 1: 0, 2: 1, 3: 1, 4: 1, 5: 1, 6: 1, 7: 0 };

export interface PlanInput {
  /** Percentage of the plan still unused, 0 to 100. */
  remaining: number;
  /** Last day of the period, inclusive. */
  periodEnd: string;
  /** The day the plan is made on. Days before it are never planned. */
  asOf: string;
  /** First day of the period. Days before it are never planned. */
  periodStart?: string;
  /** Relative weight of each weekday. Omit for every day equal. */
  weights?: WeekdayWeights;
}

export interface DayShare {
  date: string;
  weekday: Weekday;
  /** Percentage of the whole plan, to two decimals. */
  percentage: number;
}

export interface Plan {
  days: DayShare[];
  /** Set when no day can take the allowance (the period ended or all weights are zero). */
  retained: number | null;
}

/** Two decimals, the precision of the engine's `percentagePrecisionScale`. */
const SCALE = 100;

function parse(date: string): number {
  const [y, m, d] = date.split("-").map(Number) as [number, number, number];
  return Date.UTC(y, m - 1, d);
}

function format(ms: number): string {
  return new Date(ms).toISOString().slice(0, 10);
}

const DAY_MS = 86_400_000;

function weekdayOf(ms: number): Weekday {
  return (new Date(ms).getUTCDay() + 1) as Weekday;
}

/** The days an allowance may land on: today onwards, inside the period. */
export function eligibleDays(
  input: Pick<PlanInput, "asOf" | "periodStart" | "periodEnd">,
): number[] {
  const first = Math.max(
    parse(input.asOf),
    input.periodStart ? parse(input.periodStart) : -Infinity,
  );
  const last = parse(input.periodEnd);
  const days: number[] = [];
  for (let ms = first; ms <= last; ms += DAY_MS) days.push(ms);
  return days;
}

/**
 * Rounds shares so they add up to the allowance exactly (largest remainder),
 * because rounding each day on its own can leave the total a hundredth off.
 */
function quantize(exact: number[], total: number): number[] {
  const units = exact.map((share) => {
    const scaled = share * SCALE;
    return { units: Math.floor(scaled), remainder: scaled - Math.floor(scaled) };
  });
  let owed = Math.round(total * SCALE) - Math.round(units.reduce((sum, u) => sum + u.units, 0));
  const ranked = units.map((_, i) => i).sort((a, b) => units[b]!.remainder - units[a]!.remainder);
  for (const index of ranked) {
    if (owed <= 0) break;
    units[index]!.units += 1;
    owed -= 1;
  }
  return units.map((u) => u.units / SCALE);
}

export function plan(input: PlanInput): Plan {
  const remaining = Math.max(0, input.remaining);
  const days = eligibleDays(input);
  if (days.length === 0) return { days: [], retained: remaining };

  const weights = input.weights ?? EVEN_WEIGHTS;
  const perDay = days.map((ms) => ({ ms, weight: weights[weekdayOf(ms)] }));
  const totalWeight = perDay.reduce((sum, d) => sum + d.weight, 0);
  if (totalWeight <= 0) return { days: [], retained: remaining };

  const exact = input.weights
    ? perDay.map((d) => (remaining * d.weight) / totalWeight)
    : perDay.map(() => remaining / days.length);
  const shares = quantize(exact, remaining);

  return {
    days: perDay.map((d, i) => ({
      date: format(d.ms),
      weekday: weekdayOf(d.ms),
      percentage: shares[i]!,
    })),
    retained: null,
  };
}
