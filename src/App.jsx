import { useEffect, useState } from 'react'
import { useWedding } from './store/wedding.jsx'
import Onboarding from './components/Onboarding.jsx'
import Nav from './components/Nav.jsx'
import Dashboard from './components/Dashboard.jsx'
import Checklist from './components/Checklist.jsx'
import Budget from './components/Budget.jsx'
import Guests from './components/Guests.jsx'
import Vendors from './components/Vendors.jsx'
import Seating from './components/Seating.jsx'
import Schedule from './components/Schedule.jsx'
import WebsiteSection from './components/WebsiteSection.jsx'
import Settings from './components/Settings.jsx'
import PublicSite from './components/PublicSite.jsx'
import { decodeShare, shareTokenFromHash } from './lib/share.js'

// Petit routeur basé sur le hash : permet d'isoler la page publique (#/site)
// du reste de l'application d'organisation.
function useHash() {
  const [hash, setHash] = useState(() => window.location.hash)
  useEffect(() => {
    const onChange = () => setHash(window.location.hash)
    window.addEventListener('hashchange', onChange)
    return () => window.removeEventListener('hashchange', onChange)
  }, [])
  return hash
}

const VIEWS = {
  dashboard: Dashboard,
  checklist: Checklist,
  budget: Budget,
  guests: Guests,
  vendors: Vendors,
  seating: Seating,
  schedule: Schedule,
  site: WebsiteSection,
  settings: Settings,
}

export default function App() {
  const { data } = useWedding()
  const hash = useHash()
  const [section, setSection] = useState('dashboard')

  // Page publique du mariage (plein écran), éventuellement via un lien partagé.
  if (hash.startsWith('#/site')) {
    const token = shareTokenFromHash(hash)
    const shared = token ? decodeShare(token) : null
    return (
      <div className="min-h-screen bg-cream">
        <PublicSite data={shared || undefined} />
        {!token && (
          <a
            href="#"
            className="fixed bottom-5 left-1/2 z-20 -translate-x-1/2 rounded-full bg-ink/80 px-4 py-2 text-sm font-medium text-white shadow-lg backdrop-blur transition hover:bg-ink"
          >
            ← Retour à l’organisation
          </a>
        )}
      </div>
    )
  }

  if (!data.setup) return <Onboarding />

  const View = VIEWS[section] || Dashboard

  return (
    <div className="flex min-h-screen">
      <Nav section={section} setSection={setSection} />
      <main className="min-w-0 flex-1">
        <div className="mx-auto max-w-5xl px-4 py-6 sm:px-6 sm:py-8 lg:px-10">
          <div key={section} className="animate-fade-up">
            <View setSection={setSection} />
          </div>
        </div>
      </main>
    </div>
  )
}
