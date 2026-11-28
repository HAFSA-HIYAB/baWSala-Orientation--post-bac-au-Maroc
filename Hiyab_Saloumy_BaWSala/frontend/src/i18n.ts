import i18n from 'i18next'
import { initReactI18next } from 'react-i18next'

const cityFr: Record<string, string> = {
  marrakech: 'Marrakech', casablanca: 'Casablanca', rabat: 'Rabat', agadir: 'Agadir', fes: 'Fès', tanger: 'Tanger', settat: 'Settat',
  meknes: 'Meknès', safi: 'Safi', benguerir: 'Benguerir', oujda: 'Oujda', kenitra: 'Kénitra', tetouan: 'Tétouan', el_jadida: 'El Jadida',
  beni_mellal: 'Béni Mellal', laayoune: 'Laâyoune', khouribga: 'Khouribga', mohammedia: 'Mohammedia', ouarzazate: 'Ouarzazate',
  dakhla: 'Dakhla', al_hoceima: 'Al Hoceïma', essaouira: 'Essaouira', nador: 'Nador', errachidia: 'Errachidia', ifrane: 'Ifrane', guelmim: 'Guelmim',
}
const cityAr: Record<string, string> = {
  marrakech: 'مراكش', casablanca: 'الدار البيضاء', rabat: 'الرباط', agadir: 'أكادير', fes: 'فاس', tanger: 'طنجة', settat: 'سطات',
  meknes: 'مكناس', safi: 'آسفي', benguerir: 'بنجرير', oujda: 'وجدة', kenitra: 'القنيطرة', tetouan: 'تطوان', el_jadida: 'الجديدة',
  beni_mellal: 'بني ملال', laayoune: 'العيون', khouribga: 'خريبكة', mohammedia: 'المحمدية', ouarzazate: 'ورزازات',
  dakhla: 'الداخلة', al_hoceima: 'الحسيمة', essaouira: 'الصويرة', nador: 'الناظور', errachidia: 'الراشيدية', ifrane: 'إفران', guelmim: 'كلميم',
}

