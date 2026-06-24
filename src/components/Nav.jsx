import { useWedding } from '../store/wedding.jsx'
import { daysUntil } from '../lib/date.js'

// Les sections de l'application, dans l'ordre de la barre de navigation.
export const SECTIONS = [
  { key: 'dashboard', label: 'Tableau de bord', icon: '🏠' },
  { key: 'checklist', label: 'Rétroplanning', icon: '✅' },
  { key: 'budget', label: 'Budget', icon: '💶' },
  { key: 'guests', label: 'Invités', icon: '💌' },
  { key: 'vendors', label: 'Prestataires', icon: '🤝' },
  { key: 'seating', label: 'Plan de table', icon: '🪑' },
  { key: 'schedule', label: 'Déroulé du jour J', icon: '⏱️' },
  { key: 'site', label: 'Site du mariage', icon: '🌐' },
  { key: 'settings', label: 'Réglages', icon: '⚙️' },
]

export default function Nav({ section, setSection }) {
  const { data } = useWedding()
  const days = daysUntil(data.date)
  const coupleLabel = [data.couple.a, data.couple.b].filter(Boolean).join(' & ')

  return (
    <>
      {/* Barre latérale (écrans larges) */}
      <aside className="sticky top-0 hidden h-screen w-64 shrink-0 flex-col border-r border-blush-100 bg-white/60 px-4 py-6 backdrop-blur-sm lg:flex">
        <div className="mb-6 px-2">
          <p className="font-script text-2xl text-blush-500">Jour J</p>
          <p className="truncate font-display text-lg font-semibold text-ink">{coupleLabel}</p>
          {days != null && (
            <p className="text-xs text-ink/50">
              {days > 0
                ? `J − ${days}`
                : days === 0
                  ? "C’est aujourd’hui ! 🎉"
                  : `Marié·es depuis ${-days} j`}
            </p>
          )}
        </div>

        <nav className="flex flex-1 flex-col gap-1">
          {SECTIONS.map((s) => (
            <button
              key={s.key}
              type="button"
              onClick={() => setSection(s.key)}
              className={`flex items-center gap-3 rounded-xl px-3 py-2.5 text-left text-sm font-medium transition ${
                section === s.key
                  ? 'bg-blush-500 text-white shadow-sm'
                  : 'text-ink/70 hover:bg-blush-50'
              }`}
            >
              <span className="text-base">{s.icon}</span>
              {s.label}
            </button>
          ))}
        </nav>

        <a
          href="#/site"
          className="mt-4 flex items-center justify-center gap-2 rounded-xl border border-blush-200 bg-white px-3 py-2.5 text-sm font-medium text-blush-600 transition hover:bg-blush-50"
        >
          👀 Aperçu du site invités
        </a>
      </aside>

      {/* En-tête + onglets (mobile / tablette) */}
      <div className="sticky top-0 z-30 border-b border-blush-100 bg-cream/90 backdrop-blur-sm lg:hidden">
        <div className="flex items-center justify-between px-4 py-3">
          <div>
            <p className="font-script text-xl leading-none text-blush-500">Jour J</p>
            <p className="font-display text-base font-semibold leading-tight text-ink">
              {coupleLabel}
            </p>
          </div>
          {days != null && days >= 0 && (
            <span className="rounded-full bg-blush-500 px-3 py-1 text-xs font-semibold text-white">
              {days === 0 ? 'Jour J 🎉' : `J − ${days}`}
            </span>
          )}
        </div>
        <nav className="no-scrollbar flex gap-1 overflow-x-auto px-3 pb-2">
          {SECTIONS.map((s) => (
            <button
              key={s.key}
              type="button"
              onClick={() => setSection(s.key)}
              className={`flex shrink-0 items-center gap-1.5 rounded-full px-3 py-1.5 text-sm font-medium transition ${
                section === s.key
                  ? 'bg-blush-500 text-white'
                  : 'bg-white/70 text-ink/60 ring-1 ring-inset ring-blush-100'
              }`}
            >
              <span>{s.icon}</span>
              <span className="whitespace-nowrap">{s.label}</span>
            </button>
          ))}
        </nav>
      </div>
    </>
  )
}
