import Flame from './Flame.jsx'

function Tab({ active, onClick, children }) {
  return (
    <button
      type="button"
      onClick={onClick}
      className={`rounded-full px-3.5 py-1.5 text-sm font-medium transition ${
        active
          ? 'bg-white text-flame-700 shadow-sm'
          : 'text-flame-700/70 hover:text-flame-700'
      }`}
    >
      {children}
    </button>
  )
}

export default function Header({ view, setView, streak, favoritesCount }) {
  return (
    <header className="sticky top-0 z-10 border-b border-white/40 bg-white/50 backdrop-blur-md">
      <div className="mx-auto flex max-w-2xl items-center justify-between gap-3 px-4 py-3">
        <button
          type="button"
          onClick={() => setView('today')}
          className="flex items-center gap-2"
          aria-label="Accueil"
        >
          <Flame className="h-7 w-7" />
          <span className="font-display text-xl font-bold tracking-tight text-flame-800">
            Flamme
          </span>
        </button>

        <div className="flex items-center gap-2">
          <nav className="flex items-center gap-1 rounded-full bg-flame-100/70 p-1">
            <Tab active={view === 'today'} onClick={() => setView('today')}>
              Aujourd'hui
            </Tab>
            <Tab active={view === 'favorites'} onClick={() => setView('favorites')}>
              Favoris{favoritesCount > 0 ? ` · ${favoritesCount}` : ''}
            </Tab>
          </nav>

          <span
            className="flex items-center gap-1 rounded-full bg-gradient-to-br from-flame-500 to-ember-500 px-2.5 py-1.5 text-sm font-semibold text-white shadow-sm"
            title="Jours d'affilée où vous avez entretenu la flamme"
          >
            <span aria-hidden="true">🔥</span>
            <span>{streak}</span>
          </span>
        </div>
      </div>
    </header>
  )
}
