/**
 * "Sand orb": thousands of multicolour grains that keep their colour and flow
 * between three formations, the three things Quota does:
 *   1. read    — a breathing sphere (reading usage from your providers)
 *   2. pace    — a spiral galaxy with differential rotation (spreading it over the days)
 *   3. answer  — today's allowance, written in sand
 * Grains travel with a per-grain delay and a swirl, so every transition pours
 * like sand. The cursor scatters them; a click blows them apart.
 */

export type OrbPhase = 'read' | 'pace' | 'answer';

interface Options {
  /** Text the grains spell in the "answer" phase. */
  answer: string;
  onPhase?: (phase: OrbPhase) => void;
}

const PALETTE: [number, number, number][] = [
  [74, 163, 223],
  [100, 148, 238],
  [139, 140, 240],
  [181, 123, 224],
  [210, 135, 215],
  [227, 154, 208],
  [235, 160, 170],
  [239, 169, 122],
];
const COLOR_STEPS = 24;
const DEPTH_STEPS = 3;

const PHASES: OrbPhase[] = ['read', 'pace', 'answer'];
const HOLD_MS = 5200;
const MORPH_MS = 2600;

function lerp(a: number, b: number, t: number): number {
  return a + (b - a) * t;
}
function ease(t: number): number {
  return t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
}
function colorAt(t: number): [number, number, number] {
  const x = Math.max(0, Math.min(0.9999, t)) * (PALETTE.length - 1);
  const i = Math.floor(x);
  const f = x - i;
  const a = PALETTE[i];
  const b = PALETTE[i + 1];
  return [lerp(a[0], b[0], f), lerp(a[1], b[1], f), lerp(a[2], b[2], f)];
}

/** Samples the outline of `text` into normalised points (x in about [-1, 1]). */
function sampleText(text: string, colorIdx: Uint8Array): Float32Array {
  const count = colorIdx.length;
  const w = 720;
  const h = 300;
  const c = document.createElement('canvas');
  c.width = w;
  c.height = h;
  const g = c.getContext('2d', { willReadFrequently: true })!;
  g.fillStyle = '#fff';
  g.textAlign = 'center';
  g.textBaseline = 'middle';
  let size = 240;
  g.font = `700 ${size}px "Inter Variable", system-ui, sans-serif`;
  while (g.measureText(text).width > w * 0.92 && size > 40) {
    size -= 8;
    g.font = `700 ${size}px "Inter Variable", system-ui, sans-serif`;
  }
  g.fillText(text, w / 2, h / 2 + size * 0.04);
  const data = g.getImageData(0, 0, w, h).data;
  const pts: number[] = [];
  for (let y = 0; y < h; y += 3) {
    for (let x = 0; x < w; x += 3) {
      if (data[(y * w + x) * 4 + 3] > 140) pts.push(x, y);
    }
  }
  // Sort by x so a grain's colour decides where along the text it lands:
  // the number reads as one left-to-right sand gradient.
  const n = pts.length / 2;
  const order = Array.from({ length: n }, (_, k) => k).sort((p, q) => pts[p * 2] - pts[q * 2]);
  const out = new Float32Array(count * 2);
  for (let i = 0; i < count; i++) {
    const u = (colorIdx[i] + Math.random()) / COLOR_STEPS;
    const k = n ? order[Math.min(n - 1, Math.floor(u * n))] : 0;
    out[i * 2] = ((pts[k * 2] ?? w / 2) - w / 2) / (w / 2) * 1.25 + (Math.random() - 0.5) * 0.012;
    out[i * 2 + 1] = ((pts[k * 2 + 1] ?? h / 2) - h / 2) / (w / 2) * 1.25 + (Math.random() - 0.5) * 0.012;
  }
  return out;
}

