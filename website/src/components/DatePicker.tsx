import { useEffect, useId, useRef, useState } from "react";
import { formatDate } from "../i18n/core.ts";
import type { Locale } from "../i18n/locales.ts";

interface Labels {
  choose: string;
  previousMonth: string;
  nextMonth: string;
}

interface Props {
  /** Id for the button, so an outside `<label htmlFor>` names it. */
  id: string;
  /** ISO date, `YYYY-MM-DD`. */
  value: string;
  onChange: (iso: string) => void;
  locale: Locale;
  labels: Labels;
  /** Weekday names in the locale, Monday first. */
  weekdays: string[];
  className?: string;
}

const MS_DAY = 86_400_000;
const toDate = (iso: string) => new Date(`${iso}T00:00:00Z`);
const toIso = (date: Date) => date.toISOString().slice(0, 10);
const addDays = (iso: string, days: number) =>
  toIso(new Date(toDate(iso).getTime() + days * MS_DAY));

/** Same day number in another month, clamped to the last day when it does not exist. */
function addMonths(iso: string, months: number): string {
  const date = toDate(iso);
  const target = new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth() + months, 1));
  const last = new Date(
    Date.UTC(target.getUTCFullYear(), target.getUTCMonth() + 1, 0),
  ).getUTCDate();
  target.setUTCDate(Math.min(date.getUTCDate(), last));
  return toIso(target);
}

const firstOfMonth = (iso: string) => `${iso.slice(0, 7)}-01`;

const todayIso = () => {
  const now = new Date();
  return `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, "0")}-${String(now.getDate()).padStart(2, "0")}`;
};

/**
 * A date is chosen from a calendar, never typed. Keyboard: arrows move by a day or a week,
 * PageUp/PageDown by a month, Enter or Space chooses, Escape closes.
 */
