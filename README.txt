TIKTOK DOWNLOADER v2 (Next.js + React, soft brutalism)
=======================================================
Sekarang tanpa public/index.html. Semua halaman adalah komponen React (App Router).

Struktur:
  app/layout.js, app/page.js, app/globals.css   -> shell + style
  components/App.jsx                            -> Home / History / Setting (React)
  lib/motion.jsx                                -> Lenis, GSAP, ScrollTrigger (judul per kata, masuk card, hover, parallax)
  lib/db.js                                     -> localStorage + IndexedDB
  app/api/tiktok, app/api/dl                    -> API (tidak diubah)
  public/vendor/sakuga                          -> tombol/progress/toast sakuga-vfx (MIT)

Jalanin:
  npm install      (pasang gsap, lenis, dll)
  npm run dev      (http://localhost:3000)

Deploy: upload ke Vercel (Framework: Next.js).
