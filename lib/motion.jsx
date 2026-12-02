'use client';
import { useEffect, useLayoutEffect, useRef } from 'react';
import gsap from 'gsap';
import { ScrollTrigger } from 'gsap/ScrollTrigger';
import Lenis from 'lenis';

if (typeof window !== 'undefined') gsap.registerPlugin(ScrollTrigger);

const useIso = typeof window !== 'undefined' ? useLayoutEffect : useEffect;
export const reduced = () => typeof matchMedia !== 'undefined' && matchMedia('(prefers-reduced-motion: reduce)').matches;

/* ---------- Lenis (smooth scroll) disinkronkan ke ticker GSAP ---------- */
let lenis = null;
export function startLenis() {
  if (reduced()) return () => {};
  lenis = new Lenis({ lerp: 0.09, smoothWheel: true });
  lenis.on('scroll', ScrollTrigger.update);
  const tick = (t) => lenis.raf(t * 1000);
  gsap.ticker.add(tick);
  gsap.ticker.lagSmoothing(0);
  return () => { gsap.ticker.remove(tick); lenis.destroy(); lenis = null; };
}
export const lenisStop = (on) => (lenis ? (on ? lenis.stop() : lenis.start()) : null);
export const toTop = () => (lenis ? lenis.scrollTo(0, { immediate: true, force: true }) : window.scrollTo(0, 0));
export const toEl = (el) => (lenis ? lenis.scrollTo(el, { offset: -90, duration: 1.3 }) : el.scrollIntoView({ behavior: 'smooth' }));

/* ---------- Judul: muncul per kata saat discroll (scrub) ----------
   words: ['paste.', 'br', ['download.', 'hl h1'], ...]   hero = judul paling atas halaman */
export function Title({ as: T = 'h2', words, hero = false, className }) {
  const ref = useRef(null);
  useIso(() => {
    if (reduced()) return;
    const ctx = gsap.context(() => {
      const ws = ref.current.querySelectorAll('.w');
      // tiap kata muncul bergantian saat judul masuk layar (hero: langsung saat halaman dibuka)
      gsap.fromTo(ws, { opacity: 0, yPercent: 80, rotate: 6 }, {
        opacity: 1, yPercent: 0, rotate: 0, duration: 0.7, ease: 'back.out(1.6)', stagger: 0.14,
        delay: hero ? 0.1 : 0,
        scrollTrigger: hero ? undefined : { trigger: ref.current, start: 'top 94%', once: true },
      });
    }, ref);
    return () => ctx.revert();
  }, [hero]);
  return (
    <T ref={ref} className={className}>
      {words.map((w, i) => {
        if (w === 'br') return <br key={i} />;
        const [t, cls] = Array.isArray(w) ? w : [w, ''];
        return <span key={i}><span className="w"><span className={cls}>{t}</span></span>{' '}</span>;
      })}
    </T>
  );
}

/* ---------- Masuk card (+ teks .sub) saat masuk viewport ---------- */
export function useReveal(root, deps) {
  useEffect(() => {
    ScrollTrigger.getAll().forEach((t) => { const e = t.trigger; if (e && e.isConnected === false) t.kill(); });
    if (reduced() || !root.current) return;
    const els = [...root.current.querySelectorAll('.card:not([data-rv]),.sub:not([data-rv])')];
    if (!els.length) return;
    els.forEach((e) => (e.dataset.rv = '1'));
    gsap.set(els, { opacity: 0, y: 70, scale: 0.93, rotate: (i) => (i % 2 ? 2 : -2) });
    ScrollTrigger.batch(els, {
      start: 'top 98%', once: true,
      onEnter: (b) => gsap.to(b, {
        opacity: 1, y: 0, scale: 1, rotate: 0, duration: 0.9, ease: 'back.out(1.5)',
        stagger: 0.12, overwrite: true, clearProps: 'opacity,transform',
      }),
    });
    ScrollTrigger.refresh();
  }, deps);
}

