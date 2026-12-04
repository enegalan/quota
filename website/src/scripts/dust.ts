// Fine multicolour sand drifting down behind the whole page.
// Cheap: a few hundred grains on one fixed canvas, paused when the tab is hidden.

const COLORS = ['#4aa3df', '#8b8cf0', '#b57be0', '#e39ad0', '#efa97a'];

export function mountDust(canvas: HTMLCanvasElement): void {
  const ctx = canvas.getContext('2d');
  if (!ctx) return;
  const reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  let W = 0;
  let H = 0;
  let dpr = 1;
  interface Grain {
    x: number;
    y: number;
    s: number;
    v: number;
    ph: number;
    c: string;
    a: number;
  }
  let grains: Grain[] = [];

  const make = (y?: number): Grain => ({
    x: Math.random() * W,
    y: y ?? Math.random() * H,
    s: (0.5 + Math.random() * 1.3) * dpr,
    v: (0.08 + Math.random() * 0.3) * dpr,
    ph: Math.random() * Math.PI * 2,
    c: COLORS[(Math.random() * COLORS.length) | 0],
    a: 0.15 + Math.random() * 0.5,
  });

  const resize = () => {
    dpr = Math.min(window.devicePixelRatio || 1, 2);
    W = canvas.width = Math.round(window.innerWidth * dpr);
    H = canvas.height = Math.round(window.innerHeight * dpr);
    const count = Math.round(Math.min(320, (window.innerWidth * window.innerHeight) / 5200));
    grains = Array.from({ length: count }, () => make());
  };
  resize();
  window.addEventListener('resize', resize);

  let scrollV = 0;
  let lastY = window.scrollY;
  window.addEventListener(
    'scroll',
    () => {
      scrollV += (window.scrollY - lastY) * 0.04;
      lastY = window.scrollY;
    },
    { passive: true },
  );

  const draw = (t: number) => {
    ctx.clearRect(0, 0, W, H);
    for (const g of grains) {
      g.y += g.v - scrollV * dpr * g.v * 3;
      g.x += Math.sin(t / 2400 + g.ph) * 0.15 * dpr;
      if (g.y > H + 4) Object.assign(g, make(-4));
      if (g.y < -6) Object.assign(g, make(H + 4));
      ctx.globalAlpha = g.a * (0.6 + 0.4 * Math.sin(t / 700 + g.ph * 3));
      ctx.fillStyle = g.c;
      ctx.fillRect(g.x, g.y, g.s, g.s);
    }
    scrollV *= 0.9;
  };

  if (reduce) {
    draw(0);
    return;
  }
  let raf = 0;
  const loop = (t: number) => {
    draw(t);
    raf = requestAnimationFrame(loop);
  };
  raf = requestAnimationFrame(loop);
  document.addEventListener('visibilitychange', () => {
    cancelAnimationFrame(raf);
    if (!document.hidden) raf = requestAnimationFrame(loop);
  });
}
