import { useEffect, useMemo, useState, type ReactNode } from 'react'
import { useTranslation } from 'react-i18next'
import { AlertTriangle, CheckCircle2, Compass, Languages, MapPin, Moon, Printer, RotateCcw, Search, Sparkles, Sun, X } from 'lucide-react'
import { PolarAngleAxis, PolarGrid, PolarRadiusAxis, Radar, RadarChart, ResponsiveContainer } from 'recharts'
import { api, BACS, Catalog, DEMOS, DUREES, EMPTY, INTERETS, MATIERES, MAX_PTS, prettyCity, Profile, Reco, Result, STATUTS } from './lib'

const CAT_STYLE = {
  ambitieux: 'bg-amber-100 text-amber-800 dark:bg-amber-500/15 dark:text-amber-300',
  realiste: 'bg-indigo-100 text-indigo-800 dark:bg-indigo-500/15 dark:text-indigo-300',
  sur: 'bg-emerald-100 text-emerald-800 dark:bg-emerald-500/15 dark:text-emerald-300',
}
const CAT_COLOR = { ambitieux: '#f59e0b', realiste: '#6366f1', sur: '#10b981' }

function Ring({ value, color }: { value: number; color: string }) {
  const r = 26, c = 2 * Math.PI * r
  return (
    <svg width="68" height="68" viewBox="0 0 68 68" className="shrink-0" role="img" aria-label={`${Math.round(value)}/100`}>
      <circle cx="34" cy="34" r={r} fill="none" strokeWidth="7" className="stroke-slate-200 dark:stroke-slate-700" />
      <circle cx="34" cy="34" r={r} fill="none" strokeWidth="7" stroke={color} strokeLinecap="round" strokeDasharray={c}
        strokeDashoffset={c * (1 - Math.min(100, value) / 100)} transform="rotate(-90 34 34)" />
      <text x="34" y="39" textAnchor="middle" className="fill-slate-900 dark:fill-white text-[16px] font-bold">{Math.round(value)}</text>
    </svg>
  )
}

type TNode = { label: string; sub?: string; ok?: boolean; kids?: TNode[] }
function Tree({ nodes }: { nodes: TNode[] }) {
  return (
    <ul className="ms-3 space-y-3 border-s-2 border-brand-100 ps-4 dark:border-brand-900">
      {nodes.map((n, i) => (
        <li key={i} className="animate-up" style={{ animationDelay: `${i * 80}ms` }}>
          <div className="flex items-start gap-2 rounded-xl bg-slate-100 px-3 py-2 dark:bg-slate-800">
            {n.ok === undefined ? <Compass size={16} className="mt-1 shrink-0 text-brand-600" /> :
              n.ok ? <CheckCircle2 size={16} className="mt-1 shrink-0 text-emerald-500" /> : <AlertTriangle size={16} className="mt-1 shrink-0 text-amber-500" />}
            <div><div className="text-sm font-semibold">{n.label}</div>{n.sub && <div className="text-xs text-slate-500 dark:text-slate-400">{n.sub}</div>}</div>
          </div>
          {n.kids && <div className="mt-3"><Tree nodes={n.kids} /></div>}
        </li>
      ))}
    </ul>
  )
}

function Section({ title, children }: { title: string; children: ReactNode }) {
  return <section className="glass p-5 sm:p-7 animate-up"><h2 className="mb-4 text-lg font-bold">{title}</h2>{children}</section>
}