/* ---------- Parallax: [data-speed] (dekorasi) + video kartu developer ---------- */
export function useParallax(root, deps) {
  useEffect(() => {
    if (reduced() || !root.current) return;
    const ctx = gsap.context(() => {
      root.current.querySelectorAll('[data-speed]').forEach((el) => {
        const s = parseFloat(el.dataset.speed);
        gsap.to(el, { y: () => -s * 520, ease: 'none',
          scrollTrigger: { trigger: document.body, start: 'top top', end: 'bottom bottom', scrub: true, invalidateOnRefresh: true } });
      });
      root.current.querySelectorAll('.card.dev').forEach((card) => {
        const st = { trigger: card, start: 'top bottom', end: 'bottom top', scrub: true };
        gsap.fromTo(card.querySelector('video'), { yPercent: -9, scale: 1.2 }, { yPercent: 9, ease: 'none', scrollTrigger: st });
        gsap.fromTo(card.querySelector('.who'), { y: 26 }, { y: -26, ease: 'none', scrollTrigger: st });
      });
    }, root);
    return () => ctx.revert();
  }, deps);
}

/* ---------- Hover motion (delegasi event, hanya mouse) ---------- */
const BASE = { y: 0, scale: 1, rotate: 0, boxShadow: '5px 5px 0 #1b1b1b' };
const HOVERS = [
  ['.card:not(.dev)', { y: -7, rotate: -0.7, boxShadow: '10px 10px 0 #1b1b1b', duration: 0.35, ease: 'power3.out' }],
  ['.chip', { scale: 1.12, rotate: -3, duration: 0.45, ease: 'elastic.out(1,.5)' }],
  ['.tab', { y: -4, duration: 0.3, ease: 'power3.out' }],
  ['.logo', { rotate: -8, scale: 1.1, duration: 0.5, ease: 'elastic.out(1,.45)' }],
  ['.sl img', { scale: 1.04, rotate: 1, duration: 0.4, ease: 'power3.out' }],
];
export function useHover() {
  useEffect(() => {
    if (reduced()) return;
    const reset = (el, to) => {
      const back = {}; for (const k of Object.keys(to)) if (k in BASE) back[k] = BASE[k];
      if (!el.matches('.card')) delete back.boxShadow;
      gsap.to(el, { ...back, duration: 0.45, ease: 'power3.out', overwrite: 'auto' });
    };
    // semua selector yang cocok diproses (chip di dalam card -> keduanya bereaksi)
    const each = (e, fn) => {
      if (e.pointerType !== 'mouse') return;
      for (const [sel, to] of HOVERS) {
        const el = e.target.closest?.(sel);
        if (el && !el.contains(e.relatedTarget)) fn(el, to);
      }
    };
    const over = (e) => each(e, (el, to) => gsap.to(el, { ...to, overwrite: 'auto' }));
    const out = (e) => each(e, reset);
    const move = (e) => {
      if (e.pointerType !== 'mouse') return;
      const c = e.target.closest?.('.card.dev'); if (!c) return;
      const r = c.getBoundingClientRect();
      const x = (e.clientX - r.left) / r.width - 0.5, y = (e.clientY - r.top) / r.height - 0.5;
      gsap.to(c, { rotationY: x * 12, rotationX: -y * 12, transformPerspective: 700, duration: 0.5, ease: 'power3.out', overwrite: 'auto' });
    };
    const leave = (e) => {
      const c = e.target.closest?.('.card.dev');
      if (c && !c.contains(e.relatedTarget)) gsap.to(c, { rotationX: 0, rotationY: 0, duration: 0.7, ease: 'elastic.out(1,.5)', overwrite: 'auto' });
    };
    document.addEventListener('pointerover', over);
    document.addEventListener('pointerout', out);
    document.addEventListener('pointermove', move);
    document.addEventListener('pointerout', leave);
    return () => {
      document.removeEventListener('pointerover', over);
      document.removeEventListener('pointerout', out);
      document.removeEventListener('pointermove', move);
      document.removeEventListener('pointerout', leave);
    };
  }, []);
}
