import { capitalize } from '../lib/daily.js'

const MODES = [
  { key: 'mix', label: 'Surprise' },
  { key: 'question', label: 'Question' },
  { key: 'defi', label: 'Défi' },
]

function ModeToggle({ mode, setMode }) {
  return (
    <div className="flex items-center gap-1 rounded-full bg-flame-100/80 p-1">
      {MODES.map((m) => (
        <button
          key={m.key}
          type="button"
          onClick={() => setMode(m.key)}
          aria-pressed={mode === m.key}
          className={`flex-1 rounded-full px-3 py-1.5 text-sm font-medium transition ${
            mode === m.key
              ? 'bg-white text-flame-700 shadow-sm'
              : 'text-flame-700/70 hover:text-flame-700'
          }`}
        >
          {m.label}
        </button>
      ))}
    </div>
  )
}

function HeartIcon({ filled }) {
  return (
    <svg viewBox="0 0 24 24" className="h-5 w-5" aria-hidden="true">
      <path
        d="M12 21s-7.5-4.6-10-9.2C.4 8.6 2 5 5.4 5c2 0 3.4 1.1 4.6 2.6C11.2 6.1 12.6 5 14.6 5 18 5 19.6 8.6 22 11.8 19.5 16.4 12 21 12 21z"
        fill={filled ? '#e11d48' : 'none'}
        stroke={filled ? '#e11d48' : 'currentColor'}
        strokeWidth="1.8"
        strokeLinejoin="round"
      />
    </svg>
  )
}

export default function DailyCard({
  profile,
  prompt,
  mode,
  setMode,
  dateLabel,
  daysTogether,
  doneToday,
  onDone,
  isFavorite,
  onToggleFavorite,
  onShuffle,
  isOverride,
  onBackToToday,
}) {
  const typeLabel = prompt.type === 'question' ? 'Question du jour' : 'Défi du jour'
  const names = [profile?.you, profile?.partner].filter(Boolean).join(' & ')

  return (
    <section className="animate-fade-up">
      <div className="mb-4 flex flex-wrap items-center justify-between gap-2">
        <p className="text-sm font-medium text-flame-900/60">{capitalize(dateLabel)}</p>
        {names && (
          <span className="rounded-full bg-white/60 px-3 py-1 text-xs font-medium text-flame-800 ring-1 ring-white/70">
            💞 {names}
            {typeof daysTogether === 'number' && ` · ${daysTogether} jours ensemble`}
          </span>
        )}
      </div>

      <ModeToggle mode={mode} setMode={setMode} />

      <article
        key={prompt.id}
        className="mt-4 animate-pop rounded-3xl bg-white/75 p-6 shadow-xl ring-1 ring-white/60 backdrop-blur sm:p-8"
      >
        <div className="mb-4 flex items-center gap-2">
          <span
            className={`rounded-full px-3 py-1 text-xs font-semibold uppercase tracking-wide ${
              prompt.type === 'question'
                ? 'bg-flame-100 text-flame-700'
                : 'bg-ember-400/15 text-ember-600'
            }`}
          >
            {typeLabel}
          </span>
          <span className="rounded-full bg-flame-50 px-3 py-1 text-xs font-medium text-flame-700/80 ring-1 ring-flame-100">
            {prompt.theme}
          </span>
        </div>

        <p className="font-display text-2xl font-semibold leading-snug text-flame-900 sm:text-3xl">
          {prompt.text}
        </p>

        <div className="mt-7 flex items-center gap-2">
          <button
            type="button"
            onClick={onDone}
            disabled={doneToday}
            className={`flex-1 rounded-xl px-4 py-3 text-base font-semibold shadow-lg transition active:scale-[0.99] ${
              doneToday
                ? 'cursor-default bg-flame-100 text-flame-700 shadow-none'
                : 'bg-gradient-to-br from-flame-500 to-ember-500 text-white shadow-flame-500/30 hover:brightness-105'
            }`}
          >
            {doneToday ? 'Entretenue aujourd’hui 💛' : 'C’est fait ✓'}
          </button>

          <button
            type="button"
            onClick={onToggleFavorite}
            aria-pressed={isFavorite}
            aria-label={isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris'}
            className="grid h-12 w-12 place-items-center rounded-xl bg-white text-flame-700/70 shadow-sm ring-1 ring-flame-100 transition hover:text-ember-500 active:scale-95"
          >
            <HeartIcon filled={isFavorite} />
          </button>
        </div>

        <div className="mt-4 flex items-center justify-between text-sm">
          <button
            type="button"
            onClick={onShuffle}
            className="font-medium text-flame-700 underline-offset-2 hover:underline"
          >
            🔀 Découvrir une autre
          </button>
          {isOverride && (
            <button
              type="button"
              onClick={onBackToToday}
              className="font-medium text-flame-900/50 underline-offset-2 hover:underline"
            >
              Revenir à aujourd'hui
            </button>
          )}
        </div>
      </article>

      <p className="mt-4 text-center text-sm text-flame-900/50">
        Prenez un instant tous les deux, puis marquez « C'est fait » pour garder
        votre flamme allumée. 🔥
      </p>
    </section>
  )
}
