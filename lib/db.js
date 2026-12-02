// penyimpanan lokal: localStorage (meta) + IndexedDB (file video/audio/foto)
export const store = {
  get(k, d) { try { const v = localStorage.getItem(k); return v ? JSON.parse(v) : d; } catch { return d; } },
  set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch {} },
};
const idb = () => new Promise((res, rej) => {
  const r = indexedDB.open('tikdl', 1);
  r.onupgradeneeded = () => r.result.createObjectStore('files');
  r.onsuccess = () => res(r.result);
  r.onerror = () => rej(r.error);
});
async function tx(mode, fn) {
  const db = await idb();
  return new Promise((res, rej) => {
    const t = db.transaction('files', mode);
    const q = fn(t.objectStore('files'));
    t.oncomplete = () => res(q && q.result);
    t.onerror = () => rej(t.error);
  });
}
export const fput = (k, b) => tx('readwrite', (s) => s.put(b, k));
export const fget = (k) => tx('readonly', (s) => s.get(k));
export const fdel = (k) => tx('readwrite', (s) => s.delete(k));
export const fclr = () => tx('readwrite', (s) => s.clear());
