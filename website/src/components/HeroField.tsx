import { useEffect, useRef } from "react";

/**
 * Animated noise field behind the home hero.
 * Port of https://codepen.io/mukie/pen/abZmoeL (“Noise Animation” by mukie).
 */
export default function HeroField() {
  const canvasRef = useRef<HTMLCanvasElement>(null);

  useEffect(() => {
    const canvas = canvasRef.current;
    const wrap = canvas?.parentElement;
    const host = canvas?.closest(".hero") as HTMLElement | null;
    if (!canvas || !wrap || !host) return;
    const ctx = canvas.getContext("2d", { alpha: false });
    if (!ctx) return;

    const reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    let width = 0;
    let height = 0;
    let raf = 0;
    let running = false;

    const resize = () => {
      width = Math.max(host.clientWidth, wrap.clientWidth);
      height = Math.max(host.clientHeight, wrap.clientHeight);
      if (width < 2 || height < 2) return;
      // 1:1 CSS pixels — matches the CodePen density better than a DPR buffer.
      canvas.width = Math.floor(width);
      canvas.height = Math.floor(height);
      canvas.style.width = "100%";
      canvas.style.height = "100%";
      ctx.setTransform(1, 0, 0, 1, 0, 0);
    };

    const paint = () => {
      if (width < 2 || height < 2) return;
      ctx.fillStyle = "rgb(150, 150, 150)";
      ctx.fillRect(0, 0, width, height);
      ctx.fillStyle = "#fff";
      for (let i = 0; i < 14_000; i++) {
        ctx.fillRect(Math.random() * width, Math.random() * height, 2, 2);
      }
    };

    const tick = () => {
      paint();
      if (!running) return;
      if (!reduced) raf = window.requestAnimationFrame(tick);
    };

    const start = () => {
      resize();
      if (width < 2 || height < 2) return;
      if (!running) {
        running = true;
        if (reduced) paint();
        else raf = window.requestAnimationFrame(tick);
      } else if (reduced) {
        paint();
      }
    };

    start();
    const ro = new ResizeObserver(start);
    ro.observe(host);

    return () => {
      running = false;
      window.cancelAnimationFrame(raf);
      ro.disconnect();
    };
  }, []);

  return (
    <div className="hero-field-wrap" aria-hidden="true">
      <canvas ref={canvasRef} className="hero-field" />
      <div className="hero-noise-mask" />
    </div>
  );
}
