// "Decoding" effect for small mono labels: characters resolve left to right.
const GLYPHS = '01<>/#*+=%$&ABCDEFGHJKLMNPQRSTUVWXYZ';

export function scramble(el: HTMLElement, duration = 900): void {
  const final = el.dataset.text ?? el.textContent ?? '';
  el.dataset.text = final;
  const start = performance.now();
  const step = (now: number) => {
    const p = Math.min(1, (now - start) / duration);
    const solved = Math.floor(p * final.length);
    let out = final.slice(0, solved);
    for (let i = solved; i < final.length; i++) {
      out += final[i] === ' ' ? ' ' : GLYPHS[(Math.random() * GLYPHS.length) | 0];
    }
    el.textContent = out;
    if (p < 1) requestAnimationFrame(step);
  };
  requestAnimationFrame(step);
}

export function initScramble(selector = '.eyebrow'): void {
  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
  const io = new IntersectionObserver(
    (entries) => {
      for (const e of entries) {
        if (!e.isIntersecting) continue;
        scramble(e.target as HTMLElement);
        io.unobserve(e.target);
      }
    },
    { threshold: 0.6 },
  );
  document.querySelectorAll<HTMLElement>(selector).forEach((el) => io.observe(el));
}
