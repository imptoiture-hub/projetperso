import Flame from './Flame.jsx'

function HeartIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-5 w-5" aria-hidden="true">
      <path
        d="M12 21s-7.5-4.6-10-9.2C.4 8.6 2 5 5.4 5c2 0 3.4 1.1 4.6 2.6C11.2 6.1 12.6 5 14.6 5 18 5 19.6 8.6 22 11.8 19.5 16.4 12 21 12 21z"
        fill="#e11d48"
        stroke="#e11d48"
        strokeWidth="1.8"
        strokeLinejoin="round"
      />
    </svg>
  )
}

export default function Favorites({ items, onRemove }) {
  if (items.length === 0) {
    return (
      <section className="animate-fade-up mt-10 flex flex-col items-center text-center">
        <Flame className="h-12 w-12" animate={false} />
        <h2 className="mt-3 font-display text-xl font-semibold text-flame-800">
          Aucun favori pour l'instant
        </h2>
        <p className="mt-2 max-w-xs text-sm text-flame-900/60">
          Touchez le cœur sur une question ou un défi pour le garder ici et y
          revenir quand vous voulez.
        </p>
      </section>
    )
  }

  return (
    <section className="animate-fade-up space-y-3">
      <h2 className="font-display text-lg font-semibold text-flame-800">
        Vos moments favoris
      </h2>
      {items.map((p) => (
        <article
          key={p.id}
          className="flex items-start gap-3 rounded-2xl bg-white/70 p-4 shadow-sm ring-1 ring-white/60 backdrop-blur"
        >
          <div className="min-w-0 flex-1">
            <span
              className={`mb-1 inline-block rounded-full px-2.5 py-0.5 text-[11px] font-semibold uppercase tracking-wide ${
                p.type === 'question'
                  ? 'bg-flame-100 text-flame-700'
                  : 'bg-ember-400/15 text-ember-600'
              }`}
            >
              {p.type === 'question' ? 'Question' : 'Défi'} · {p.theme}
            </span>
            <p className="text-flame-900">{p.text}</p>
          </div>
          <button
            type="button"
            onClick={() => onRemove(p.id)}
            aria-label="Retirer des favoris"
            className="grid h-9 w-9 shrink-0 place-items-center rounded-lg text-ember-500 transition hover:bg-ember-400/10 active:scale-95"
          >
            <HeartIcon />
          </button>
        </article>
      ))}
    </section>
  )
}
