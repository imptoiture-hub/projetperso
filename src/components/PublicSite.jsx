import { useMemo } from 'react'
import { useWedding } from '../store/wedding.jsx'
import { daysUntil, formatLongDate, capitalize } from '../lib/date.js'

// Page publique du mariage, telle que la verront les invités.
// Sert à l'aperçu (données du contexte) comme au plein écran / lien partagé
// (données passées en prop). Lit le contexte par défaut.
export default function PublicSite({ embedded = false, data: override = null }) {
  const ctx = useWedding()
  const data = override || ctx.data
  const { site, couple, date, venue, city } = data
  const names = [couple.a, couple.b].filter(Boolean).join(' & ') || 'Nos noces'
  const days = daysUntil(date)

  const moments = useMemo(
    () => [...data.schedule].sort((a, b) => (a.time || '').localeCompare(b.time || '')),
    [data.schedule],
  )

  const email = site.rsvpContact?.includes('@') ? site.rsvpContact.trim() : null

  return (
    <div className={embedded ? '' : 'min-h-screen'}>
      {/* Hero */}
      <header className="relative overflow-hidden bg-gradient-to-b from-blush-100 to-cream px-6 py-16 text-center sm:py-24">
        <p className="font-display text-sm uppercase tracking-[0.3em] text-blush-500">
          {site.title || 'Nous nous marions'}
        </p>
        <h1 className="mt-4 font-script text-6xl text-blush-600 sm:text-7xl">{names}</h1>
        {date && (
          <p className="mt-5 font-display text-2xl text-ink sm:text-3xl">
            {capitalize(formatLongDate(date))}
          </p>
        )}
        {(venue || city) && (
          <p className="mt-1 text-sm uppercase tracking-widest text-ink/55">
            {[venue, city].filter(Boolean).join(' · ')}
          </p>
        )}
        {site.showCountdown && days != null && days > 0 && (
          <div className="mt-8 inline-flex items-baseline gap-2 rounded-full bg-white/70 px-6 py-3 shadow-sm">
            <span className="font-display text-3xl font-semibold text-blush-600">{days}</span>
            <span className="text-sm text-ink/60">jour{days > 1 ? 's' : ''} avant le grand jour</span>
          </div>
        )}
        {site.showCountdown && days === 0 && (
          <p className="mt-8 font-script text-4xl text-blush-600">C’est aujourd’hui !</p>
        )}
      </header>

      <main className="mx-auto max-w-2xl space-y-14 px-6 py-14">
        {site.message && (
          <Section>
            <p className="whitespace-pre-line text-center font-display text-2xl leading-relaxed text-ink/80">
              {site.message}
            </p>
          </Section>
        )}

        {site.story && (
          <Section title="Notre histoire">
            <p className="whitespace-pre-line text-center leading-relaxed text-ink/70">{site.story}</p>
          </Section>
        )}

        {(site.ceremony || site.reception) && (
          <Section title="Le programme">
            <div className="grid grid-cols-1 gap-5 sm:grid-cols-2">
              {site.ceremony && <InfoCard icon="💍" title="Cérémonie" text={site.ceremony} />}
              {site.reception && <InfoCard icon="🥂" title="Réception" text={site.reception} />}
            </div>
          </Section>
        )}

        {site.showSchedule && moments.length > 0 && (
          <Section title="Déroulé de la journée">
            <ol className="mx-auto max-w-md space-y-4">
              {moments.map((m) => (
                <li key={m.id} className="flex gap-4">
                  <span className="w-14 shrink-0 text-right font-display text-lg font-semibold text-blush-600">
                    {m.time}
                  </span>
                  <span className="border-l-2 border-blush-200 pl-4 text-ink/75">
                    <span className="font-medium text-ink">{m.title}</span>
                    {m.note && <span className="block text-sm text-ink/55">{m.note}</span>}
                  </span>
                </li>
              ))}
            </ol>
          </Section>
        )}

        {(site.practical || site.dressCode) && (
          <Section title="Informations pratiques">
            <div className="space-y-4 text-center text-ink/70">
              {site.dressCode && (
                <p>
                  <span className="font-semibold text-ink">Dress code · </span>
                  {site.dressCode}
                </p>
              )}
              {site.practical && <p className="whitespace-pre-line leading-relaxed">{site.practical}</p>}
            </div>
          </Section>
        )}

        <Section title="Réponse souhaitée">
          <div className="text-center">
            <p className="text-ink/70">
              {site.rsvpNote ||
                'Merci de nous confirmer votre présence afin que nous puissions tout préparer.'}
            </p>
            {site.rsvpContact && (
              <p className="mt-4">
                {email ? (
                  <a
                    href={`mailto:${email}?subject=${encodeURIComponent('RSVP — ' + names)}`}
                    className="inline-flex items-center gap-2 rounded-full bg-blush-500 px-6 py-3 text-sm font-medium text-white shadow-sm transition hover:bg-blush-600"
                  >
                    Confirmer ma présence
                  </a>
                ) : (
                  <span className="font-medium text-ink">{site.rsvpContact}</span>
                )}
              </p>
            )}
          </div>
        </Section>
      </main>

      <footer className="border-t border-blush-100 px-6 py-8 text-center">
        <p className="font-script text-3xl text-blush-500">{names}</p>
        <p className="mt-1 text-xs uppercase tracking-widest text-ink/40">
          Avec amour · {date ? formatLongDate(date) : 'à très bientôt'}
        </p>
      </footer>
    </div>
  )
}

function Section({ title, children }) {
  return (
    <section className="animate-fade-up">
      {title && (
        <h2 className="mb-6 text-center font-display text-3xl font-semibold text-ink">
          <span className="mx-auto block">{title}</span>
          <span className="mx-auto mt-2 block h-px w-16 bg-gold-400" />
        </h2>
      )}
      {children}
    </section>
  )
}

function InfoCard({ icon, title, text }) {
  return (
    <div className="rounded-2xl border border-blush-100 bg-white/70 p-6 text-center">
      <div className="text-3xl">{icon}</div>
      <h3 className="mt-2 font-display text-xl font-semibold text-ink">{title}</h3>
      <p className="mt-1 whitespace-pre-line text-sm leading-relaxed text-ink/65">{text}</p>
    </div>
  )
}
