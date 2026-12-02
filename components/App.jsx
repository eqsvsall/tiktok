'use client';
import { useEffect, useRef, useState } from 'react';
import { store, fput, fget, fdel, fclr } from '../lib/db';
import { Title, startLenis, lenisStop, toTop, toEl, useReveal, useParallax, useHover } from '../lib/motion';

/* ============ PENGATURAN ============ */
const API_URL = '/api/tiktok'; // GET ?url=
const DL_URL = '/api/dl'; // proxy download
const MAX_HISTORY = 40;
/* ===================================== */

const KH = 'tikdl_history_v1', KS = 'tikdl_settings_v1';
const PAGES = ['home', 'history', 'settings'];
const KIND = { mp4: ['mp4', 'l'], mp4wm: ['mp4 wm', 'y'], mp3: ['mp3', 'c'], img: ['foto', 'p'] };
const EXT = { mp4: 'mp4', mp4wm: 'mp4', mp3: 'mp3', img: 'jpg' };
const MIME = { mp4: 'video/mp4', mp4wm: 'video/mp4', mp3: 'audio/mpeg', img: 'image/jpeg' };

const safe = (s) => String(s || 'tiktok').replace(/[^\w]+/g, '_').replace(/^_+|_+$/g, '').slice(0, 30) || 'tiktok';
const fmtSize = (b) => (b > 1048576 ? (b / 1048576).toFixed(1) + ' MB' : Math.max(1, Math.round(b / 1024)) + ' KB');
const extract = (t) => (String(t).match(/https?:\/\/[^\s]+/) || [''])[0];

/* tombol sakuga (web component) */
const Sk = ({ cls, off, children, ...p }) => (
  <sakuga-button class={cls} disabled={off ? '' : undefined} {...p}>{children}</sakuga-button>
);

async function pull(u, onp) {
  const r = await fetch(u);
  if (!r.ok) throw new Error('HTTP ' + r.status);
  const len = +r.headers.get('content-length') || 0;
  let blob;
  if (r.body && len && onp) {
    const rd = r.body.getReader(), ch = [];
    let got = 0;
    for (;;) { const { done, value } = await rd.read(); if (done) break; ch.push(value); got += value.length; onp(got / len); }
    blob = new Blob(ch, { type: r.headers.get('content-type') || '' });
  } else blob = await r.blob();
  if (blob.size < 3000 && /text|json|html/.test(blob.type)) throw new Error('Bukan file media');
  return blob;
}
function saveBlob(blob, name) {
  const u = URL.createObjectURL(blob), a = document.createElement('a');
  a.href = u; a.download = name; document.body.appendChild(a); a.click(); a.remove();
  setTimeout(() => URL.revokeObjectURL(u), 15000);
}

