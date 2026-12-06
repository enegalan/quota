import { animate, inView } from "motion";

const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)");

// Only prepare hidden states after JS and the viewport observer are available.
if (!reducedMotion.matches && "IntersectionObserver" in window) {
  // Animate standalone section copy as well as explicitly marked groups.
  document.querySelectorAll<HTMLElement>("main :is(h1, h2, h3, p)").forEach((element) => {
    if (!element.closest(".reveal") && !element.querySelector(".reveal")) {
      element.classList.add("reveal");
    }
  });
  const pending = new Set<HTMLElement>();
  const controls = new Set<{ stop: () => void }>();
  const observers: (() => void)[] = [];
  const spring = { type: "spring", visualDuration: 0.65, bounce: 0.24 } as const;

  const reveal = (element: HTMLElement) => {
    if (!pending.delete(element)) return;
    const rawDelay = getComputedStyle(element).getPropertyValue("--reveal-delay").trim();
    const delay = rawDelay.endsWith("ms") ? Math.min(Number.parseFloat(rawDelay) / 1000, 0.2) : 0;
    const animation = animate(
      element,
      { opacity: [0, 1], y: [44, 0], scale: [0.96, 1] },
      {
        ...spring,
        delay,
        onComplete: () => {
          element.style.removeProperty("opacity");
          element.style.removeProperty("transform");
          controls.delete(animation);
        },
      },
    );
    controls.add(animation);
    return () => {
      animation.stop();
      controls.delete(animation);
      if (element.contains(document.activeElement)) return;
      element.style.opacity = "0";
      element.style.transform = "translateY(44px) scale(0.96)";
      pending.add(element);
    };
  };

  document.querySelectorAll<HTMLElement>("main .reveal").forEach((element) => {
    element.style.opacity = "0";
    element.style.transform = "translateY(44px) scale(0.96)";
    pending.add(element);
    observers.push(inView(element, () => reveal(element), { amount: "some" }));
  });

  // Keyboard focus must never land in content waiting below the viewport.
  document.addEventListener("focusin", (event) => {
    let node = event.target as HTMLElement | null;
    while (node) {
      if (pending.has(node)) {
        pending.delete(node);
        node.style.removeProperty("opacity");
        node.style.removeProperty("transform");
      }
      node = node.parentElement;
    }
  });

  observers.push(
    inView(
      ".pop-wrap",
      (popover) => {
        const active: { stop: () => void }[] = [];
        popover.querySelectorAll<HTMLElement>(".pop-card").forEach((card, index) => {
          const animation = animate(
            card,
            { opacity: [0, 1], x: [index % 2 ? 35 : -35, 0] },
            { ...spring, delay: 0.12 + index * 0.13 },
          );
          controls.add(animation);
          active.push(animation);
        });
        popover.querySelectorAll<HTMLElement>(".pop-bar").forEach((bar, index) => {
          const progress = Number.parseFloat(getComputedStyle(bar).getPropertyValue("--p"));
          if (Number.isFinite(progress)) {
            const animation = animate(
              bar,
              { scaleX: [0, progress] },
              { ...spring, delay: 0.25 + index * 0.09 },
            );
            controls.add(animation);
            active.push(animation);
          }
        });
        return () =>
          active.forEach((animation) => {
            animation.stop();
            controls.delete(animation);
          });
      },
      { amount: 0.2 },
    ),
  );

  observers.push(
    inView(
      ".shape-grid",
      (grid) => {
        const active: { stop: () => void }[] = [];
        grid.querySelectorAll<HTMLElement>(".shape-bar").forEach((bar, index) => {
          const animation = animate(
            bar,
            { scaleY: [0, 1] },
            { ...spring, delay: (index % 7) * 0.055 },
          );
          controls.add(animation);
          active.push(animation);
        });
        return () =>
          active.forEach((animation) => {
            animation.stop();
            controls.delete(animation);
          });
      },
      { amount: 0.15 },
    ),
  );

  observers.push(
    inView(
      ".history-chart",
      (chart) => {
        const active: { stop: () => void }[] = [];
        chart.querySelectorAll<SVGElement>(".history-bar").forEach((bar, index) => {
          const animation = animate(bar, { scaleY: [0, 1] }, { ...spring, delay: index * 0.075 });
          controls.add(animation);
          active.push(animation);
        });
        return () =>
          active.forEach((animation) => {
            animation.stop();
            controls.delete(animation);
          });
      },
      { amount: 0.15 },
    ),
  );

  document.querySelectorAll<HTMLElement>("main .count-up").forEach((element, index) => {
    const target = Number(element.dataset.countTo);
    if (!Number.isFinite(target)) return;
    const decimals = Number.isFinite(Number(element.dataset.countDecimals))
      ? Number(element.dataset.countDecimals)
      : 2;
    const template = element.dataset.countTemplate ?? "{n}";
    const format = (value: number) => template.replace("{n}", value.toFixed(decimals));
    let played = false;
    element.textContent = format(0);
    observers.push(
      inView(
        element,
        () => {
          if (played) {
            element.textContent = format(target);
            return;
          }
          played = true;
          const animation = animate(0, target, {
            duration: 1.05,
            ease: [0.16, 1, 0.3, 1],
            delay: index * 0.08,
            onUpdate: (value) => {
              element.textContent = format(value);
            },
            onComplete: () => {
              element.textContent = format(target);
              controls.delete(animation);
            },
          });
          controls.add(animation);
          return () => {
            animation.stop();
            controls.delete(animation);
            element.textContent = format(target);
          };
        },
        { amount: 0.35 },
      ),
    );
  });

  reducedMotion.addEventListener("change", (event) => {
    if (!event.matches) return;
    observers.forEach((stop) => stop());
    controls.forEach((control) => control.stop());
    document.querySelectorAll<HTMLElement>("main .reveal").forEach((element) => {
      element.style.removeProperty("opacity");
      element.style.removeProperty("transform");
    });
    pending.clear();
    document
      .querySelectorAll<HTMLElement | SVGElement>(".pop-card, .pop-bar, .shape-bar, .history-bar")
      .forEach((element) => {
        element.style.removeProperty("opacity");
        element.style.removeProperty("transform");
      });
    document.querySelectorAll<HTMLElement>("main .count-up").forEach((element) => {
      const target = Number(element.dataset.countTo);
      if (!Number.isFinite(target)) return;
      const decimals = Number(element.dataset.countDecimals ?? "2");
      const template = element.dataset.countTemplate ?? "{n}";
      element.textContent = template.replace(
        "{n}",
        target.toFixed(Number.isFinite(decimals) ? decimals : 2),
      );
    });
  });
}
