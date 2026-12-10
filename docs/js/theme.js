// ألوان البرنامج: المدير (أو اللي معاه صلاحية الألوان) بيختارها، وبتتطبق على كل الأجهزة
export const DEFAULT_THEME = { brand: '#1f6b45', accent: '#e89a0c', paper: '#f4f6f1' };
export const THEMES = [
  ['الأخضر الأصلي', DEFAULT_THEME],
  ['أزرق بحري', { brand: '#1d4f91', accent: '#f0a020', paper: '#f2f5f9' }],
  ['زيتي', { brand: '#4d6b2a', accent: '#d9822b', paper: '#f5f5ee' }],
  ['عنابي', { brand: '#8a1f3d', accent: '#e0a030', paper: '#f8f3f4' }],
  ['بني', { brand: '#6b4a2a', accent: '#d99a1f', paper: '#f7f3ee' }],
  ['فحمي', { brand: '#2f3a44', accent: '#22a99a', paper: '#f3f4f5' }],
  ['بنفسجي', { brand: '#5a3d8a', accent: '#f2a33a', paper: '#f6f4f9' }],
  ['تركواز', { brand: '#0e6e72', accent: '#f08a24', paper: '#f1f7f6' }],
];
const KEY = 'alagamy_theme';
const ok = (v) => typeof v === 'string' && /^#[0-9a-f]{6}$/i.test(v);

export function parseTheme(raw) {
  try {
    const t = typeof raw === 'string' ? (raw ? JSON.parse(raw) : {}) : (raw || {});
    return { brand: ok(t.brand) ? t.brand : DEFAULT_THEME.brand, accent: ok(t.accent) ? t.accent : DEFAULT_THEME.accent, paper: ok(t.paper) ? t.paper : DEFAULT_THEME.paper };
  } catch { return { ...DEFAULT_THEME }; }
}

/** بيطبق الألوان على البرنامج كله فورًا، وبيحفظها على الجهاز علشان تبان من أول ما يفتح */
export function applyTheme(t, { remember = true } = {}) {
  const th = parseTheme(t);
  const r = document.documentElement.style;
  r.setProperty('--brand', th.brand);
  r.setProperty('--accent', th.accent);
  r.setProperty('--paper', th.paper);
  document.querySelector('meta[name="theme-color"]')?.setAttribute('content', th.brand);
  if (remember) { try { localStorage.setItem(KEY, JSON.stringify(th)); } catch { /* المتصفح مانع التخزين */ } }
  return th;
}

export function cachedTheme() {
  try { return localStorage.getItem(KEY); } catch { return null; }
}
