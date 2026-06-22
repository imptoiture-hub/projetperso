import { useState } from 'react'
import Flame from './Flame.jsx'
import { dateKey } from '../lib/daily.js'

// Écran de bienvenue au premier lancement : prénoms et date de début (optionnels).
export default function Onboarding({ onComplete }) {
  const [you, setYou] = useState('')
  const [partner, setPartner] = useState('')
  const [since, setSince] = useState('')

  const today = dateKey()

  function handleSubmit(event) {
    event.preventDefault()
    onComplete({
      you: you.trim(),
      partner: partner.trim(),
      since: since || '',
    })
  }

  return (
    <div className="mx-auto flex min-h-screen max-w-md flex-col justify-center px-5 py-10">
      <div className="animate-fade-up rounded-3xl bg-white/70 p-7 shadow-xl ring-1 ring-white/60 backdrop-blur">
        <div className="mb-5 flex flex-col items-center text-center">
          <Flame className="h-14 w-14" />
          <h1 className="mt-3 font-display text-3xl font-bold text-flame-800">Flamme</h1>
          <p className="mt-2 text-sm leading-relaxed text-flame-900/70">
            Une question ou un petit défi chaque jour pour entretenir la complicité
            de votre couple. Quelques infos pour personnaliser, puis c'est parti.
          </p>
        </div>

        <form onSubmit={handleSubmit} className="space-y-4">
          <div>
            <label htmlFor="you" className="mb-1 block text-sm font-medium text-flame-900/80">
              Votre prénom
            </label>
            <input
              id="you"
              type="text"
              value={you}
              onChange={(e) => setYou(e.target.value)}
              placeholder="Ex. Camille"
              autoComplete="given-name"
              className="w-full rounded-xl border border-flame-200 bg-white/80 px-4 py-2.5 text-flame-900 outline-none transition placeholder:text-flame-900/30 focus:border-flame-400 focus:ring-2 focus:ring-flame-300"
            />
          </div>

          <div>
            <label htmlFor="partner" className="mb-1 block text-sm font-medium text-flame-900/80">
              Le prénom de votre moitié
            </label>
            <input
              id="partner"
              type="text"
              value={partner}
              onChange={(e) => setPartner(e.target.value)}
              placeholder="Ex. Alex"
              className="w-full rounded-xl border border-flame-200 bg-white/80 px-4 py-2.5 text-flame-900 outline-none transition placeholder:text-flame-900/30 focus:border-flame-400 focus:ring-2 focus:ring-flame-300"
            />
          </div>

          <div>
            <label htmlFor="since" className="mb-1 block text-sm font-medium text-flame-900/80">
              Ensemble depuis le <span className="text-flame-900/40">(optionnel)</span>
            </label>
            <input
              id="since"
              type="date"
              value={since}
              max={today}
              onChange={(e) => setSince(e.target.value)}
              className="w-full rounded-xl border border-flame-200 bg-white/80 px-4 py-2.5 text-flame-900 outline-none transition focus:border-flame-400 focus:ring-2 focus:ring-flame-300"
            />
          </div>

          <button
            type="submit"
            className="mt-2 w-full rounded-xl bg-gradient-to-br from-flame-500 to-ember-500 px-4 py-3 text-base font-semibold text-white shadow-lg shadow-flame-500/30 transition hover:brightness-105 active:scale-[0.99]"
          >
            Allumer la flamme 🔥
          </button>
        </form>
      </div>

      <p className="mt-4 text-center text-xs text-flame-900/40">
        Vos informations restent sur cet appareil, rien n'est envoyé en ligne.
      </p>
    </div>
  )
}