export function mountSandOrb(canvas: HTMLCanvasElement, opts: Options): () => void {
  const ctx = canvas.getContext('2d');
  if (!ctx) throw new Error('2D canvas unavailable');
  const reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  const small = window.innerWidth < 768;
  const N = small ? 2200 : 4200;

  // Formations (3D, unit radius)
  const sphere = new Float32Array(N * 3);
  const galaxy = new Float32Array(N * 4); // r, theta, y, speed
  let text: Float32Array = new Float32Array(N * 2);
  // Per-grain state
  const px = new Float32Array(N);
  const py = new Float32Array(N);
  const vx = new Float32Array(N);
  const vy = new Float32Array(N);
  const depth = new Float32Array(N);
  const delay = new Float32Array(N);
  const swirl = new Float32Array(N * 2);
  const colorIdx = new Uint8Array(N);

  const golden = Math.PI * (3 - Math.sqrt(5));
  for (let i = 0; i < N; i++) {
    // Fibonacci sphere
    const y = 1 - (i / (N - 1)) * 2;
    const r = Math.sqrt(1 - y * y);
    const th = golden * i;
    // Shell with some thickness, plus ~28% of grains filling the core.
    const shell = Math.random() < 0.28 ? Math.cbrt(Math.random()) * 0.92 : 0.94 + Math.random() * 0.1;
    const jx = (Math.random() - 0.5) * 0.035;
    const jz = (Math.random() - 0.5) * 0.035;
    sphere[i * 3] = (Math.cos(th) * r + jx) * shell;
    sphere[i * 3 + 1] = (y + (Math.random() - 0.5) * 0.03) * shell;
    sphere[i * 3 + 2] = (Math.sin(th) * r + jz) * shell;

    // Colour bands follow latitude with a wave, like the logo's sand
    const band = (y + 1) / 2 + 0.12 * Math.sin(th * 0.9) + (Math.random() - 0.5) * 0.08;
    colorIdx[i] = Math.max(0, Math.min(COLOR_STEPS - 1, Math.round(band * (COLOR_STEPS - 1))));

    // Galaxy: 3 arms, denser core
    // Warm core, cool rim: radius follows the grain's colour.
    const gr = Math.pow(Math.min(1, Math.max(0, 1 - colorIdx[i] / COLOR_STEPS + (Math.random() - 0.5) * 0.35)), 0.8) * 1.25 + 0.04;
    const arm = (i % 3) * ((Math.PI * 2) / 3);
    galaxy[i * 4] = gr;
    galaxy[i * 4 + 1] = arm + gr * 3.2 + (Math.random() - 0.5) * (0.5 / (gr + 0.3));
    galaxy[i * 4 + 2] = (Math.random() - 0.5) * 0.12 * (1.3 - gr);
    galaxy[i * 4 + 3] = 0.35 / (gr + 0.35);

    delay[i] = Math.random();
    const a = Math.random() * Math.PI * 2;
    const m = 0.25 + Math.random() * 0.55;
    swirl[i * 2] = Math.cos(a) * m;
    swirl[i * 2 + 1] = Math.sin(a) * m;

  }

  const fillStyles: string[] = [];
  for (let c = 0; c < COLOR_STEPS; c++) {
    const [r, g, b] = colorAt(c / (COLOR_STEPS - 1));
    fillStyles.push(`rgb(${r | 0},${g | 0},${b | 0})`);
  }
  const buckets: number[][] = Array.from({ length: COLOR_STEPS * DEPTH_STEPS }, () => []);

  // Text is sampled once fonts are ready so the shape uses Inter.
  const buildText = () => {
    text = sampleText(opts.answer, colorIdx);
  };
  buildText();
  document.fonts?.ready.then(buildText).catch(() => {});

  // ---- sizing --------------------------------------------------------------
  let W = 0;
  let H = 0;
  let dpr = 1;
  let R = 100;
  const resize = () => {
    dpr = Math.min(window.devicePixelRatio || 1, 2);
    const rect = canvas.getBoundingClientRect();
    W = Math.max(1, Math.round(rect.width * dpr));
    H = Math.max(1, Math.round(rect.height * dpr));
    canvas.width = W;
    canvas.height = H;
    R = Math.min(W, H) * 0.34;
  };
  resize();

  // ---- formations to world space -----------------------------------------------
  function formation(phase: OrbPhase, i: number, t: number, out: Float32Array): void {
    if (phase === 'read') {
      const x = sphere[i * 3];
      const y = sphere[i * 3 + 1];
      const z = sphere[i * 3 + 2];
      const wob = 1 + 0.07 * Math.sin(y * 5 + t * 1.6) * Math.cos(x * 4 - t * 1.1);
      const ry = t * 0.32;
      const cy = Math.cos(ry);
      const sy = Math.sin(ry);
      const rx = x * cy - z * sy;
      const rz = x * sy + z * cy;
      const tilt = 0.38;
      const ct = Math.cos(tilt);
      const st = Math.sin(tilt);
      out[0] = rx * wob;
      out[1] = (y * ct - rz * st) * wob;
      out[2] = (y * st + rz * ct) * wob;
    } else if (phase === 'pace') {
      const r = galaxy[i * 4];
      const th = galaxy[i * 4 + 1] + t * galaxy[i * 4 + 3];
      const x = Math.cos(th) * r;
      const z = Math.sin(th) * r;
      const y = galaxy[i * 4 + 2];
      const tilt = 1.05;
      const ct = Math.cos(tilt);
      const st = Math.sin(tilt);
      out[0] = x;
      out[1] = y * ct - z * st;
      out[2] = y * st + z * ct;
    } else {
      const x = text[i * 2];
      const y = text[i * 2 + 1];
      const ry = Math.sin(t * 0.6) * 0.22;
      out[0] = x * Math.cos(ry);
      out[1] = y + Math.sin(t * 1.4 + x * 3) * 0.012;
      out[2] = x * Math.sin(ry);
    }
  }

  // ---- state machine -------------------------------------------------------
  let phaseIndex = 0;
  let phaseStart = performance.now();
  let lastPhase: OrbPhase | null = null;
  const timeline = (now: number): { from: OrbPhase; to: OrbPhase; k: number } => {
    let elapsed = now - phaseStart;
    while (elapsed > HOLD_MS + MORPH_MS) {
      phaseStart += HOLD_MS + MORPH_MS;
      phaseIndex = (phaseIndex + 1) % PHASES.length;
      elapsed = now - phaseStart;
    }
    const from = PHASES[phaseIndex];
    const to = PHASES[(phaseIndex + 1) % PHASES.length];
    const k = elapsed < HOLD_MS ? 0 : (elapsed - HOLD_MS) / MORPH_MS;
    const shown = k > 0.5 ? to : from;
    if (shown !== lastPhase) {
      lastPhase = shown;
      opts.onPhase?.(shown);
    }
    return { from, to, k };
  };

  // ---- pointer ----------------------------------------------------------------
  const pointer = { x: -1e9, y: -1e9 };
  const onMove = (e: PointerEvent) => {
    const r = canvas.getBoundingClientRect();
    pointer.x = (e.clientX - r.left) * dpr;
    pointer.y = (e.clientY - r.top) * dpr;
  };
  const onLeave = () => {
    pointer.x = pointer.y = -1e9;
  };
  const onDown = () => {
    const cx = W / 2;
    const cy = H / 2;
    for (let i = 0; i < N; i++) {
      const dx = px[i] - cx;
      const dy = py[i] - cy;
      const d = Math.hypot(dx, dy) || 1;
      const f = (18 + Math.random() * 30) * dpr;
      vx[i] += (dx / d) * f;
      vy[i] += (dy / d) * f;
    }
  };

  // ---- frame ------------------------------------------------------------------------
  const a = new Float32Array(3);
  const b = new Float32Array(3);
  let started = false;

  function frame(now: number, physics: boolean): void {
    const t = now / 1000;
    const { from, to, k } = timeline(now);
    const cx = W / 2;
    const cy = H / 2;
    const f = 2.8;
    const repel = 110 * dpr;

    for (const bucket of buckets) bucket.length = 0;

    for (let i = 0; i < N; i++) {
      formation(from, i, t, a);
      let x = a[0];
      let y = a[1];
      let z = a[2];
      if (k > 0) {
        formation(to, i, t, b);
        const p = ease(Math.max(0, Math.min(1, (k - delay[i] * 0.45) / 0.55)));
        const s = Math.sin(p * Math.PI);
        x = lerp(a[0], b[0], p) + swirl[i * 2] * s;
        y = lerp(a[1], b[1], p) + swirl[i * 2 + 1] * s;
        z = lerp(a[2], b[2], p);
      }
      const scale = (R * f) / (f + z);
      const tx = cx + x * scale;
      const ty = cy + y * scale;
      depth[i] = z;

      if (!started || !physics) {
        px[i] = tx;
        py[i] = ty;
      } else {
        vx[i] += (tx - px[i]) * 0.075;
        vy[i] += (ty - py[i]) * 0.075;
        const dx = px[i] - pointer.x;
        const dy = py[i] - pointer.y;
        const d2 = dx * dx + dy * dy;
        if (d2 < repel * repel) {
          const d = Math.sqrt(d2) || 1;
          const force = (1 - d / repel) * 7 * dpr;
          vx[i] += (dx / d) * force + (Math.random() - 0.5) * dpr;
          vy[i] += (dy / d) * force + (Math.random() - 0.5) * dpr;
        }
        vx[i] *= 0.8;
        vy[i] *= 0.8;
        px[i] += vx[i];
        py[i] += vy[i];
      }
      const dl = z < -0.35 ? 2 : z < 0.35 ? 1 : 0;
      buckets[dl * COLOR_STEPS + colorIdx[i]].push(i);
    }
    started = true;

    ctx!.clearRect(0, 0, W, H);
    ctx!.globalCompositeOperation = 'lighter';
    const base = 1.55 * dpr;
    for (let dl = DEPTH_STEPS - 1; dl >= 0; dl--) {
      const size = base * (dl === 2 ? 1.25 : dl === 1 ? 1 : 0.8);
      ctx!.globalAlpha = dl === 2 ? 1 : dl === 1 ? 0.78 : 0.42;
      for (let c = 0; c < COLOR_STEPS; c++) {
        const list = buckets[dl * COLOR_STEPS + c];
        if (!list.length) continue;
        ctx!.fillStyle = fillStyles[c];
        ctx!.beginPath();
        for (const i of list) ctx!.rect(px[i] - size / 2, py[i] - size / 2, size, size);
        ctx!.fill();
      }
    }
    // A few bright "sparks" for life
    ctx!.globalAlpha = 1;
    ctx!.fillStyle = '#fff';
    for (let s = 0; s < 14; s++) {
      const i = ((now / 90) | 0) * 131 + s * 977;
      const j = i % N;
      if (depth[j] > 0.2) ctx!.fillRect(px[j] - dpr, py[j] - dpr, 2 * dpr, 2 * dpr);
    }
    ctx!.globalCompositeOperation = 'source-over';
  }

  // ---- loop ------------------------------------------------------------------------
  let raf = 0;
  let running = false;
  const tick = (now: number) => {
    if (!running) return;
    frame(now, true);
    raf = requestAnimationFrame(tick);
  };
  const start = () => {
    if (running || reduce) return;
    running = true;
    raf = requestAnimationFrame(tick);
  };
  const stop = () => {
    running = false;
    cancelAnimationFrame(raf);
  };

  const io = new IntersectionObserver(([e]) => (e.isIntersecting ? start() : stop()));
  io.observe(canvas);
  const onVis = () => (document.hidden ? stop() : start());
  document.addEventListener('visibilitychange', onVis);
  const onResize = () => {
    resize();
    if (!running) frame(performance.now(), false);
  };
  window.addEventListener('resize', onResize);
  canvas.addEventListener('pointermove', onMove);
  canvas.addEventListener('pointerleave', onLeave);
  canvas.addEventListener('pointerdown', onDown);

  frame(performance.now(), false);

  return () => {
    stop();
    io.disconnect();
    document.removeEventListener('visibilitychange', onVis);
    window.removeEventListener('resize', onResize);
    canvas.removeEventListener('pointermove', onMove);
    canvas.removeEventListener('pointerleave', onLeave);
    canvas.removeEventListener('pointerdown', onDown);
  };
}
