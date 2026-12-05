import { useId, useMemo, useState } from "react";
import { formatDateWithWeekday, interpolate, pluralForm } from "../i18n/core.ts";
import DatePicker from "./DatePicker.tsx";
import type { Locale } from "../i18n/locales.ts";
import type { Messages } from "../i18n/messages/index.ts";
import {
  EVEN_WEIGHTS,
  WEEKDAYS,
  WEEKDAYS_ONLY_WEIGHTS,
  plan,
  type WeekdayWeights,
} from "../lib/allowance.ts";

type PolicyKind = "even" | "weekdays" | "custom";

interface Props {
  locale: Locale;
  messages: Messages["calculator"];
  /** Weekday names in the locale, Monday first, matching `WEEKDAYS`. */
  weekdayNames: { short: string[]; long: string[] };
  /** Example values shown before the visitor changes anything (ISO dates). */
  initial: { usedBeforeToday: number; today: string; renewal: string };
}

const todayIso = () => {
  const now = new Date();
  const month = String(now.getMonth() + 1).padStart(2, "0");
  const day = String(now.getDate()).padStart(2, "0");
  return `${now.getFullYear()}-${month}-${day}`;
};

const pct = (value: number) => `${value.toFixed(2)}%`;

export default function Calculator({ locale, messages: words, weekdayNames, initial }: Props) {
  const ids = { used: useId(), today: useId(), renewal: useId(), policy: useId() };
  const [used, setUsed] = useState(String(initial.usedBeforeToday));
  const [today, setToday] = useState(todayIso);
  const [renewal, setRenewal] = useState(() => {
    const interval = Math.max(0, Math.round((Date.parse(`${initial.renewal}T00:00:00Z`) - Date.parse(`${initial.today}T00:00:00Z`)) / 86_400_000));
    return new Date(Date.parse(`${todayIso()}T00:00:00Z`) + interval * 86_400_000).toISOString().slice(0, 10);
  });
  const [policy, setPolicy] = useState<PolicyKind>("weekdays");
  const [custom, setCustom] = useState<WeekdayWeights>({ ...EVEN_WEIGHTS, 6: 2 });

  const usedValue = Number(used);
  const valid =
    used.trim() !== "" && Number.isFinite(usedValue) && usedValue >= 0 && usedValue <= 100;

  const result = useMemo(() => {
    if (!valid) return null;
    const weights =
      policy === "even" ? undefined : policy === "weekdays" ? WEEKDAYS_ONLY_WEIGHTS : custom;
    return plan({ remaining: 100 - usedValue, asOf: today, periodEnd: renewal, weights });
  }, [valid, usedValue, today, renewal, policy, custom]);

  const dateLabel = (iso: string) => formatDateWithWeekday(locale, iso);

  const field =
    "mt-1.5 block min-h-11 w-full rounded-xl border-2 border-line bg-surface px-3 py-2 text-base text-fg";

  return (
    <div className="card p-6 sm:p-8">
      <form
        className="grid gap-5 sm:grid-cols-2"
        onSubmit={(event) => event.preventDefault()}
      >
        <div>
          <label
            htmlFor={ids.used}
            className="text-sm font-semibold"
          >
            {words.used}
          </label>
          <input
            id={ids.used}
            name="used"
            autoComplete="off"
            className={`${field} tabular-nums`}
            type="number"
            inputMode="decimal"
            min={0}
            max={100}
            step="0.01"
            value={used}
            onChange={(event) => setUsed(event.target.value)}
          />
        </div>
        <div>
          <label
            htmlFor={ids.policy}
            className="text-sm font-semibold"
          >
            {words.policy}
          </label>
          <select
            id={ids.policy}
            name="policy"
            autoComplete="off"
            className={field}
            value={policy}
            onChange={(event) => setPolicy(event.target.value as PolicyKind)}
          >
            <option value="even">{words.policyEven}</option>
            <option value="weekdays">{words.policyWeekdays}</option>
            <option value="custom">{words.policyCustom}</option>
          </select>
        </div>
        <div>
          <label
            htmlFor={ids.today}
            className="text-sm font-semibold"
          >
            {words.today}
          </label>
          <DatePicker
            id={ids.today}
            value={today}
            onChange={setToday}
            locale={locale}
            labels={words.datePicker}
            weekdays={weekdayNames.short}
            className={field}
          />
          <button
            type="button"
            className="link mt-2 min-h-8 text-sm"
            onClick={() => setToday(todayIso())}
          >
            {words.useToday}
          </button>
        </div>
        <div>
          <label
            htmlFor={ids.renewal}
            className="text-sm font-semibold"
          >
            {words.renewal}
          </label>
          <DatePicker
            id={ids.renewal}
            value={renewal}
            onChange={setRenewal}
            locale={locale}
            labels={words.datePicker}
            weekdays={weekdayNames.short}
            className={field}
          />
        </div>

        {policy === "custom" && (
          <fieldset className="sm:col-span-2">
            <legend className="text-sm font-semibold">{words.weights}</legend>
            <div className="mt-2 grid grid-cols-2 gap-3 xs:grid-cols-4 sm:grid-cols-7">
              {WEEKDAYS.map((day, index) => (
                <label
                  key={day}
                  className="text-sm"
                >
                  <span aria-hidden="true">{weekdayNames.short[index]}</span>
                  <span className="sr-only">{weekdayNames.long[index]}</span>
                  <input
                    className={`${field} tabular-nums`}
                    type="number"
                    min={0}
                    max={10}
                    step={1}
                    value={custom[day]}
                    onChange={(event) =>
                      setCustom({
                        ...custom,
                        [day]: Math.max(0, Math.round(Number(event.target.value) || 0)),
                      })
                    }
                  />
                </label>
              ))}
            </div>
          </fieldset>
        )}
      </form>

      <div
        className="mt-8 border-t-2 border-line pt-6"
        aria-live="polite"
      >
        {!result && <p className="text-muted">{words.prompt}</p>}
        {result && result.days.length === 0 && (
          <p>{interpolate(words.nothingToPlan, { remaining: pct(100 - usedValue) })}</p>
        )}
        {result && result.days.length > 0 && (
          <>
            <p className="text-sm font-semibold tracking-wide text-muted uppercase">
              {interpolate(words.plannedFor, { date: dateLabel(result.days[0]!.date) })}
            </p>
            <p className="mt-1 text-5xl font-semibold tracking-tight tabular-nums">
              {pct(result.days[0]!.percentage)}
            </p>
            <p className="mt-2 text-muted tabular-nums">
              {interpolate(words.left[pluralForm(locale, result.days.length)], {
                remaining: pct(100 - usedValue),
                count: result.days.length,
                end: dateLabel(renewal),
              })}
            </p>
            <h3 className="mt-6 text-base font-semibold">{words.nextDays}</h3>
            <ul className="mt-2 grid grid-cols-1 gap-x-6 gap-y-1 text-sm tabular-nums xs:grid-cols-2 sm:grid-cols-4">
              {result.days.slice(0, 8).map((day) => (
                <li
                  key={day.date}
                  className="flex justify-between gap-2 border-b-2 border-line py-1"
                >
                  <span className="text-muted">{dateLabel(day.date)}</span>
                  <span>{pct(day.percentage)}</span>
                </li>
              ))}
            </ul>
          </>
        )}
      </div>
    </div>
  );
}
