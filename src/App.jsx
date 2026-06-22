import { useEffect, useMemo, useState } from 'react'
import Header from './components/Header.jsx'
import Onboarding from './components/Onboarding.jsx'
import DailyCard from './components/DailyCard.jsx'
import Favorites from './components/Favorites.jsx'
import { useLocalStorage } from './hooks/useLocalStorage.js'
import { poolForMode, getPromptById } from './data/prompts.js'
import { dateKey, dailyIndex, daysApart, daysSince, formatLongDate } from './lib/daily.js'

const DEFAULT_PROGRESS = { streak: 0, best: 0, total: 0, lastDoneKey: '' }

export default function App() {
  const [profile, setProfile] = useLocalStorage('flamme.profile', null)
  const [mode, setMode] = useLocalStorage('flamme.mode', 'mix')
  const [progress, setProgress] = useLocalStorage('flamme.progress', DEFAULT_PROGRESS)
  const [favorites, setFavorites] = useLocalStorage('flamme.favorites', [])
  const [view, setView] = useState('today')
  const [override, setOverride] = useState(null)
  const [toast, setToast] = useState(null)

  useEffect(() => {
    if (!toast) return undefined
    const timer = setTimeout(() => setToast(null), 2600)
    return () => clearTimeout(timer)
  }, [toast])

  const todayK = dateKey()
  const dateLabel = useMemo(() => formatLongDate(), [])

  const pool = useMemo(() => poolForMode(mode), [mode])
  const dailyPrompt = useMemo(() => pool[dailyIndex(pool.length)], [pool])
  const activePrompt = (override && getPromptById(override)) || dailyPrompt

  const doneToday = progress.lastDoneKey === todayK
  const liveStreak =
    progress.lastDoneKey && (daysApart(progress.lastDoneKey, todayK) ?? 99) <= 1
      ? progress.streak
      : 0
  const daysTogether = profile?.since ? daysSince(profile.since) : null

  function changeMode(next) {
    setMode(next)
    setOverride(null)
  }

  function handleDone() {
    if (progress.lastDoneKey === todayK) return
    const consecutive = daysApart(progress.lastDoneKey, todayK) === 1
    const newStreak = consecutive ? (progress.streak || 0) + 1 : 1
    setProgress({
      streak: newStreak,
      best: Math.max(progress.best || 0, newStreak),
      total: (progress.total || 0) + 1,
      lastDoneKey: todayK,
    })
    setToast(
      newStreak > 1
        ? `Bravo ! ${newStreak} jours d'affilée 🔥`
        : 'Flamme entretenue 🔥 À demain !',
    )
  }

  function handleShuffle() {
    if (pool.length <= 1) return
    let next = activePrompt
    while (next.id === activePrompt.id) {
      next = pool[Math.floor(Math.random() * pool.length)]
    }
    setOverride(next.id)
  }

  function toggleFavorite(id) {
    setFavorites((prev) => (prev.includes(id) ? prev.filter((x) => x !== id) : [id, ...prev]))
  }

  const favoriteItems = useMemo(() => favorites.map(getPromptById).filter(Boolean), [favorites])

  function resetProfile() {
    if (window.confirm('Réinitialiser vos infos et recommencer la configuration ?')) {
      setProfile(null)
      setView('today')
      setOverride(null)
    }
  }

  if (!profile) {
    return <Onboarding onComplete={setProfile} />
  }

  return (
    <div className="min-h-screen">
      <Header
        view={view}
        setView={setView}
        streak={liveStreak}
        favoritesCount={favorites.length}
      />

      <main className="mx-auto max-w-2xl px-4 pb-16 pt-6">
        {view === 'today' ? (
          <DailyCard
            profile={profile}
            prompt={activePrompt}
            mode={mode}
            setMode={changeMode}
            dateLabel={dateLabel}
            daysTogether={daysTogether}
            doneToday={doneToday}
            onDone={handleDone}
            isFavorite={favorites.includes(activePrompt.id)}
            onToggleFavorite={() => toggleFavorite(activePrompt.id)}
            onShuffle={handleShuffle}
            isOverride={Boolean(override)}
            onBackToToday={() => setOverride(null)}
          />
        ) : (
          <Favorites items={favoriteItems} onRemove={toggleFavorite} />
        )}

        <footer className="mt-12 text-center">
          <button
            type="button"
            onClick={resetProfile}
            className="text-xs text-flame-900/40 underline-offset-2 transition hover:text-flame-900/60 hover:underline"
          >
            Réinitialiser nos infos
          </button>
        </footer>
      </main>

      {toast && (
        <div className="pointer-events-none fixed inset-x-0 bottom-6 z-20 flex justify-center px-4">
          <div className="animate-pop rounded-full bg-flame-800 px-5 py-2.5 text-sm font-medium text-white shadow-xl">
            {toast}
          </div>
        </div>
      )}
    </div>
  )
}