export default function App() {
  const root = useRef(null);
  const toastRef = useRef(null);
  const wRef = useRef(null), pRef = useRef(null), hideP = useRef();

  const [page, setPage] = useState('home');
  const [menu, setMenu] = useState(false);
  const [H, setH] = useState([]);
  const [S, setS] = useState({ autosave: true, proxy: true });
  const Hr = useRef([]), Sr = useRef(S), cur = useRef(null);
  const [res, setRes] = useState(null);
  const [st, setSt] = useState(null); // {t:'err'|'ld', a, b}
  const [url, setUrl] = useState('');
  const [loading, setLoading] = useState(false);
  const [md, setMd] = useState(null);
  const [media, setMedia] = useState({});
  const [info, setInfo] = useState('memuat info penyimpanan…');

  const toast = (m) => toastRef.current?.show?.(m);
  const setHist = (v) => { Hr.current = v; setH(v); store.set(KH, v); };
  const setSet = (v) => { Sr.current = v; setS(v); store.set(KS, v); };

  /* ---- motion ---- */
  useEffect(() => startLenis(), []);
  useHover();
  useReveal(root, [page, res, st, H.length, media]);
  useParallax(root, [page]);

  /* ---- load storage + router ---- */
  useEffect(() => {
    const h = store.get(KH, []); Hr.current = h; setH(h);
    const s = Object.assign({ autosave: true, proxy: true }, store.get(KS, {})); Sr.current = s; setS(s);
    const f = () => { const p = location.hash.replace('#/', '') || 'home'; setPage(PAGES.includes(p) ? p : 'home'); };
    f(); addEventListener('hashchange', f);
    const close = (e) => { if (!e.target.closest('#menu') && !e.target.closest('#hb')) setMenu(false); };
    document.addEventListener('click', close);
    return () => { removeEventListener('hashchange', f); document.removeEventListener('click', close); };
  }, []);
  useEffect(() => { toTop(); setMenu(false); }, [page]);
  useEffect(() => { lenisStop(!!md); }, [md]);
  const go = (p) => { location.hash = '#/' + p; };

  /* ---- modal konfirmasi ---- */
  const ask = (msg, yes = 'Ya, hapus') => new Promise((r) => setMd({ msg, yes, r }));
  const answer = (v) => { md.r(v); setMd(null); };

  /* ---- Home: ambil info ---- */
  async function fetchInfo() {
    const link = extract(url.trim());
    setRes(null);
    if (!link) return setSt({ t: 'err', a: 'Link kosong', b: 'Tempel link TikTok dulu ya.' });
    if (!/tiktok\.com/i.test(link)) return setSt({ t: 'err', a: 'Link tidak valid', b: 'Link harus dari TikTok (tiktok.com / vt.tiktok.com).' });
    setUrl(link); setLoading(true); setSt({ t: 'ld' });
    try {
      const r = await fetch(`${API_URL}?url=${encodeURIComponent(link)}`);
      const d = await r.json().catch(() => ({}));
      if (!r.ok || d.error) throw new Error(d.details || d.error || 'Server tidak merespons (' + r.status + ')');
      cur.current = { ...d, src: link }; setSt(null); setRes(cur.current);
    } catch (e) {
      setSt({ t: 'err', a: 'Gagal mengambil video', b: e.message + ' — cek link-nya atau coba lagi.' });
    } finally { setLoading(false); }
  }
  useEffect(() => { if (res) setTimeout(() => { const el = document.getElementById('result'); el && toEl(el); }, 80); }, [res]);

  const paste = async () => {
    try {
      const t = await navigator.clipboard.readText();
      if (!t) return toast('Clipboard kosong');
      setUrl(extract(t) || t);
      if (/tiktok\.com/i.test(t)) setTimeout(() => document.getElementById('go')?.click(), 0);
    } catch { toast('Izin clipboard ditolak'); document.getElementById('url')?.focus(); }
  };

  /* ---- Download ---- */
  function busy(b, on, ok) {
    if (!b) return;
    b.disabled = on;
    const w = wRef.current, p = pRef.current;
    if (!w || !p) return;
    clearTimeout(hideP.current);
    if (on) { w.hidden = false; p.reset && p.reset(); }
    else { if (ok && p.set) p.set(1); hideP.current = setTimeout(() => { w.hidden = true; p.reset && p.reset(); }, ok ? 2600 : 0); }
  }
  const prog = (b, p) => { const e = pRef.current; if (b && e && e.set) e.set(p); };

  async function addHistory(kind, blob, remote) {
    const c = cur.current;
    const id = Date.now().toString(36) + Math.random().toString(36).slice(2, 6);
    const it = { id, kind, user: c.username || '', src: c.src, duration: c.duration, ts: Date.now(), size: blob ? blob.size : 0, blob: false, remote: remote || null };
    if (blob) { try { await fput(id, blob); it.blob = true; } catch { toast('Penyimpanan browser penuh'); return; } }
    let L = Hr.current;
    if (kind !== 'img') {
      for (const o of L.filter((x) => x.src === it.src && x.kind === kind)) if (o.blob) fdel(o.id).catch(() => {});
      L = L.filter((x) => !(x.src === it.src && x.kind === kind));
    }
    L = [it, ...L];
    while (L.length > MAX_HISTORY) { const o = L.pop(); if (o.blob) fdel(o.id).catch(() => {}); }
    setHist(L);
  }

  async function download(kind, list, btn, idx) {
    const c = cur.current;
    const name = `tiktok_${safe(c.username)}_${Date.now().toString(36)}${idx ? '_' + idx : ''}.${EXT[kind]}`;
    busy(btn, true);
    let blob = null;
    for (const u of list) {
      try { blob = await pull(Sr.current.proxy ? `${DL_URL}?url=${encodeURIComponent(u)}&name=${encodeURIComponent(name)}` : u, (p) => prog(btn, p)); break; } catch {}
    }
    busy(btn, false, !!blob);
    if (!blob) {
      window.open(list[0], '_blank', 'noopener'); toast('Gagal, dibuka di tab baru');
      if (Sr.current.autosave) await addHistory(kind, null, list[0]);
      return false;
    }
    blob = new Blob([blob], { type: /^(video|audio|image)\//.test(blob.type) ? blob.type : MIME[kind] });
    saveBlob(blob, name);
    if (Sr.current.autosave) await addHistory(kind, blob);
    if (btn && btn.done) btn.done();
    toast('Tersimpan (' + fmtSize(blob.size) + ')');
    return true;
  }
  async function onResultClick(e) {
    const b = e.target.closest('.dl'); const c = cur.current;
    if (!b || !c) return;
    const k = b.dataset.k;
    if (k === 'all') {
      busy(b, true); let n = 0;
      for (const s of c.slides) { const ok = await download('img', [s.url], null, s.index); if (ok) n++; await new Promise((r) => setTimeout(r, 350)); }
      busy(b, false, n > 0); if (n && b.done) b.done(); toast(n + ' foto tersimpan'); return;
    }
    if (k === 'img') return void (await download('img', [c.slides[b.dataset.i - 1].url], b, b.dataset.i));
    const list = k === 'mp4' ? c.downloads.nowm : k === 'mp4wm' ? c.downloads.wm : c.mp3;
    await download(k, list, b);
  }

  /* ---- History ---- */
  useEffect(() => {
    if (page !== 'history') return;
    let dead = false; const urls = [];
    (async () => {
      const m = {};
      for (const it of H) {
        if (!it.blob) continue;
        try { const b = await fget(it.id); if (b) { const u = URL.createObjectURL(b); urls.push(u); m[it.id] = u; } } catch {}
      }
      if (!dead) setMedia(m);
    })();
    return () => { dead = true; urls.forEach((u) => URL.revokeObjectURL(u)); };
  }, [page, H]);

  async function histAction(a, it) {
    if (a === 'src') return void window.open(it.src, '_blank', 'noopener');
    if (a === 'save') {
      if (it.blob) { const f = await fget(it.id).catch(() => null); if (f) { saveBlob(f, `tiktok_${safe(it.user)}_${it.id}.${EXT[it.kind] || 'mp4'}`); return toast('Tersimpan'); } }
      return it.remote ? void window.open(it.remote, '_blank', 'noopener') : toast('File sudah tidak ada');
    }
    if (!(await ask('hapus item ini?'))) return;
    if (it.blob) await fdel(it.id).catch(() => {});
    setHist(Hr.current.filter((x) => x.id !== it.id)); toast('Dihapus');
  }
  async function clearAll() {
    if (!Hr.current.length) return toast('Riwayat sudah kosong');
    if (!(await ask('hapus semua riwayat download?'))) return;
    await fclr().catch(() => {}); setHist([]); toast('Riwayat dihapus');
  }

  /* ---- Settings ---- */
  useEffect(() => {
    if (page !== 'settings') return;
    (async () => {
      let t = `${H.length} item di history`;
      try { const e = await navigator.storage.estimate(); t += `, terpakai ${fmtSize(e.usage || 0)}`; } catch {}
      setInfo(t);
    })();
  }, [page, H]);

  const slides = res && res.type === 'photo' && res.slides.length;
  const v = res && (res.downloads.nowm[0] || res.downloads.wm[0]);
  const chips = res ? [['Views', res.views, 'c'], ['Likes', res.likes, 'p'], ['Komen', res.comments, 'y'], ['Share', res.shares, 'l']] : [];

  const tabs = [
    ['home', 'Home', <><path d="M3 11l9-8 9 8v10H3z" /><path d="M9 21v-7h6v7" /></>],
    ['history', 'history', <><circle cx="12" cy="12" r="9" /><path d="M12 7v5l3.5 2" /></>],
    ['settings', 'setting', <><path d="M4 6h9M17 6h3M4 12h3M11 12h9M4 18h11M19 18h1" /><circle cx="15" cy="6" r="2" /><circle cx="9" cy="12" r="2" /><circle cx="17" cy="18" r="2" /></>],
  ];

  return (
    <>
      <header>
        <div className="hin">
          <a className="brand" href="#/home" aria-label="tiktok downloader">
            <div className="logo">
              <svg viewBox="0 0 24 24" aria-hidden="true">
                <path fill="#000" d="M12.525.02c1.31-.02 2.61-.01 3.91-.02.08 1.53.63 3.09 1.75 4.17 1.12 1.11 2.7 1.62 4.24 1.79v4.03c-1.44-.05-2.89-.35-4.2-.97-.57-.26-1.1-.59-1.62-.93-.01 2.92.01 5.84-.02 8.75-.08 1.4-.54 2.79-1.35 3.94-1.31 1.92-3.58 3.17-5.91 3.21-1.43.08-2.86-.31-4.08-1.03-2.02-1.19-3.44-3.37-3.65-5.71-.02-.5-.03-1-.01-1.49.18-1.9 1.12-3.72 2.58-4.96 1.66-1.44 3.98-2.13 6.15-1.72.02 1.48-.04 2.96-.04 4.44-.99-.32-2.15-.23-3.02.37-.63.41-1.11 1.04-1.36 1.75-.21.51-.15 1.07-.14 1.61.24 1.64 1.82 3.02 3.5 2.87 1.12-.01 2.19-.66 2.77-1.61.19-.33.4-.67.41-1.06.1-1.79.06-3.57.07-5.36.01-4.03-.01-8.05.02-12.07z" />
              </svg>
            </div>
            <div className="bt">tiktok<br />downloader<small>no watermark</small></div>
          </a>
          <button id="hb" aria-label="Menu" aria-expanded={menu} aria-controls="menu" onClick={() => setMenu((m) => !m)}><span /><span /><span /></button>
        </div>
        <nav id="menu" className={menu ? 'on' : ''} aria-label="Menu">
          {PAGES.map((p) => <button key={p} onClick={() => go(p)}>{p === 'settings' ? 'setting' : p === 'home' ? 'Home' : p}</button>)}
          <hr />
          <button className="danger" onClick={() => { setMenu(false); clearAll(); }}>hapus riwayat</button>
        </nav>
      </header>

      <main className="wrap" ref={root}>
        <i className="deco d1" data-speed=".35" />
        <i className="deco d2" data-speed=".6" />
        <i className="deco d3" data-speed=".25" />
        <i className="deco d4" data-speed=".8" />

        {page === 'home' && (
          <section id="p-home">
            <div className="hero">
              <span className="stk">gratis, cepat, tanpa watermark</span>
              <Title as="h1" hero words={['paste.', 'br', ['download.', 'hl h1'], 'br', ['selesai.', 'hl h2']]} />
              <p className="sub">tempel link video tiktok, pilih mp4 atau mp3, langsung tersimpan.</p>
            </div>

            <div className="card y">
              <label className="l" htmlFor="url">link tiktok</label>
              <div className="input-wrap">
                <input type="text" id="url" inputMode="url" autoComplete="off" autoCapitalize="off" spellCheck={false}
                  placeholder="tempel link tiktok di sini..." value={url}
                  onChange={(e) => setUrl(e.target.value)} onKeyDown={(e) => e.key === 'Enter' && fetchInfo()} />
                <button className="paste-btn" type="button" aria-label="paste dari clipboard" title="paste" onClick={paste}>
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
                    <rect x="8" y="4" width="12" height="16" rx="1" />
                    <path d="M16 4h2a1 1 0 0 1 1 1v2M8 4H6a1 1 0 0 0-1 1v14a1 1 0 0 0 1 1h2" />
                    <path d="M10 10h6M10 14h4" />
                  </svg>
                </button>
              </div>
              <div className="row">
                <Sk variant="secondary" aria-label="kosongkan" onClick={() => { setUrl(''); setRes(null); setSt(null); document.getElementById('url')?.focus(); }}>✕</Sk>
                <Sk cls="grow pink" id="go" off={loading} onClick={fetchInfo}>download</Sk>
              </div>
            </div>

            {st && st.t === 'ld' && <div className="ld">Mengambil video…<div /></div>}
            {st && st.t === 'err' && <div className="err"><b>{st.a}</b>{st.b}</div>}

            <div id="result" onClick={onResultClick}>
              {res && (
                <div className="card">
                  <div className="user">{res.username || 'TikTok'}</div>
                  <div className="chips">
                    {chips.map(([a, b, c]) => <span key={a} className={'chip ' + c}>{a} {b}</span>)}
                    {res.duration && <span className="chip d">{res.duration}</span>}
                  </div>
                  {slides ? (
                    <>
                      <div className="grid">
                        {res.slides.map((s) => (
                          <div className="sl" key={s.index}>
                            <img src={s.url} alt={'slide ' + s.index} loading="lazy" referrerPolicy="no-referrer" />
                            <Sk cls="block dl mint" data-k="img" data-i={s.index}>{'simpan ' + s.index}</Sk>
                          </div>
                        ))}
                      </div>
                      <Sk cls="block dl pink" data-k="all">{'simpan semua (' + res.slides.length + ')'}</Sk>
                    </>
                  ) : (
                    <>
                      {v && <video controls playsInline preload="metadata" src={v} referrerPolicy="no-referrer" onError={(e) => e.currentTarget.remove()} />}
                      {res.downloads.nowm.length || res.downloads.wm.length || res.mp3.length ? (
                        <div className="acts">
                          {res.downloads.nowm.length > 0 && <Sk cls="block dl mint" data-k="mp4">mp4, tanpa watermark</Sk>}
                          {res.downloads.wm.length > 0 && <Sk cls="block dl yellow" data-k="mp4wm">mp4, watermark</Sk>}
                          {res.mp3.length > 0 && <Sk cls="block dl peach" data-k="mp3">mp3, audio</Sk>}
                        </div>
                      ) : <div className="miss">Link download tidak ditemukan</div>}
                    </>
                  )}
                  <div className="dlp" ref={wRef} hidden><sakuga-progress ref={pRef} label="Mengunduh" /></div>
                </div>
              )}
            </div>

            <div className="card">
              <Title words={['cara', 'pakai']} />
              <ol className="st">
                <li>buka tiktok, tekan <b>bagikan → salin tautan</b>.</li>
                <li>tekan ikon paste di kotak input.</li>
                <li>pilih <b>mp4</b> atau <b>mp3</b>, selesai.</li>
              </ol>
            </div>
          </section>
        )}

        {page === 'history' && (
          <section id="p-history">
            <div className="hh">
              <Title as="h1" hero words={['history']} />
              {H.length > 0 && <Sk variant="secondary" cls="pink" onClick={clearAll}>hapus semua</Sk>}
            </div>
            <p className="sub" style={{ marginTop: 14 }}><b>{H.length}</b> file tersimpan di browser ini.</p>
            <div id="hlist">
              {!H.length && <div className="card empty"><b>belum ada riwayat</b>video, audio & foto yang kamu download akan muncul di sini.</div>}
              {H.map((it) => {
                const src = it.blob ? media[it.id] : it.remote;
                const [kl, kc] = KIND[it.kind] || ['FILE', 'd'];
                const d = new Date(it.ts).toLocaleString('id-ID', { day: '2-digit', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit' });
                return (
                  <article className="card hi" key={it.id}>
                    <div className="top"><span className={'chip ' + kc}>{kl}</span><span className="user" style={{ fontSize: '1.05rem' }}>{it.user || 'tiktok'}</span></div>
                    {src
                      ? it.kind === 'mp3' ? <audio controls preload="none" src={src} />
                        : it.kind === 'img' ? <img className="pv" src={src} alt="Foto" loading="lazy" />
                        : <video controls playsInline preload="metadata" src={src} />
                      : <div className="miss">{it.blob && !(it.id in media) ? 'memuat…' : 'File tidak tersedia lagi'}</div>}
                    <div className="meta">{d}{it.size ? ', ' + fmtSize(it.size) : ''}{it.duration ? ', ' + it.duration : ''}</div>
                    <div className="row">
                      <Sk cls="grow mint" onClick={() => histAction('save', it)}>simpan lagi</Sk>
                      <Sk variant="secondary" cls="grow" onClick={() => histAction('src', it)}>sumber</Sk>
                      <Sk variant="secondary" cls="grow pink" onClick={() => histAction('del', it)}>hapus</Sk>
                    </div>
                  </article>
                );
              })}
            </div>
          </section>
        )}

        {page === 'settings' && (
          <section id="p-settings">
            <Title as="h1" hero words={['setting']} />

            <div className="card">
              <Title words={['tentang', 'website']} />
              <p>tiktok downloader adalah tools gratis untuk menyimpan video tiktok tanpa watermark, mengambil audionya sebagai mp3, dan menyimpan foto dari post slideshow.</p>
              <ul className="ft">
                <li>mp4 tanpa watermark (atau dengan watermark)</li>
                <li>mp3 audio dari video</li>
                <li>foto slideshow bisa disimpan satu per satu</li>
                <li>history otomatis tersimpan di browser (tanpa akun)</li>
              </ul>
              <p className="note">versi 2.0. unduh hanya konten milikmu atau yang kamu punya izinnya. website ini tidak berafiliasi dengan tiktok.</p>
            </div>

            <div className="card">
              <Title words={['preferensi']} />
              <button className="tg" aria-pressed={S.autosave} onClick={() => setSet({ ...S, autosave: !S.autosave })}>
                <span>simpan otomatis ke history<small>file yang diunduh disimpan di browser</small></span><span className="sw" />
              </button>
              <button className="tg" aria-pressed={S.proxy} onClick={() => setSet({ ...S, proxy: !S.proxy })}>
                <span>download via server<small>matikan kalau download gagal terus</small></span><span className="sw" />
              </button>
              <p className="note">{info}</p>
              <Sk cls="block pink" style={{ marginTop: 14 }} onClick={clearAll}>hapus semua history</Sk>
            </div>

            <div className="card dev">
              <video src="/media/dev.mp4" poster="/media/dev-poster.jpg" muted loop autoPlay playsInline preload="metadata" aria-hidden="true" />
              <div className="shade" />
              <div className="who">
                <div><p className="dn">EQSVSALL</p><p className="dr">Developer</p></div>
                <img src="/media/dev-avatar.jpg" alt="eqsvsall" />
              </div>
            </div>
          </section>
        )}
      </main>

      <nav className="bar" aria-label="Navigasi utama">
        <div className="in">
          {tabs.map(([k, label, d]) => (
            <button key={k} className={'tab' + (page === k ? ' on' : '')} onClick={() => go(k)}>
              <svg viewBox="0 0 24 24">{d}</svg>{label}
              {k === 'history' && H.length > 0 && <span className="n">{H.length > 99 ? '99+' : H.length}</span>}
            </button>
          ))}
        </div>
      </nav>

      <sakuga-toast ref={toastRef} duration="2.2" />
      <div id="md" className={md ? 'on' : ''} role="dialog" aria-modal="true" data-lenis-prevent>
        <div className="box">
          <p>{md?.msg}</p>
          <div className="row">
            <Sk variant="secondary" cls="grow" onClick={() => answer(false)}>Batal</Sk>
            <Sk cls="grow pink" onClick={() => answer(true)}>{md?.yes}</Sk>
          </div>
        </div>
      </div>
    </>
  );
}