export default function App() {
  const { t, i18n } = useTranslation()
  const [dark, setDark] = useState(matchMedia('(prefers-color-scheme: dark)').matches)
  const [p, setP] = useState<Profile>(EMPTY)
  const [catalog, setCatalog] = useState<Catalog[]>([])
  const [res, setRes] = useState<Result | null>(null)
  const [tab, setTab] = useState('all')
  const [open, setOpen] = useState<Reco | null>(null)
  const [dtab, setDtab] = useState<'why' | 'radar' | 'proof'>('why')
  const [errs, setErrs] = useState<string[]>([])
  const [loading, setLoading] = useState(false)
  const [offline, setOffline] = useState(false)
  const [q, setQ] = useState('')
  const [used, setUsed] = useState<Profile>(EMPTY)

  useEffect(() => { document.documentElement.classList.toggle('dark', dark) }, [dark])
  useEffect(() => {
    document.documentElement.lang = i18n.language
    document.documentElement.dir = i18n.language === 'ar' ? 'rtl' : 'ltr'
    localStorage.setItem('lang', i18n.language)
  }, [i18n.language])
  useEffect(() => { api.catalogue().then(setCatalog).catch(() => setOffline(true)) }, [])

  const cities = useMemo(() => Array.from(new Set(catalog.map((c) => c.ville))), [catalog])
  const cityName = (c: string) => t(`city.${c}`, { defaultValue: prettyCity(c) })
  const shown = cities.filter((c) => cityName(c).toLowerCase().includes(q.toLowerCase()))
  const toggle = (k: 'interets' | 'villes', v: string) =>
    setP((s) => ({ ...s, [k]: s[k].includes(v) ? s[k].filter((x) => x !== v) : [...s[k], v] }))

  async function run(profile: Profile) {
    const e: string[] = []
    if (!profile.type_bac) e.push(t('f.eBac'))
    if (!profile.interets.length) e.push(t('f.eInt'))
    if (!profile.villes.length) e.push(t('f.eCity'))
    setErrs(e)
    if (e.length) return
    setLoading(true)
    try {
      setRes(await api.orienter(profile)); setUsed(profile); setTab('all'); setOffline(false)
      setTimeout(() => document.getElementById('results')?.scrollIntoView({ behavior: 'smooth' }), 50)
    } catch { setOffline(true) }
    setLoading(false)
  }
  const demo = (k: string) => { setP(DEMOS[k]); run(DEMOS[k]) }

  const list = res ? res.top5.filter((r) => tab === 'all' || r.categorie === tab) : []
  const cat = (id: string) => catalog.find((c) => c.id === id)

  function proof(r: Reco): TNode[] {
    const c = r.composantes, info = cat(r.id), marge = used.moyenne - r.seuil
    const pts = (k: keyof typeof MAX_PTS) => (c ? `${Math.round(c[k] * 10) / 10}/${MAX_PTS[k]}` : '')
    return [
      { label: t('d.t.filters'), ok: true, kids: [
        { label: t('d.t.bac'), sub: `${t(`bac.${used.type_bac}`)} ∈ [${(info?.bacs ?? []).map((b) => t(`bac.${b}`, { defaultValue: b })).join(', ')}]`, ok: true },
        { label: t('d.t.statut'), sub: `${t(`stat.${r.statut}`, { defaultValue: r.statut })}`, ok: true },
        { label: t('d.t.budget'), sub: `${r.frais} ≤ ${used.statut === 'public' ? 0 : used.budget_max} ${t('r.perYear')}`, ok: true }] },
      { label: t('d.t.score'), sub: `${r.score}/100`, kids: [
        { label: t('d.t.seuil'), sub: `${used.moyenne.toFixed(2)} vs ${r.seuil.toFixed(2)} · ${pts('seuil')}`, ok: marge >= 0 },
        { label: t('d.t.matieres'), sub: (info?.matieres ?? []).map((m) => `${t(`mat.${m}`, { defaultValue: m })} ${used.notes[m] ?? '–'}`).join(' · ') + ` · ${pts('matieres')}`, ok: c ? c.matieres >= 15 : true },
        { label: t('d.t.interets'), sub: r.domaines.filter((d) => used.interets.includes(d)).map((d) => t(`int.${d}`, { defaultValue: d })).join(', ') + ` · ${pts('interets')}`, ok: true },
        { label: t('d.t.ville'), sub: `${cityName(r.ville)} · ${pts('ville')}`, ok: used.villes.includes(r.ville) },
        { label: t('d.t.duree'), sub: `${r.duree} ${t('f.years')} ≤ ${used.duree_max} · ${pts('duree')}`, ok: r.duree <= used.duree_max }] },
      { label: t('d.t.cat'), sub: `${t('d.t.marge')} = ${marge.toFixed(2)}`, kids: [{ label: t(`cat.${r.categorie}`), sub: t(`catHint.${r.categorie}`), ok: r.categorie !== 'ambitieux' }] },
      ...(r.risques.length ? [{ label: t('d.t.risks'), ok: false, kids: r.risques.map((x) => ({ label: x, ok: false })) }] : []),
    ]
  }

  return (
    <div className="mesh min-h-screen">
      <header className="sticky top-0 z-30 border-b border-slate-200/70 bg-white/80 backdrop-blur print:hidden dark:border-slate-800 dark:bg-slate-950/80">
        <div className="mx-auto flex max-w-5xl items-center gap-3 px-4 py-3">
          <div className="grid h-9 w-9 place-items-center rounded-xl bg-gradient-to-br from-brand-600 to-cyan-500 text-white"><Compass size={20} /></div>
          <div className="flex-1 leading-tight"><b className="text-lg">BaWSala</b> <span className="text-slate-500">بوصلة</span>
            <div className="hidden text-xs text-slate-500 sm:block">{t('tagline')}</div></div>
          <button className="btn !px-3 !py-2 border border-slate-300 dark:border-slate-700" onClick={() => i18n.changeLanguage(i18n.language === 'fr' ? 'ar' : 'fr')} aria-label="Langue">
            <Languages size={18} />{i18n.language === 'fr' ? 'العربية' : 'Français'}</button>
          <button className="btn !px-3 !py-2 border border-slate-300 dark:border-slate-700" onClick={() => setDark(!dark)} aria-label="Thème">{dark ? <Sun size={18} /> : <Moon size={18} />}</button>
        </div>
      </header>

      <main className="mx-auto max-w-5xl space-y-6 px-4 pb-24 pt-8">
        {offline && <p role="alert" className="rounded-2xl bg-red-100 p-4 text-red-800 print:hidden">{t('offline')}</p>}

        <div className="animate-up py-6 text-center print:hidden">
          <h1 className="bg-gradient-to-r from-brand-600 to-cyan-500 bg-clip-text text-4xl font-extrabold text-transparent sm:text-6xl">{t('hero1')}</h1>
          <p className="mx-auto mt-4 max-w-2xl text-lg text-slate-600 dark:text-slate-300">{t('hero2')}</p>
          <div className="mx-auto mt-6 grid max-w-xl grid-cols-4 gap-2 text-center">
            {[[catalog.length || '56', t('formations')], [cities.length || '26', t('cities')], ['12', t('rules')], ['100%', t('explained')]].map(([n, l]) => (
              <div key={String(l)} className="glass !rounded-2xl p-3"><div className="text-xl font-extrabold text-brand-600 dark:text-brand-500">{n}</div><div className="text-[11px] text-slate-500">{l}</div></div>))}
          </div>
          <div className="mt-6 flex flex-wrap justify-center gap-2"><span className="w-full text-sm text-slate-500">{t('demos')}</span>
            {Object.keys(DEMOS).map((k) => <button key={k} className="chip" onClick={() => demo(k)}><Sparkles size={14} className="me-1 inline" />{t(`demo.${k}`)}</button>)}</div>
        </div>

        <div className="space-y-5 print:hidden">
          <Section title={t('f.bac')}>
            <div className="flex flex-wrap gap-2">{BACS.map((b) => <button key={b} className="chip" aria-pressed={p.type_bac === b} onClick={() => setP({ ...p, type_bac: b })}>{t(`bac.${b}`)}</button>)}</div>
            <label className="mt-6 block font-semibold">{t('f.avg')} <output className="text-brand-600">{p.moyenne.toFixed(2)}</output>/20</label>
            <input type="range" min={10} max={20} step={0.05} value={p.moyenne} onChange={(e) => setP({ ...p, moyenne: +e.target.value })} className="h-9 w-full accent-brand-600" />
            <div className="mt-4 font-semibold">{t('f.notes')}</div>
            <div className="mt-2 grid grid-cols-2 gap-3 sm:grid-cols-3">{MATIERES.map((m) => (
              <label key={m} className="flex items-center justify-between rounded-2xl border border-slate-300 px-3 py-2 dark:border-slate-700"><span className="text-sm text-slate-500">{t(`mat.${m}`)}</span>
                <input type="number" min={0} max={20} step={0.25} value={p.notes[m]} className="w-16 bg-transparent text-end text-lg font-bold outline-none"
                  onChange={(e) => setP({ ...p, notes: { ...p.notes, [m]: Math.min(20, Math.max(0, +e.target.value)) } })} /></label>))}</div>
          </Section>

          <Section title={t('f.interests')}>
            <div className="flex flex-wrap gap-2">{INTERETS.map((i) => <button key={i} className="chip" aria-pressed={p.interets.includes(i)} onClick={() => toggle('interets', i)}>{t(`int.${i}`)}</button>)}</div>
          </Section>

          <Section title={t('f.cities')}>
            <p className="mb-3 flex items-center gap-1 text-sm text-slate-500"><MapPin size={14} />{t('f.citiesHint')}</p>
            <div className="mb-3 flex gap-2"><div className="relative flex-1"><Search size={16} className="absolute start-3 top-3 text-slate-400" />
              <input value={q} onChange={(e) => setQ(e.target.value)} placeholder={t('f.search')} className="w-full rounded-2xl border border-slate-300 bg-transparent py-2.5 ps-9 pe-3 dark:border-slate-700" /></div>
              <button className="chip" onClick={() => setP({ ...p, villes: cities })}>{t('f.all')}</button><button className="chip" onClick={() => setP({ ...p, villes: [] })}>{t('f.none')}</button></div>
            <div className="flex flex-wrap gap-2">{shown.map((c) => { const o = p.villes.indexOf(c); return (
              <button key={c} className="chip" aria-pressed={o > -1} onClick={() => toggle('villes', c)}>{cityName(c)}{o > -1 && <em className="ms-1.5 rounded-full bg-amber-400 px-1.5 text-[11px] not-italic text-slate-900">{o + 1}</em>}</button>) })}</div>
          </Section>

          <Section title={`${t('f.duration')} · ${t('f.status')}`}>
            <div className="flex flex-wrap gap-2">{DUREES.map((d) => <button key={d} className="chip" aria-pressed={p.duree_max === d} onClick={() => setP({ ...p, duree_max: d })}>Bac+{d}</button>)}</div>
            <div className="mt-4 flex flex-wrap gap-2">{STATUTS.map((s) => <button key={s} className="chip" aria-pressed={p.statut === s} onClick={() => setP({ ...p, statut: s, budget_max: s === 'public' ? 0 : p.budget_max })}>{t(`stat.${s}`)}</button>)}</div>
            {p.statut !== 'public' && <><label className="mt-5 block font-semibold">{t('f.budget')} <output className="text-brand-600">{p.budget_max.toLocaleString('fr-FR')}</output> {t('r.perYear')}</label>
              <input type="range" min={0} max={120000} step={5000} value={p.budget_max} onChange={(e) => setP({ ...p, budget_max: +e.target.value })} className="h-9 w-full accent-brand-600" /></>}
          </Section>

          {errs.length > 0 && <ul role="alert" className="rounded-2xl bg-amber-100 p-4 text-amber-900">{errs.map((e) => <li key={e}>• {e}</li>)}</ul>}
          <div className="flex gap-3">
            <button className="btn flex-1 bg-gradient-to-r from-brand-600 to-cyan-500 text-lg text-white shadow-lg shadow-brand-600/30 disabled:opacity-60" disabled={loading} onClick={() => run(p)}>
              <Sparkles size={20} />{loading ? t('f.loading') : t('f.submit')}</button>
            <button className="btn border border-slate-300 dark:border-slate-700" onClick={() => { setP(EMPTY); setRes(null); setErrs([]) }} aria-label={t('f.reset')}><RotateCcw size={18} /></button>
          </div>
        </div>

        {res && (
          <div id="results" className="scroll-mt-20 space-y-4">
            <div className="flex flex-wrap items-end justify-between gap-3">
              <div><h2 className="text-3xl font-extrabold">{t('r.title')}</h2><p className="text-slate-500">{t('r.summary', { a: res.nb_admissibles, t: res.nb_total })}</p></div>
              <button className="btn border border-slate-300 print:hidden dark:border-slate-700" onClick={() => print()}><Printer size={18} />{t('r.print')}</button>
            </div>
            <div className="flex flex-wrap gap-2 print:hidden">{['all', 'ambitieux', 'realiste', 'sur'].map((k) =>
              <button key={k} className="chip" aria-pressed={tab === k} onClick={() => setTab(k)}>{k === 'all' ? t('r.all') : t(`cat.${k}`)} ({k === 'all' ? res.top5.length : res.top5.filter((r) => r.categorie === k).length})</button>)}</div>
            {list.length === 0 && <p className="text-slate-500">{t('r.empty')}</p>}
            <div className="grid gap-4 md:grid-cols-2">{list.map((r, i) => (
              <article key={r.id} className="glass animate-up flex flex-col gap-3 p-5 transition hover:-translate-y-1 hover:shadow-xl" style={{ borderTop: `4px solid ${CAT_COLOR[r.categorie]}`, animationDelay: `${i * 70}ms` }}>
                <div className="flex items-start gap-3"><Ring value={r.score} color={CAT_COLOR[r.categorie]} />
                  <div className="min-w-0 flex-1"><h3 className="font-bold leading-snug">{r.nom}</h3>
                    <p className="mt-1 text-sm text-slate-500">{cityName(r.ville)} · {t(`mode.${r.mode}`, { defaultValue: r.mode })} · {r.duree} {t('f.years')}{r.frais ? ` · ${r.frais.toLocaleString('fr-FR')} ${t('r.perYear')}` : ''}</p></div></div>
                <span className={`w-fit rounded-full px-3 py-1 text-xs font-bold ${CAT_STYLE[r.categorie]}`}>{t(`cat.${r.categorie}`)}</span>
                <p className="text-sm text-slate-600 dark:text-slate-300">{r.explication_naturelle}</p>
                {r.risques[0] && <p className="flex gap-2 text-sm text-amber-700 dark:text-amber-400"><AlertTriangle size={16} className="mt-0.5 shrink-0" />{r.risques[0]}</p>}
                <button className="btn mt-auto border border-brand-600/40 !py-2 text-brand-700 print:hidden dark:text-brand-100" onClick={() => { setOpen(r); setDtab('why') }}>{t('r.details')}</button>
              </article>))}</div>
            <details className="glass p-4"><summary className="cursor-pointer font-semibold">{t('r.discarded')} ({res.formations_ecartees.length})</summary>
              <ul className="mt-3 list-disc space-y-1 ps-5 text-sm text-slate-500">{res.formations_ecartees.length ? res.formations_ecartees.map((e) => <li key={e.id}>{e.motif}</li>) : <li>{t('r.noneDiscarded')}</li>}</ul></details>
          </div>
        )}
        <p className="pt-6 text-center text-xs text-slate-500">{t('note')} · © 2026 BaWSala</p>
      </main>

      {open && (
        <div className="fixed inset-0 z-50 flex items-end justify-center bg-slate-950/60 sm:items-center sm:p-6 print:hidden" onClick={() => setOpen(null)}>
          <div role="dialog" aria-modal="true" onClick={(e) => e.stopPropagation()} className="max-h-[92vh] w-full max-w-3xl animate-up overflow-auto rounded-t-3xl bg-white p-5 sm:rounded-3xl sm:p-7 dark:bg-slate-900">
            <div className="flex items-start gap-3"><div className="flex-1"><h2 className="text-xl font-extrabold">{open.nom}</h2>
              <span className={`mt-2 inline-block rounded-full px-3 py-1 text-xs font-bold ${CAT_STYLE[open.categorie]}`}>{t(`cat.${open.categorie}`)}</span>
              <p className="mt-1 text-sm text-slate-500">{t(`catHint.${open.categorie}`)}</p></div>
              <button className="rounded-full bg-slate-100 p-2 dark:bg-slate-800" onClick={() => setOpen(null)} aria-label="Fermer"><X size={18} /></button></div>
            <div className="mt-4 flex gap-2">{(['why', 'radar', 'proof'] as const).map((k) => <button key={k} className="chip" aria-pressed={dtab === k} onClick={() => setDtab(k)}>{t(`d.${k}`)}</button>)}</div>

            {dtab === 'why' && <div className="mt-5 space-y-5 text-sm">
              <div className="rounded-2xl bg-slate-100 p-4 text-base dark:bg-slate-800">{open.explication_naturelle}</div>
              <div><h3 className="mb-2 font-bold">{t('d.reasons')}</h3><ul className="list-disc space-y-1 ps-5">{open.raisons.map((x, i) => <li key={i}>{x}</li>)}</ul></div>
              <div><h3 className="mb-2 font-bold">{t('d.risks')}</h3>{open.risques.length ? <ul className="list-disc space-y-1 ps-5 text-amber-700 dark:text-amber-400">{open.risques.map((x, i) => <li key={i}>{x}</li>)}</ul> : <p>{t('d.noRisk')}</p>}</div>
              <div><h3 className="mb-2 font-bold">{t('d.careers')}</h3><div className="flex flex-wrap gap-2">{open.debouches.map((x) => <span key={x} className="rounded-full bg-brand-50 px-3 py-1 dark:bg-brand-900">{x}</span>)}</div></div>
              <div><h3 className="mb-2 font-bold">{t('d.alt')}</h3><ul className="list-disc space-y-1 ps-5">{open.alternatives.map((x) => <li key={x}>{x}</li>)}</ul></div></div>}

            {dtab === 'radar' && <div className="mt-5 grid gap-6 md:grid-cols-2">
              <div><h3 className="mb-1 text-center text-sm font-bold">{t('d.fit')}</h3><div className="h-64" dir="ltr"><ResponsiveContainer>
                <RadarChart data={(Object.keys(MAX_PTS) as (keyof typeof MAX_PTS)[]).map((k) => ({ k: t(`d.t.${k}`), v: open.composantes ? Math.round((open.composantes[k] / MAX_PTS[k]) * 100) : 0 }))}>
                  <PolarGrid /><PolarAngleAxis dataKey="k" tick={{ fontSize: 11, fill: 'currentColor' }} /><PolarRadiusAxis domain={[0, 100]} tick={false} axisLine={false} />
                  <Radar dataKey="v" stroke={CAT_COLOR[open.categorie]} fill={CAT_COLOR[open.categorie]} fillOpacity={0.35} /></RadarChart></ResponsiveContainer></div></div>
              <div><h3 className="mb-1 text-center text-sm font-bold">{t('d.notesRadar')}</h3><div className="h-64" dir="ltr"><ResponsiveContainer>
                <RadarChart data={MATIERES.map((m) => ({ k: t(`mat.${m}`), y: used.notes[m], e: open.seuil }))}>
                  <PolarGrid /><PolarAngleAxis dataKey="k" tick={{ fontSize: 11, fill: 'currentColor' }} /><PolarRadiusAxis domain={[0, 20]} tick={false} axisLine={false} />
                  <Radar name={t('d.expected')} dataKey="e" stroke="#94a3b8" fill="#94a3b8" fillOpacity={0.2} strokeDasharray="4 4" />
                  <Radar name={t('d.yours')} dataKey="y" stroke="#6366f1" fill="#6366f1" fillOpacity={0.35} /></RadarChart></ResponsiveContainer></div>
                <p className="text-center text-xs text-slate-500"><span className="text-brand-600">■</span> {t('d.yours')} · <span className="text-slate-400">▨</span> {t('d.expected')}</p></div></div>}

            {dtab === 'proof' && <div className="mt-5"><Tree nodes={[{ label: `${t('d.t.root')} : ${open.nom}`, sub: `${open.score}/100 · ${t(`cat.${open.categorie}`)}`, ok: true, kids: proof(open) }]} /></div>}
          </div>
        </div>
      )}
    </div>
  )
}
