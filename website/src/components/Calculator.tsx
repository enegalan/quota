import { useCallback, useId, useMemo, useRef, useState } from "react";
import { formatDateWithWeekday, interpolate, pluralForm } from "../i18n/core.ts";
import DatePicker from "./DatePicker.tsx";
import type { Locale } from "../i18n/locales.ts";
import type { Messages } from "../i18n/messages/index.ts";
import {
  EVEN_WEIGHTS,
  WEEKDAYS,
  WEEKDAYS_ONLY_WEIGHTS,
  plan,
  type Weekday,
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

const WEIGHT_MAX = 5;
const WEIGHT_OPTIONS = Array.from({ length: WEIGHT_MAX + 1 }, (_, weight) => weight);
const USED_MAX = 100;
const USED_STEP = 1;
const USED_JUMP = 5;

const todayIso = () => {
  const now = new Date();
  const month = String(now.getMonth() + 1).padStart(2, "0");
  const day = String(now.getDate()).padStart(2, "0");
  return `${now.getFullYear()}-${month}-${day}`;
};

const pct = (value: number) => `${value.toFixed(2)}%`;

const clampUsed = (value: number) =>
  Math.min(USED_MAX, Math.max(0, Math.round(value / USED_STEP) * USED_STEP));

const clampWeight = (value: number) => Math.min(WEIGHT_MAX, Math.max(0, Math.round(value)));

export default function Calculator({ locale, messages: words, weekdayNames, initial }: Props) {
  const ids = {
    used: useId(),
    today: useId(),
    renewal: useId(),
    policy: useId(),
    readout: useId(),
  };
  const trackRef = useRef<HTMLDivElement>(null);
  const dragging = useRef(false);

  const [used, setUsed] = useState(() => clampUsed(initial.usedBeforeToday));
  const [today, setToday] = useState(todayIso);
  const [renewal, setRenewal] = useState(() => {
    const interval = Math.max(
      0,
      Math.round(
        (Date.parse(`${initial.renewal}T00:00:00Z`) - Date.parse(`${initial.today}T00:00:00Z`)) /
          86_400_000,
      ),
    );
    return new Date(Date.parse(`${todayIso()}T00:00:00Z`) + interval * 86_400_000)
      .toISOString()
      .slice(0, 10);
  });
  const [policy, setPolicy] = useState<PolicyKind>("weekdays");
  const [custom, setCustom] = useState<WeekdayWeights>({ ...EVEN_WEIGHTS, 6: 2 });

  const result = useMemo(() => {
    const weights =
      policy === "even" ? undefined : policy === "weekdays" ? WEEKDAYS_ONLY_WEIGHTS : custom;
    return plan({ remaining: 100 - used, asOf: today, periodEnd: renewal, weights });
  }, [used, today, renewal, policy, custom]);

  const dateLabel = (iso: string) => formatDateWithWeekday(locale, iso);

  const setUsedFromClientX = useCallback((clientX: number) => {
    const track = trackRef.current;
    if (!track) return;
    const rect = track.getBoundingClientRect();
    const ratio = rect.width === 0 ? 0 : (clientX - rect.left) / rect.width;
    setUsed(clampUsed(ratio * USED_MAX));
  }, []);

  const onTrackPointerDown = (event: React.PointerEvent<HTMLDivElement>) => {
    event.preventDefault();
    event.currentTarget.focus();
    dragging.current = true;
    event.currentTarget.setPointerCapture(event.pointerId);
    setUsedFromClientX(event.clientX);
  };

  const onRadioKeyDown = <T extends string | number>(
    event: React.KeyboardEvent<HTMLButtonElement>,
    options: readonly T[],
    current: T,
    onSelect: (value: T) => void,
  ) => {
    const currentIndex = options.indexOf(current);
    if (currentIndex < 0) return;
    const delta =
      event.key === "ArrowRight" || event.key === "ArrowDown"
        ? 1
        : event.key === "ArrowLeft" || event.key === "ArrowUp"
          ? -1
          : 0;
    if (delta === 0) return;
    event.preventDefault();
    const next = options[(currentIndex + delta + options.length) % options.length]!;
    onSelect(next);
    const group = event.currentTarget.closest('[role="radiogroup"]');
    requestAnimationFrame(() => {
      group?.querySelector<HTMLElement>(`[role="radio"][data-value="${next}"]`)?.focus();
    });
  };

  const onTrackPointerMove = (event: React.PointerEvent<HTMLDivElement>) => {
    if (!dragging.current) return;
    setUsedFromClientX(event.clientX);
  };

  const onTrackPointerUp = (event: React.PointerEvent<HTMLDivElement>) => {
    dragging.current = false;
    if (event.currentTarget.hasPointerCapture(event.pointerId)) {
      event.currentTarget.releasePointerCapture(event.pointerId);
    }
  };

  const onSliderKeyDown = (event: React.KeyboardEvent<HTMLDivElement>) => {
    const steps: Record<string, number> = {
      ArrowLeft: -USED_STEP,
      ArrowDown: -USED_STEP,
      ArrowRight: USED_STEP,
      ArrowUp: USED_STEP,
      PageDown: -USED_JUMP,
      PageUp: USED_JUMP,
    };
    if (event.key === "Home") {
      event.preventDefault();
      setUsed(0);
      return;
    }
    if (event.key === "End") {
      event.preventDefault();
      setUsed(USED_MAX);
      return;
    }
    const delta = steps[event.key];
    if (delta === undefined) return;
    event.preventDefault();
    setUsed((current) => clampUsed(current + delta));
  };

  const setWeight = (day: Weekday, value: number) => {
    setCustom((current) => ({ ...current, [day]: clampWeight(value) }));
  };

  const policies: { id: PolicyKind; label: string }[] = [
    { id: "even", label: words.policyEven },
    { id: "weekdays", label: words.policyWeekdays },
    { id: "custom", label: words.policyCustom },
  ];

  const dateField =
    "calc-date flex min-h-11 w-full cursor-pointer items-center justify-between gap-3 rounded-lg border-2 border-line bg-surface px-3 py-2 text-left font-mono text-sm tabular-nums";

  return (
    <div className="calc-panel">
      <div
        className="calc-chrome"
        aria-hidden="true"
      >
        <span className="calc-dot" />
        <span className="calc-dot" />
        <span className="calc-dot" />
        <span className="calc-chrome-title">{words.panel}</span>
      </div>

      <div className="calc-body">
        <div className="calc-controls">
          <div className="calc-field">
            <div className="calc-field-head">
              <label
                id={ids.used}
                className="calc-label"
              >
                {words.used}
              </label>
              <span
                className="calc-used-value"
                aria-hidden="true"
              >
                {used}
                <span className="calc-used-unit">%</span>
              </span>
            </div>
            <div className="calc-slider-row">
              <button
                type="button"
                className="calc-step"
                aria-label={words.decrease}
                onClick={() => setUsed((current) => clampUsed(current - USED_STEP))}
              >
                −
              </button>
              <div
                ref={trackRef}
                role="slider"
                tabIndex={0}
                aria-labelledby={ids.used}
                aria-valuemin={0}
                aria-valuemax={USED_MAX}
                aria-valuenow={used}
                aria-valuetext={`${used}%`}
                className="calc-track"
                onPointerDown={onTrackPointerDown}
                onPointerMove={onTrackPointerMove}
                onPointerUp={onTrackPointerUp}
                onPointerCancel={onTrackPointerUp}
                onKeyDown={onSliderKeyDown}
              >
                <span
                  className="calc-fill"
                  style={{ width: `${used}%` }}
                />
                <span
                  className="calc-thumb"
                  style={{ left: `${used}%` }}
                />
              </div>
              <button
                type="button"
                className="calc-step"
                aria-label={words.increase}
                onClick={() => setUsed((current) => clampUsed(current + USED_STEP))}
              >
                +
              </button>
            </div>
          </div>

          <div className="calc-field">
            <p
              id={ids.policy}
              className="calc-label"
            >
              {words.policy}
            </p>
            <div
              role="radiogroup"
              aria-labelledby={ids.policy}
              className="calc-policies"
            >
              {policies.map((item) => {
                const selected = policy === item.id;
                return (
                  <button
                    key={item.id}
                    type="button"
                    role="radio"
                    data-value={item.id}
                    aria-checked={selected}
                    tabIndex={selected ? 0 : -1}
                    className={`calc-policy${selected ? " is-on" : ""}`}
                    onClick={() => setPolicy(item.id)}
                    onKeyDown={(event) =>
                      onRadioKeyDown(
                        event,
                        policies.map((entry) => entry.id),
                        policy,
                        setPolicy,
                      )
                    }
                  >
                    {item.label}
                  </button>
                );
              })}
            </div>
          </div>

          <div className="calc-dates">
            <div className="calc-field">
              <div className="calc-field-head">
                <label
                  htmlFor={ids.today}
                  className="calc-label"
                >
                  {words.today}
                </label>
                <button
                  type="button"
                  className="calc-today-link"
                  onClick={() => setToday(todayIso())}
                >
                  {words.useToday}
                </button>
              </div>
              <DatePicker
                id={ids.today}
                value={today}
                onChange={setToday}
                locale={locale}
                labels={words.datePicker}
                weekdays={weekdayNames.short}
                className={dateField}
              />
            </div>
            <div className="calc-field">
              <label
                htmlFor={ids.renewal}
                className="calc-label"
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
                className={dateField}
              />
            </div>
          </div>

          {policy === "custom" && (
            <div className="calc-field">
              <p className="calc-label">{words.weights}</p>
              <p className="calc-hint">{words.weightsHint}</p>
              <div
                className="calc-eq"
                role="group"
                aria-label={words.weights}
              >
                {WEEKDAYS.map((day, index) => {
                  const value = custom[day];
                  const dayName = weekdayNames.long[index]!;
                  return (
                    <div
                      key={day}
                      className="calc-eq-row"
                      role="radiogroup"
                      aria-label={dayName}
                    >
                      <span
                        className="calc-eq-day"
                        aria-hidden="true"
                      >
                        {weekdayNames.short[index]}
                      </span>
                      <div className="calc-eq-chips">
                        {WEIGHT_OPTIONS.map((weight) => {
                          const selected = value === weight;
                          return (
                            <button
                              key={weight}
                              type="button"
                              role="radio"
                              data-value={weight}
                              aria-checked={selected}
                              tabIndex={selected ? 0 : -1}
                              className={`calc-eq-chip${selected ? " is-on" : ""}`}
                              onClick={() => setWeight(day, weight)}
                              onKeyDown={(event) =>
                                onRadioKeyDown(event, WEIGHT_OPTIONS, value, (next) =>
                                  setWeight(day, next),
                                )
                              }
                            >
                              {weight}
                            </button>
                          );
                        })}
                      </div>
                    </div>
                  );
                })}
              </div>
            </div>
          )}
        </div>

        <div
          className="calc-readout"
          aria-live="polite"
          aria-labelledby={ids.readout}
        >
          {result.days.length === 0 ? (
            <p className="calc-readout-empty">
              {interpolate(words.nothingToPlan, { remaining: pct(100 - used) })}
            </p>
          ) : (
            <>
              <p
                id={ids.readout}
                className="calc-readout-label"
              >
                {interpolate(words.plannedFor, { date: dateLabel(result.days[0]!.date) })}
              </p>
              <p className="calc-readout-big">{pct(result.days[0]!.percentage)}</p>
              <p className="calc-readout-sub">
                {interpolate(words.left[pluralForm(locale, result.days.length)], {
                  remaining: pct(100 - used),
                  count: result.days.length,
                  end: dateLabel(renewal),
                })}
              </p>
              <h3 className="calc-next-heading">{words.nextDays}</h3>
              <ul className="calc-next">
                {result.days.slice(0, 8).map((day) => (
                  <li
                    key={day.date}
                    className="calc-next-row"
                  >
                    <span>{dateLabel(day.date)}</span>
                    <span>{pct(day.percentage)}</span>
                  </li>
                ))}
              </ul>
            </>
          )}
        </div>
      </div>

      <style>{`
        .calc-panel {
          border: 2px solid var(--c-line);
          border-radius: 0.85rem;
          background: var(--c-surface);
          box-shadow: 8px 8px 0 var(--c-shadow);
          overflow: visible;
        }
        .calc-chrome {
          display: flex;
          align-items: center;
          gap: 0.45rem;
          padding: 0.7rem 1rem;
          border-bottom: 2px solid var(--c-line);
          border-radius: 0.7rem 0.7rem 0 0;
          background: var(--c-surface-2);
        }
        .calc-dot {
          width: 0.7rem;
          height: 0.7rem;
          border-radius: 999px;
          background: var(--c-pop);
        }
        .calc-dot:nth-child(2) { background: var(--c-hl); }
        .calc-dot:nth-child(3) { background: var(--c-lime); }
        .calc-chrome-title {
          margin-left: 0.35rem;
          font-family: var(--font-mono, ui-monospace, monospace);
          font-size: 0.75rem;
          font-weight: 800;
          letter-spacing: 0.08em;
          text-transform: uppercase;
          color: var(--c-muted);
        }
        .calc-body {
          display: grid;
          gap: 0;
        }
        @media (min-width: 52rem) {
          .calc-body {
            grid-template-columns: 1.15fr 0.85fr;
          }
        }
        .calc-controls {
          display: grid;
          gap: 1.35rem;
          padding: 1.25rem 1.15rem 1.4rem;
          border-radius: 0 0 0.7rem 0.7rem;
        }
        @media (min-width: 40rem) {
          .calc-controls { padding: 1.5rem; }
        }
        @media (min-width: 52rem) {
          .calc-controls { border-radius: 0 0 0 0.7rem; }
        }
        .calc-field { display: grid; gap: 0.55rem; min-width: 0; }
        .calc-field-head {
          display: flex;
          align-items: baseline;
          justify-content: space-between;
          gap: 0.75rem;
        }
        .calc-label {
          margin: 0;
          font-size: 0.72rem;
          font-weight: 800;
          letter-spacing: 0.08em;
          text-transform: uppercase;
          color: var(--c-muted);
        }
        .calc-hint {
          margin: -0.15rem 0 0;
          color: var(--c-muted);
          font-size: 0.85rem;
          line-height: 1.35;
        }
        .calc-used-value {
          font-family: var(--font-mono, ui-monospace, monospace);
          font-size: 1.35rem;
          font-weight: 800;
          font-variant-numeric: tabular-nums;
          line-height: 1;
        }
        .calc-used-unit {
          margin-left: 0.1rem;
          font-size: 0.85rem;
          color: var(--c-muted);
        }
        .calc-slider-row {
          display: grid;
          grid-template-columns: auto 1fr auto;
          gap: 0.55rem;
          align-items: center;
        }
        .calc-step {
          display: inline-flex;
          width: 2.5rem;
          height: 2.5rem;
          align-items: center;
          justify-content: center;
          border: 2px solid var(--c-line);
          border-radius: 0.45rem;
          background: var(--c-hl);
          color: var(--c-on-hl);
          font-family: var(--font-mono, ui-monospace, monospace);
          font-size: 1.35rem;
          font-weight: 800;
          line-height: 1;
          cursor: pointer;
          box-shadow: 3px 3px 0 var(--c-shadow);
          transition: transform 0.12s cubic-bezier(0.22, 1, 0.36, 1), box-shadow 0.12s;
        }
        .calc-step:hover {
          transform: translate(-1px, -1px);
          box-shadow: 4px 4px 0 var(--c-shadow);
        }
        .calc-step:active {
          transform: translate(3px, 3px);
          box-shadow: 0 0 0 var(--c-shadow);
        }
        .calc-track {
          position: relative;
          height: 2.5rem;
          border: 2px solid var(--c-line);
          border-radius: 0.45rem;
          background:
            repeating-linear-gradient(
              90deg,
              transparent,
              transparent calc(10% - 1px),
              color-mix(in oklab, var(--c-line) 18%, transparent) calc(10% - 1px),
              color-mix(in oklab, var(--c-line) 18%, transparent) 10%
            ),
            var(--c-surface-2);
          cursor: pointer;
          touch-action: none;
          box-shadow: inset 0 0 0 1px color-mix(in oklab, var(--c-line) 8%, transparent);
        }
        .calc-fill {
          position: absolute;
          inset: 0 auto 0 0;
          background: var(--c-accent);
          pointer-events: none;
        }
        .calc-thumb {
          position: absolute;
          top: 50%;
          width: 1.15rem;
          height: 1.85rem;
          border: 2px solid var(--c-line);
          border-radius: 0.25rem;
          background: var(--c-hl);
          box-shadow: 2px 2px 0 var(--c-shadow);
          transform: translate(-50%, -50%);
          pointer-events: none;
        }
        .calc-policies {
          display: flex;
          flex-wrap: nowrap;
          gap: 0.5rem;
          padding-right: 3px;
          padding-bottom: 3px;
        }
        .calc-policy {
          display: flex;
          flex: 1 1 0;
          align-items: center;
          justify-content: center;
          box-sizing: border-box;
          height: 3rem;
          padding: 0 0.55rem;
          border: 2px solid var(--c-line);
          border-radius: 0.55rem;
          background: var(--c-surface);
          color: var(--c-fg);
          font-size: 0.85rem;
          font-weight: 800;
          line-height: 1;
          white-space: nowrap;
          text-align: center;
          cursor: pointer;
          box-shadow: 3px 3px 0 var(--c-shadow);
          transition: background-color 0.12s;
        }
        .calc-policy:hover {
          background: var(--c-surface-2);
        }
        .calc-policy.is-on {
          background: var(--c-accent);
          color: var(--c-on-accent);
        }
        .calc-policy.is-on:hover {
          background: var(--c-accent-hover);
        }
        .calc-dates {
          display: grid;
          gap: 1rem;
        }
        @media (min-width: 36rem) {
          .calc-dates { grid-template-columns: 1fr 1fr; }
        }
        .calc-dates > .calc-field {
          position: relative;
          z-index: 1;
        }
        .calc-dates > .calc-field:focus-within {
          z-index: 40;
        }
        .calc-today-link {
          border: 0;
          background: transparent;
          padding: 0;
          color: var(--c-accent);
          font-size: 0.75rem;
          font-weight: 800;
          text-decoration: underline;
          text-underline-offset: 3px;
          cursor: pointer;
        }
        .calc-today-link:hover {
          background: var(--c-hl);
          color: var(--c-on-hl);
          text-decoration: none;
        }
        .calc-eq {
          display: grid;
          gap: 0.45rem;
        }
        .calc-eq-row {
          display: grid;
          grid-template-columns: 2.4rem 1fr;
          gap: 0.55rem;
          align-items: center;
        }
        .calc-eq-day {
          font-family: var(--font-mono, ui-monospace, monospace);
          font-size: 0.75rem;
          font-weight: 800;
          color: var(--c-muted);
          text-align: right;
        }
        .calc-eq-chips {
          display: grid;
          grid-template-columns: repeat(6, minmax(0, 1fr));
          gap: 0.3rem;
        }
        .calc-eq-chip {
          display: inline-flex;
          min-height: 2.25rem;
          align-items: center;
          justify-content: center;
          border: 2px solid var(--c-line);
          border-radius: 0.4rem;
          background: var(--c-surface);
          color: var(--c-fg);
          font-family: var(--font-mono, ui-monospace, monospace);
          font-size: 0.9rem;
          font-weight: 800;
          font-variant-numeric: tabular-nums;
          cursor: pointer;
          padding: 0;
          box-shadow: 2px 2px 0 var(--c-shadow);
          transition: transform 0.12s cubic-bezier(0.22, 1, 0.36, 1), box-shadow 0.12s, background-color 0.12s;
        }
        .calc-eq-chip:hover {
          transform: translate(-1px, -1px);
          box-shadow: 3px 3px 0 var(--c-shadow);
          background: var(--c-surface-2);
        }
        .calc-eq-chip.is-on {
          background: var(--c-accent);
          color: var(--c-on-accent);
          box-shadow: 2px 2px 0 var(--c-shadow);
        }
        .calc-eq-chip.is-on:hover {
          background: var(--c-accent-hover);
        }
        @media (prefers-reduced-motion: reduce) {
          .calc-eq-chip { transition: none; }
          .calc-eq-chip:hover { transform: none; }
        }
        .calc-readout {
          display: grid;
          align-content: start;
          gap: 0.35rem;
          padding: 1.25rem 1.15rem 1.4rem;
          border-top: 2px solid var(--c-line);
          border-radius: 0 0 0.7rem 0.7rem;
          background:
            repeating-linear-gradient(
              0deg,
              transparent,
              transparent 3px,
              color-mix(in oklab, var(--c-line) 7%, transparent) 3px,
              color-mix(in oklab, var(--c-line) 7%, transparent) 4px
            ),
            var(--c-surface-2);
        }
        @media (min-width: 52rem) {
          .calc-readout {
            border-top: 0;
            border-left: 2px solid var(--c-line);
            border-radius: 0 0 0.7rem 0;
            padding: 1.5rem;
          }
        }
        .calc-readout-label {
          margin: 0;
          font-size: 0.72rem;
          font-weight: 800;
          letter-spacing: 0.08em;
          text-transform: uppercase;
          color: var(--c-muted);
        }
        .calc-readout-big {
          margin: 0.15rem 0 0;
          font-family: var(--font-mono, ui-monospace, monospace);
          font-size: clamp(2.4rem, 6vw, 3.4rem);
          font-weight: 800;
          font-variant-numeric: tabular-nums;
          letter-spacing: -0.04em;
          line-height: 1;
        }
        .calc-readout-sub {
          margin: 0.35rem 0 0;
          color: var(--c-muted);
          font-size: 0.95rem;
          font-variant-numeric: tabular-nums;
        }
        .calc-readout-empty {
          margin: 0;
          color: var(--c-muted);
        }
        .calc-next-heading {
          margin: 1.1rem 0 0;
          font-size: 0.72rem;
          font-weight: 800;
          letter-spacing: 0.08em;
          text-transform: uppercase;
          color: var(--c-muted);
        }
        .calc-next {
          margin: 0.35rem 0 0;
          padding: 0;
          list-style: none;
          display: grid;
          gap: 0;
        }
        .calc-next-row {
          display: flex;
          justify-content: space-between;
          gap: 0.75rem;
          padding: 0.45rem 0;
          border-bottom: 2px solid var(--c-line);
          font-family: var(--font-mono, ui-monospace, monospace);
          font-size: 0.82rem;
          font-variant-numeric: tabular-nums;
        }
        .calc-next-row span:first-child { color: var(--c-muted); }
        @media (prefers-reduced-motion: reduce) {
          .calc-step,
          .calc-policy {
            transition: none;
          }
          .calc-step:hover {
            transform: none;
          }
        }
      `}</style>
    </div>
  );
}
