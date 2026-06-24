import { useState } from 'react'
import { useWedding } from '../store/wedding.jsx'
import { Button } from './ui.jsx'

// Écran d'accueil et de première configuration du mariage.
export default function Onboarding() {
  const { initWedding } = useWedding()
  const [form, setForm] = useState({
    a: '',
    b: '',
    date: '',
    venue: '',
    city: '',
    budgetTarget: 20000,
    guestsTarget: 100,
  })

  const set = (key) => (e) => setForm((f) => ({ ...f, [key]: e.target.value }))
  const ready = form.a.trim() && form.b.trim()

  function submit(e) {
    e.preventDefault()
    if (!ready) return
    initWedding({
      couple: { a: form.a.trim(), b: form.b.trim() },
      date: form.date,
      venue: form.venue.trim(),
      city: form.city.trim(),
      budgetTarget: Number(form.budgetTarget) || 0,
      guestsTarget: Number(form.guestsTarget) || 0,
    })
  }

  return (
    <div className="flex min-h-screen items-center justify-center px-4 py-10">
      <div className="animate-fade-up w-full max-w-xl">
        <div className="mb-8 text-center">
          <div className="mb-3 inline-flex h-16 w-16 items-center justify-center rounded-full bg-white shadow-soft">
            <Rings />
          </div>
          <p className="font-script text-3xl text-blush-500">Jour J</p>
          <h1 className="mt-2 font-display text-4xl font-semibold text-ink sm:text-5xl">
            Organisez votre mariage de A à Z
          </h1>
          <p className="mx-auto mt-3 max-w-md text-sm text-ink/55">
            Rétroplanning, budget, invités, prestataires, plan de table, déroulé et même
            le site internet de votre mariage — le tout au même endroit, et 100 % privé.
          </p>
        </div>

        <form
          onSubmit={submit}
          className="space-y-5 rounded-2xl border border-blush-100 bg-white/85 p-6 shadow-card backdrop-blur-sm sm:p-8"
        >
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label className="label">Premier prénom</label>
              <input className="field" placeholder="Camille" value={form.a} onChange={set('a')} />
            </div>
            <div>
              <label className="label">Second prénom</label>
              <input className="field" placeholder="Alex" value={form.b} onChange={set('b')} />
            </div>
          </div>

          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label className="label">Date du mariage</label>
              <input type="date" className="field" value={form.date} onChange={set('date')} />
              <p className="mt-1 text-xs text-ink/40">Modifiable à tout moment.</p>
            </div>
            <div>
              <label className="label">Ville</label>
              <input className="field" placeholder="Annecy" value={form.city} onChange={set('city')} />
            </div>
          </div>

          <div>
            <label className="label">Lieu de réception (si déjà choisi)</label>
            <input
              className="field"
              placeholder="Domaine des Oliviers"
              value={form.venue}
              onChange={set('venue')}
            />
          </div>

          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label className="label">Budget prévu (€)</label>
              <input
                type="number"
                min="0"
                step="500"
                className="field"
                value={form.budgetTarget}
                onChange={set('budgetTarget')}
              />
            </div>
            <div>
              <label className="label">Nombre d’invités estimé</label>
              <input
                type="number"
                min="0"
                step="5"
                className="field"
                value={form.guestsTarget}
                onChange={set('guestsTarget')}
              />
            </div>
          </div>

          <Button type="submit" disabled={!ready} className="w-full py-3 text-base">
            Commencer l’organisation ✨
          </Button>
          {!ready && (
            <p className="text-center text-xs text-ink/40">
              Renseignez au moins vos deux prénoms pour démarrer.
            </p>
          )}
          <p className="text-center text-xs text-ink/40">
            Vos données restent sur cet appareil, rien n’est envoyé en ligne.
          </p>
        </form>
      </div>
    </div>
  )
}

function Rings() {
  return (
    <svg width="36" height="36" viewBox="0 0 64 64" fill="none">
      <circle cx="25" cy="40" r="15" stroke="#a86068" strokeWidth="4" />
      <circle cx="39" cy="40" r="15" stroke="#c29c4a" strokeWidth="4" />
      <path d="M39 9 33 18h12z" fill="#c29c4a" />
    </svg>
  )
}