const fr = {
  tagline: 'Orientation après le bac', hero1: 'Trouve ta voie après le bac', hero2: 'BaWSala analyse ton profil, te propose les meilleures formations du Maroc et t’explique chaque choix, étape par étape.',
  start: 'Commencer', demos: 'Essayer un profil exemple', formations: 'formations', cities: 'villes', rules: 'critères', explained: 'choix expliqués',
  offline: 'Le moteur Prolog ne répond pas. Lance lancer_serveur.bat puis ouvre http://localhost:8080.',
  f: { bac: 'Ton bac', avg: 'Moyenne générale', notes: 'Notes par matière', interests: 'Ce qui te plaît', cities: 'Villes possibles', citiesHint: 'La première touchée est ton premier choix.',
    search: 'Rechercher une ville', all: 'Tout', none: 'Aucune', duration: 'Durée maximale des études', status: 'Type d’établissement', budget: 'Budget annuel maximal',
    submit: 'Découvrir mon Top 5', loading: 'Analyse en cours…', reset: 'Réinitialiser', eBac: 'Choisis ton bac.', eInt: 'Choisis au moins un domaine.', eCity: 'Choisis au moins une ville.', years: 'ans' },
  r: { title: 'Tes 5 formations', summary: '{{a}} formation(s) possible(s) sur {{t}}.', all: 'Toutes', details: 'Voir le détail', print: 'Imprimer', edit: 'Modifier mon profil',
    discarded: 'Formations écartées', noneDiscarded: 'Aucune formation écartée.', empty: 'Aucune formation dans cette catégorie.', perYear: 'DH/an' },
  cat: { ambitieux: 'Ambitieux', realiste: 'Réaliste', sur: 'Sûr' },
  catHint: { ambitieux: 'Moyenne proche du seuil ou en dessous : à tenter, avec un plan B.', realiste: 'Moyenne au-dessus du seuil avec une marge correcte.', sur: 'Marge confortable ou accès ouvert : bonne option de sécurité.' },
  d: { why: 'Pourquoi ?', radar: 'Radar', proof: 'Comment ? (preuve)', summary: 'En résumé', reasons: 'Raisons', risks: 'Points de vigilance', noRisk: 'Aucun risque majeur.', alt: 'Si ça ne marche pas', careers: 'Débouchés',
    fit: 'Adéquation par critère', notesRadar: 'Tes notes et le niveau attendu', expected: 'Niveau attendu (seuil)', yours: 'Tes notes',
    t: { root: 'Conclusion', filters: 'Filtres éliminatoires', ok: 'validé', score: 'Calcul du score', cat: 'Catégorie', marge: 'Marge = moyenne − seuil', risks: 'Risques détectés',
      bac: 'Bac accepté', statut: 'Statut respecté', budget: 'Frais dans le budget', seuil: 'Moyenne vs seuil', matieres: 'Matières clés', interets: 'Centres d’intérêt', ville: 'Ville', duree: 'Durée' } },
  mode: { concours: 'Concours', dossier: 'Sur dossier', dossier_entretien: 'Dossier + entretien', acces_ouvert: 'Accès ouvert' },
  bac: { sm: 'Sciences Maths', spc: 'Sciences Physiques', svt: 'SVT', eco: 'Sciences Éco', tgc: 'Gestion & Compta', stm: 'Sciences Méca.', ste: 'Sciences Élec.', lettres: 'Lettres' },
  mat: { maths: 'Maths', physique: 'Physique-Chimie', svt: 'SVT', francais: 'Français', anglais: 'Anglais', economie: 'Économie' },
  int: { informatique: 'Informatique & IA', ingenierie: 'Ingénierie', technologie: 'Technologies', electronique: 'Électronique', telecoms: 'Télécoms', industrie: 'Industrie', mecanique: 'Mécanique', genie_civil: 'Génie civil', aeronautique: 'Aéronautique', sante: 'Santé & médecine', biologie: 'Biologie', chimie: 'Chimie', gestion: 'Gestion', commerce: 'Commerce', finance: 'Finance', economie: 'Économie', recherche: 'Recherche' },
  stat: { indifferent: 'Peu importe', public: 'Public', prive: 'Privé' },
  demo: { sm: 'Bac SM · ingénierie', svt: 'Bac SVT · santé', eco: 'Bac Éco · commerce', prive: 'Bac SM · privé & IA' },
  city: cityFr,
  note: 'Outil d’aide à la décision : il ne remplace pas les plateformes officielles ni un conseiller d’orientation.',
}
const ar: typeof fr = {
  tagline: 'التوجيه بعد الباكالوريا', hero1: 'اكتشف مسارك بعد الباكالوريا', hero2: 'بوصلة تحلل ملفك وتقترح عليك أفضل التكوينات في المغرب وتشرح لك كل اختيار خطوة بخطوة.',
  start: 'ابدأ', demos: 'جرّب ملفاً تجريبياً', formations: 'تكوين', cities: 'مدينة', rules: 'معيار', explained: 'اختيار مشروح',
  offline: 'محرك Prolog لا يستجيب. شغّل lancer_serveur.bat ثم افتح http://localhost:8080',
  f: { bac: 'شعبتك', avg: 'المعدل العام', notes: 'النقط حسب المادة', interests: 'ما يعجبك', cities: 'المدن الممكنة', citiesHint: 'أول مدينة تختارها هي اختيارك الأول.',
    search: 'ابحث عن مدينة', all: 'الكل', none: 'لا شيء', duration: 'أقصى مدة للدراسة', status: 'نوع المؤسسة', budget: 'أقصى ميزانية سنوية',
    submit: 'اكتشف أفضل 5 تكوينات', loading: 'جارٍ التحليل…', reset: 'إعادة التعيين', eBac: 'اختر شعبتك.', eInt: 'اختر مجالاً واحداً على الأقل.', eCity: 'اختر مدينة واحدة على الأقل.', years: 'سنوات' },
  r: { title: 'تكويناتك الخمسة', summary: '{{a}} تكوين ممكن من أصل {{t}}.', all: 'الكل', details: 'عرض التفاصيل', print: 'طباعة', edit: 'تعديل ملفي',
    discarded: 'التكوينات المستبعدة', noneDiscarded: 'لا توجد تكوينات مستبعدة.', empty: 'لا توجد تكوينات في هذه الفئة.', perYear: 'درهم/سنة' },
  cat: { ambitieux: 'طموح', realiste: 'واقعي', sur: 'مضمون' },
  catHint: { ambitieux: 'معدلك قريب من العتبة أو دونها: جرّب مع خطة بديلة.', realiste: 'معدلك فوق العتبة بهامش معقول.', sur: 'هامش مريح أو ولوج مفتوح: خيار آمن.' },
  d: { why: 'لماذا؟', radar: 'الرادار', proof: 'كيف؟ (البرهان)', summary: 'الخلاصة', reasons: 'الأسباب', risks: 'نقاط الانتباه', noRisk: 'لا مخاطر مهمة.', alt: 'في حال عدم القبول', careers: 'الآفاق المهنية',
    fit: 'الملاءمة حسب المعيار', notesRadar: 'نقطك والمستوى المطلوب', expected: 'المستوى المطلوب (العتبة)', yours: 'نقطك',
    t: { root: 'الخلاصة', filters: 'المرشحات الإقصائية', ok: 'مستوفى', score: 'احتساب النقطة', cat: 'الفئة', marge: 'الهامش = المعدل − العتبة', risks: 'المخاطر المرصودة',
      bac: 'الشعبة مقبولة', statut: 'نوع المؤسسة محترم', budget: 'المصاريف ضمن الميزانية', seuil: 'المعدل مقابل العتبة', matieres: 'المواد الأساسية', interets: 'الميول', ville: 'المدينة', duree: 'المدة' } },
  mode: { concours: 'مباراة', dossier: 'دراسة الملف', dossier_entretien: 'ملف + مقابلة', acces_ouvert: 'ولوج مفتوح' },
  bac: { sm: 'علوم رياضية', spc: 'علوم فيزيائية', svt: 'علوم الحياة والأرض', eco: 'علوم اقتصادية', tgc: 'تقني التدبير والمحاسبة', stm: 'علوم وتكنولوجيات ميكانيكية', ste: 'علوم وتكنولوجيات كهربائية', lettres: 'الآداب' },
  mat: { maths: 'الرياضيات', physique: 'الفيزياء والكيمياء', svt: 'علوم الحياة والأرض', francais: 'الفرنسية', anglais: 'الإنجليزية', economie: 'الاقتصاد' },
  int: { informatique: 'المعلوميات والذكاء الاصطناعي', ingenierie: 'الهندسة', technologie: 'التكنولوجيا', electronique: 'الإلكترونيات', telecoms: 'الاتصالات', industrie: 'الصناعة', mecanique: 'الميكانيك', genie_civil: 'الهندسة المدنية', aeronautique: 'الطيران', sante: 'الصحة والطب', biologie: 'البيولوجيا', chimie: 'الكيمياء', gestion: 'التدبير', commerce: 'التجارة', finance: 'المالية', economie: 'الاقتصاد', recherche: 'البحث العلمي' },
  stat: { indifferent: 'لا يهم', public: 'عمومي', prive: 'خاص' },
  demo: { sm: 'علوم رياضية · هندسة', svt: 'علوم الحياة · صحة', eco: 'اقتصاد · تجارة', prive: 'علوم رياضية · خاص وذكاء اصطناعي' },
  city: cityAr,
  note: 'أداة مساعدة على اتخاذ القرار: لا تعوّض المنصات الرسمية ولا مستشار التوجيه.',
}

i18n.use(initReactI18next).init({
  resources: { fr: { translation: fr }, ar: { translation: ar } },
  lng: localStorage.getItem('lang') || 'fr', fallbackLng: 'fr', interpolation: { escapeValue: false },
})
export default i18n
