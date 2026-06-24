import { useMemo } from 'react'
import { useWedding } from '../store/wedding.jsx'
import { Card, ProgressBar, Stat, Badge, Button } from './ui.jsx'
import { daysUntil, breakdown, formatLongDate, capitalize } from '../lib/date.js'
import { euros } from '../lib/format.js'
import { taskStats, guestStats, budgetStats, vendorStats } from '../lib/stats.js'
import { PHASE_LABEL } from '../data/wedding.js'

export default function Dashboard({ setSection }) {
  const { data } = useWedding()
  const days = daysUntil(data.date)
  const parts = breakdown(days)

  const tasks = useMemo(() => taskStats(data.tasks), [data.tasks])
  const guests = useMemo(() => guestStats(data.guests), [data.guests])
  const budget = useMemo(
    () => budgetStats(data.budgetItems, data.budgetTarget),
    [data.budgetItems, data.budgetTarget],
  )
  const vendors = useMemo(() => vendorStats(data.vendors), [data.vendors])

  // Les prochaines tâches non terminées, à attaquer en priorité.
  const upcoming = useMemo(() => data.tasks.filter((t) => !t.done).slice(0, 5), [data.tasks])

  return (
    <div className="space-y-6">
      {/* Compte à rebours */}
      <Card className="overflow-hidden">
        <div className="bg-gradient-to-br from-blush-500 to-blush-600 px-6 py-7 text-white sm:px-8 sm:py-9">
          <p className="font-script text-2xl text-blush-100">Le grand jour approche</p>
          {data.date ? (
            days > 0 ? (
              <>
                <p className="mt-1 font-display text-5xl font-semibold sm:text-6xl">
                  J − {days}
                </p>
                <p className="mt-2 text-sm text-white/80">
                  Soit {parts.months > 0 && `${parts.months} mois `}
                  {parts.weeks > 0 && `${parts.weeks} sem. `}
                  {parts.days > 0 && `${parts.days} j`}
                  {' '}· {capitalize(formatLongDate(data.date))}
                  {data.venue ? ` · ${data.venue}` : ''}
                </p>
              </>
            ) : days === 0 ? (
              <p className="mt-1 font-display text-5xl font-semibold">C’est aujourd’hui ! 🎉</p>
            ) : (
              <p className="mt-1 font-display text-4xl font-semibold">
                Félicitations aux marié·es ! 💍
              </p>
            )
          ) : (
            <div className="mt-2">
              <p className="font-display text-2xl">Quelle est la date du grand jour ?</p>
              <Button
                variant="ghost"
                className="mt-3 !bg-white/15 !text-white !ring-white/30 hover:!bg-white/25"
                onClick={() => setSection('settings')}
              >
                Définir la date
              </Button>
            </div>
          )}
        </div>
      </Card>

      {/* Synthèse en 4 chiffres clés */}
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-4">
        <Card className="cursor-pointer p-5 transition hover:shadow-soft" onClick={() => setSection('checklist')}>
          <Stat value={`${tasks.pct}%`} label="Rétroplanning" sub={`${tasks.done}/${tasks.total} tâches`} tone="blush" />
          <ProgressBar className="mt-3" value={tasks.done} max={tasks.total} />
        </Card>

        <Card className="cursor-pointer p-5 transition hover:shadow-soft" onClick={() => setSection('budget')}>
          <Stat
            value={euros(budget.committed)}
            label="Budget engagé"
            sub={`sur ${euros(budget.target)} prévus`}
            tone="sage"
          />
          <ProgressBar
            className="mt-3"
            tone={budget.committed > budget.target ? 'blush' : 'sage'}
            value={budget.committed}
            max={budget.target || budget.committed || 1}
          />
        </Card>

        <Card className="cursor-pointer p-5 transition hover:shadow-soft" onClick={() => setSection('guests')}>
          <Stat
            value={guests.yesPeople}
            label="Invités confirmés"
            sub={`${guests.pending} en attente · ${guests.no} absent·es`}
          />
          <ProgressBar className="mt-3" value={guests.yesPeople} max={data.guestsTarget || guests.yesPeople || 1} />
        </Card>

        <Card className="cursor-pointer p-5 transition hover:shadow-soft" onClick={() => setSection('vendors')}>
          <Stat value={`${vendors.booked}/${vendors.total || 0}`} label="Prestataires réservés" tone="blush" />
          <ProgressBar className="mt-3" tone="gold" value={vendors.booked} max={vendors.total || 1} />
        </Card>
      </div>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
        {/* Prochaines tâches */}
        <Card className="p-6 lg:col-span-2">
          <div className="mb-4 flex items-center justify-between">
            <h2 className="font-display text-xl font-semibold text-ink">Vos prochaines tâches</h2>
            <button
              type="button"
              onClick={() => setSection('checklist')}
              className="text-sm font-medium text-blush-600 hover:underline"
            >
              Tout voir
            </button>
          </div>
          {upcoming.length ? (
            <ul className="space-y-2.5">
              {upcoming.map((t) => (
                <li key={t.id} className="flex items-center gap-3 rounded-xl bg-blush-50/60 px-3.5 py-2.5">
                  <span className="text-base">○</span>
                  <span className="flex-1 text-sm text-ink">{t.title}</span>
                  <Badge tone="neutral">{PHASE_LABEL[t.phase]?.replace(' avant', '') || t.phase}</Badge>
                </li>
              ))}
            </ul>
          ) : (
            <p className="rounded-xl bg-sage-50 px-4 py-6 text-center text-sm text-sage-700">
              🎉 Toutes vos tâches sont terminées. Bravo !
            </p>
          )}
        </Card>

        {/* Reste à payer + accès rapides */}
        <div className="space-y-6">
          <Card className="p-6">
            <h2 className="mb-3 font-display text-xl font-semibold text-ink">Côté budget</h2>
            <div className="space-y-3 text-sm">
              <Row label="Déjà versé" value={euros(budget.paid)} tone="sage" />
              <Row label="Reste à régler" value={euros(budget.remainingToPay)} tone="blush" />
              <Row
                label={budget.remainingBudget >= 0 ? 'Marge restante' : 'Dépassement'}
                value={euros(Math.abs(budget.remainingBudget))}
                tone={budget.remainingBudget >= 0 ? 'sage' : 'blush'}
              />
            </div>
          </Card>

          <Card className="p-6">
            <h2 className="mb-3 font-display text-xl font-semibold text-ink">Accès rapides</h2>
            <div className="grid grid-cols-2 gap-2">
              <Quick onClick={() => setSection('guests')} icon="💌" label="Invités" />
              <Quick onClick={() => setSection('seating')} icon="🪑" label="Plan de table" />
              <Quick onClick={() => setSection('schedule')} icon="⏱️" label="Déroulé" />
              <Quick onClick={() => setSection('site')} icon="🌐" label="Site mariage" />
            </div>
          </Card>
        </div>
      </div>
    </div>
  )
}

function Row({ label, value, tone }) {
  const color = tone === 'sage' ? 'text-sage-600' : tone === 'blush' ? 'text-blush-600' : 'text-ink'
  return (
    <div className="flex items-center justify-between">
      <span className="text-ink/60">{label}</span>
      <span className={`font-semibold ${color}`}>{value}</span>
    </div>
  )
}

function Quick({ onClick, icon, label }) {
  return (
    <button
      type="button"
      onClick={onClick}
      className="flex flex-col items-center gap-1 rounded-xl bg-blush-50/60 px-2 py-3 text-center text-xs font-medium text-ink/70 transition hover:bg-blush-100"
    >
      <span className="text-xl">{icon}</span>
      {label}
    </button>
  )
}