export default function DatePicker({
  id,
  value,
  onChange,
  locale,
  labels,
  weekdays,
  className,
}: Props) {
  const [open, setOpen] = useState(false);
  const [focusDate, setFocusDate] = useState(value);
  const root = useRef<HTMLDivElement>(null);
  const trigger = useRef<HTMLButtonElement>(null);
  const grid = useRef<HTMLDivElement>(null);
  const popoverId = useId();
  const focusAfterRender = useRef(false);

  const monthName = new Intl.DateTimeFormat(locale, {
    month: "long",
    year: "numeric",
    timeZone: "UTC",
  });
  const fullDate = new Intl.DateTimeFormat(locale, { dateStyle: "full", timeZone: "UTC" });

  // Close on a click outside, and on Escape.
  useEffect(() => {
    if (!open) return;
    const onPointerDown = (event: PointerEvent) => {
      if (!root.current?.contains(event.target as Node)) setOpen(false);
    };
    document.addEventListener("pointerdown", onPointerDown);
    return () => document.removeEventListener("pointerdown", onPointerDown);
  }, [open]);

  // Move real focus to the focused day after the grid has rendered.
  useEffect(() => {
    if (!open || !focusAfterRender.current) return;
    focusAfterRender.current = false;
    grid.current?.querySelector<HTMLButtonElement>(`[data-date="${focusDate}"]`)?.focus();
  });

  const openCalendar = () => {
    setFocusDate(value);
    focusAfterRender.current = true;
    setOpen(true);
  };

  const close = (returnFocus: boolean) => {
    setOpen(false);
    if (returnFocus) trigger.current?.focus();
  };

  const move = (next: string) => {
    focusAfterRender.current = true;
    setFocusDate(next);
  };

  const onKeyDown = (event: React.KeyboardEvent) => {
    if (event.key === "Escape") {
      event.preventDefault();
      close(true);
      return;
    }
    const steps: Record<string, string> = {
      ArrowLeft: addDays(focusDate, -1),
      ArrowRight: addDays(focusDate, 1),
      ArrowUp: addDays(focusDate, -7),
      ArrowDown: addDays(focusDate, 7),
      PageUp: addMonths(focusDate, -1),
      PageDown: addMonths(focusDate, 1),
    };
    const next = steps[event.key];
    if (next && (event.target as HTMLElement).dataset.date) {
      event.preventDefault();
      move(next);
    }
  };

  const viewStart = firstOfMonth(focusDate);
  const offset = (toDate(viewStart).getUTCDay() + 6) % 7; // Monday first
  const daysInMonth = new Date(
    Date.UTC(toDate(viewStart).getUTCFullYear(), toDate(viewStart).getUTCMonth() + 1, 0),
  ).getUTCDate();
  const cells: (string | null)[] = [
    ...Array<null>(offset).fill(null),
    ...Array.from({ length: daysInMonth }, (_, i) => addDays(viewStart, i)),
  ];
  while (cells.length % 7 !== 0) cells.push(null);
  const today = todayIso();

  const nav =
    "inline-flex size-11 cursor-pointer items-center justify-center rounded-lg border border-line bg-surface text-fg hover:bg-accent/15 hover:text-accent";

  return (
    <div
      ref={root}
      className="relative"
      onKeyDown={onKeyDown}
      onBlur={(event) => {
        const next = event.relatedTarget as Node | null;
        if (open && next && !root.current?.contains(next)) setOpen(false);
      }}
    >
      <button
        ref={trigger}
        id={id}
        type="button"
        className={`${className ?? ""} flex cursor-pointer items-center justify-between gap-3 text-left`}
        aria-haspopup="dialog"
        aria-expanded={open}
        aria-controls={open ? popoverId : undefined}
        onClick={() => (open ? close(false) : openCalendar())}
      >
        <span className="tabular-nums">{formatDate(value)}</span>
        <svg
          aria-hidden="true"
          viewBox="0 0 24 24"
          className="size-5 shrink-0"
          fill="none"
          stroke="currentColor"
          strokeWidth="2"
          strokeLinecap="round"
          strokeLinejoin="round"
        >
          <rect
            x="3.5"
            y="5"
            width="17"
            height="15.5"
            rx="2"
          />
          <path d="M3.5 10h17M8 3v4M16 3v4" />
        </svg>
      </button>

      {open && (
        <div
          id={popoverId}
          role="dialog"
          aria-label={labels.choose}
          className="absolute left-0 z-30 mt-2 w-[min(21rem,calc(100vw-3rem))] rounded-xl border border-line bg-surface p-3 text-fg shadow-[0_16px_40px_-16px_var(--c-glow)]"
        >
          <div className="flex items-center justify-between gap-2">
            <button
              type="button"
              className={nav}
              aria-label={labels.previousMonth}
              onClick={() => setFocusDate(addMonths(focusDate, -1))}
            >
              <svg
                aria-hidden="true"
                viewBox="0 0 24 24"
                className="size-5"
                fill="none"
                stroke="currentColor"
                strokeWidth="2.5"
                strokeLinecap="round"
                strokeLinejoin="round"
              >
                <path d="M14.5 6l-6 6 6 6" />
              </svg>
            </button>
            <p
              className="text-base font-semibold capitalize"
              aria-live="polite"
            >
              {monthName.format(toDate(viewStart))}
            </p>
            <button
              type="button"
              className={nav}
              aria-label={labels.nextMonth}
              onClick={() => setFocusDate(addMonths(focusDate, 1))}
            >
              <svg
                aria-hidden="true"
                viewBox="0 0 24 24"
                className="size-5"
                fill="none"
                stroke="currentColor"
                strokeWidth="2.5"
                strokeLinecap="round"
                strokeLinejoin="round"
              >
                <path d="M9.5 6l6 6-6 6" />
              </svg>
            </button>
          </div>

          <div
            ref={grid}
            className="mt-3 grid grid-cols-7 gap-1 text-center"
          >
            {weekdays.map((name) => (
              <span
                key={name}
                className="pb-1 text-xs font-semibold text-muted"
              >
                {name}
              </span>
            ))}
            {cells.map((iso, index) =>
              iso === null ? (
                <span key={`blank-${index}`} />
              ) : (
                <button
                  key={iso}
                  type="button"
                  data-date={iso}
                  tabIndex={iso === focusDate ? 0 : -1}
                  aria-label={fullDate.format(toDate(iso))}
                  aria-pressed={iso === value}
                  aria-current={iso === today ? "date" : undefined}
                  className={`h-10 cursor-pointer rounded-lg border text-sm font-semibold tabular-nums ${
                    iso === value
                      ? "border-line bg-accent text-on-accent"
                      : iso === today
                        ? "border-line bg-surface-2 hover:bg-accent/15 hover:text-accent"
                        : "border-transparent hover:bg-accent/15 hover:text-accent"
                  }`}
                  onClick={() => {
                    onChange(iso);
                    close(true);
                  }}
                >
                  {Number(iso.slice(8))}
                </button>
              ),
            )}
          </div>
        </div>
      )}
    </div>
  );
}
