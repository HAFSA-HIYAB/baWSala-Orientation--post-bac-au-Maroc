export type Profile = {
  type_bac: string; moyenne: number; notes: Record<string, number>; interets: string[]
  villes: string[]; duree_max: number; statut: string; budget_max: number
}
export type Composantes = { seuil: number; matieres: number; interets: number; ville: number; duree: number }
export type Reco = {
  id: string; nom: string; type: string; ville: string; seuil: number; score: number
  categorie: 'ambitieux' | 'realiste' | 'sur'; mode: string; duree: number; statut: string; frais: number
  domaines: string[]; debouches: string[]; raisons: string[]; risques: string[]; alternatives: string[]
  explication_naturelle: string; regles_appliquees: string[]; composantes?: Composantes
}
export type Result = {
  nb_total: number; nb_admissibles: number; top5: Reco[]; formations_ecartees: { id: string; motif: string }[]
}
export type Catalog = { id: string; ville: string; bacs: string[]; matieres: string[] }

export const BACS = ['sm', 'spc', 'svt', 'eco', 'tgc', 'stm', 'ste', 'lettres']
export const MATIERES = ['maths', 'physique', 'svt', 'francais', 'anglais', 'economie']
export const INTERETS = ['informatique', 'ingenierie', 'technologie', 'electronique', 'telecoms', 'industrie', 'mecanique',
  'genie_civil', 'aeronautique', 'sante', 'biologie', 'chimie', 'gestion', 'commerce', 'finance', 'economie', 'recherche']
export const DUREES = [2, 3, 5, 7]
export const STATUTS = ['indifferent', 'public', 'prive']

export const EMPTY: Profile = {
  type_bac: '', moyenne: 15, notes: { maths: 14, physique: 14, svt: 14, francais: 14, anglais: 14, economie: 12 },
  interets: [], villes: [], duree_max: 5, statut: 'indifferent', budget_max: 0,
}
export const DEMOS: Record<string, Profile> = {
  sm: { type_bac: 'sm', moyenne: 16.8, notes: { maths: 17.5, physique: 16, svt: 14, francais: 14.5, anglais: 16, economie: 10 }, interets: ['informatique', 'ingenierie', 'technologie'], villes: ['marrakech', 'casablanca', 'rabat'], duree_max: 5, statut: 'public', budget_max: 0 },
  svt: { type_bac: 'svt', moyenne: 15.5, notes: { maths: 14, physique: 15, svt: 17, francais: 15, anglais: 14, economie: 10 }, interets: ['sante', 'biologie'], villes: ['marrakech', 'casablanca', 'oujda'], duree_max: 7, statut: 'public', budget_max: 0 },
  eco: { type_bac: 'eco', moyenne: 14.2, notes: { maths: 14, physique: 10, svt: 10, francais: 15, anglais: 14.5, economie: 16.5 }, interets: ['gestion', 'commerce', 'finance'], villes: ['marrakech', 'settat', 'casablanca'], duree_max: 5, statut: 'public', budget_max: 0 },
  prive: { type_bac: 'sm', moyenne: 17.2, notes: { maths: 18, physique: 17, svt: 13, francais: 16, anglais: 17.5, economie: 10 }, interets: ['informatique', 'technologie', 'recherche'], villes: ['benguerir', 'ifrane', 'rabat'], duree_max: 5, statut: 'indifferent', budget_max: 100000 },
}

export const MAX_PTS: Composantes = { seuil: 40, matieres: 25, interets: 20, ville: 10, duree: 5 }

const BASE = location.protocol === 'file:' ? 'http://localhost:8080' : ''
async function call<T>(path: string, body?: unknown): Promise<T> {
  const r = await fetch(BASE + path, {
    method: body ? 'POST' : 'GET', headers: { 'Content-Type': 'application/json' }, body: body ? JSON.stringify(body) : undefined,
  })
  if (!r.ok) throw new Error(String(r.status))
  return r.json() as Promise<T>
}
export const api = {
  orienter: (p: Profile) => call<Result>('/api/orienter', p),
  catalogue: () => call<{ formations: Catalog[] }>('/api/formations').then((d) => d.formations),
}
export const prettyCity = (c: string) => c.replace(/_/g, ' ').replace(/\b\w/g, (m) => m.toUpperCase())
