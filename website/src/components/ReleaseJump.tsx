import { useEffect, useId, useState } from "react";
import Select, { type SelectOption } from "./Select.tsx";

interface Props {
  label: string;
  options: SelectOption[];
}

export default function ReleaseJump({ label, options }: Props) {
  const labelId = useId();
  const triggerId = useId();
  const fromHash = () => {
    const id = typeof location !== "undefined" ? location.hash.replace(/^#/, "") : "";
    return options.some((option) => option.value === id) ? id : (options[0]?.value ?? "");
  };
  const [value, setValue] = useState(fromHash);

  useEffect(() => {
    const sync = () => {
      const id = location.hash.replace(/^#/, "");
      if (options.some((option) => option.value === id)) setValue(id);
    };
    window.addEventListener("hashchange", sync);
    sync();
    return () => window.removeEventListener("hashchange", sync);
  }, [options]);

  const go = (next: string) => {
    setValue(next);
    const target = document.getElementById(next);
    if (!target) return;
    history.replaceState(null, "", `#${next}`);
    const reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    target.scrollIntoView({ behavior: reduce ? "auto" : "smooth", block: "start" });
  };

  if (options.length === 0) return null;

  return (
    <div className="grid max-w-[22rem] gap-2.5 border-b border-line pb-6">
      <span
        id={labelId}
        className="font-sans text-[0.72rem] font-semibold tracking-[0.16em] text-muted uppercase"
      >
        {label}
      </span>
      <Select
        id={triggerId}
        labelledBy={labelId}
        value={value}
        onChange={go}
        options={options}
        className="min-h-11 w-full border border-line bg-surface px-3 py-2 font-mono text-[0.95rem] font-semibold text-fg tabular-nums"
      />
    </div>
  );
}
