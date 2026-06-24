import { useMemo, useState } from 'react'
import { useWedding } from '../store/wedding.jsx'
import { Card, PageHeader, ProgressBar, Button, Badge, Modal } from './ui.jsx'
import { PHASES } from '../data/wedding.js'
import { taskStats } from '../lib/stats.js'

export default function Checklist() {
  const { data, addItem, updateItem, removeItem } = useWedding()
  const [hideDone, setHideDone] = useState(false)
  const [adding, setAdding] = useState(false)
  const [draft, setDraft] = useState({ title: '', phase: PHASES[0].key })

  const stats = useMemo(() => taskStats(data.tasks), [data.tasks])

  // Regroupe les tâches par phase, en conservant l'ordre des phases.
  const byPhase = useMemo(() => {
    const map = Object.fromEntries(PHASES.map((p) => [p.key, []]))
    for (const t of data.tasks) (map[t.phase] ||= []).push(t)
    return map
  }, [data.tasks])

  function addTask() {
    const title = draft.title.trim()
    if (!title) return
    addItem('tasks', { title, phase: draft.phase, done: false, custom: true })
    setDraft({ title: '', phase: draft.phase })
    setAdding(false)
  }

  return (
    <div>
      <PageHeader
        eyebrow="Organisation"
        title="Rétroplanning"
        subtitle="Une checklist complète, étape par étape, jusqu’au grand jour."
      >
        <label className="flex cursor-pointer items-center gap-2 text-sm text-ink/60">
          <input
            type="checkbox"
            checked={hideDone}
            onChange={(e) => setHideDone(e.target.checked)}
            className="h-4 w-4 accent-blush-500"
          />
          Masquer les terminées
        </label>
        <Button onClick={() => setAdding(true)}>+ Ajouter</Button>
      </PageHeader>

      <Card className="mb-6 p-5">
        <div className="flex items-center justify-between gap-4">
          <div>
            <p className="font-display text-2xl font-semibold text-ink">
              {stats.done} / {stats.total} tâches accomplies
            </p>
            <p className="text-sm text-ink/55">Vous y êtes à {stats.pct} % — continuez !</p>
          </div>
          <div className="text-right font-display text-4xl font-semibold text-blush-500">
            {stats.pct}%
          </div>
        </div>
        <ProgressBar className="mt-4" value={stats.done} max={stats.total} />
      </Card>

      <div className="space-y-5">
        {PHASES.map((phase) => {
          const items = byPhase[phase.key] || []
          if (!items.length) return null
          const shown = hideDone ? items.filter((t) => !t.done) : items
          const doneCount = items.filter((t) => t.done).length
          if (!shown.length) return null
          return (
            <Card key={phase.key} className="overflow-hidden">
              <div className="flex items-center justify-between border-b border-blush-100 bg-blush-50/40 px-5 py-3">
                <h3 className="font-display text-lg font-semibold text-ink">{phase.label}</h3>
                <Badge tone={doneCount === items.length ? 'ok' : 'neutral'}>
                  {doneCount}/{items.length}
                </Badge>
              </div>
              <ul className="divide-y divide-blush-50">
                {shown.map((t) => (
                  <li key={t.id} className="group flex items-center gap-3 px-5 py-3">
                    <button
                      type="button"
                      onClick={() => updateItem('tasks', t.id, (it) => ({ done: !it.done }))}
                      className={`flex h-5 w-5 shrink-0 items-center justify-center rounded-md border-2 transition ${
                        t.done
                          ? 'border-sage-500 bg-sage-500 text-white'
                          : 'border-blush-300 hover:border-blush-500'
                      }`}
                      aria-label={t.done ? 'Marquer à faire' : 'Marquer comme fait'}
                    >
                      {t.done && (
                        <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3">
                          <path d="M20 6 9 17l-5-5" strokeLinecap="round" strokeLinejoin="round" />
                        </svg>
                      )}
                    </button>
                    <span className={`flex-1 text-sm ${t.done ? 'text-ink/40 line-through' : 'text-ink'}`}>
                      {t.title}
                    </span>
                    <button
                      type="button"
                      onClick={() => removeItem('tasks', t.id)}
                      className="text-ink/25 opacity-0 transition hover:text-blush-500 group-hover:opacity-100"
                      aria-label="Supprimer la tâche"
                    >
                      <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                        <path d="M3 6h18M8 6V4h8v2m-1 0v14H9V6" strokeLinecap="round" strokeLinejoin="round" />
                      </svg>
                    </button>
                  </li>
                ))}
              </ul>
            </Card>
          )
        })}
      </div>

      <Modal
        open={adding}
        onClose={() => setAdding(false)}
        title="Ajouter une tâche"
        footer={
          <>
            <Button variant="ghost" onClick={() => setAdding(false)}>
              Annuler
            </Button>
            <Button onClick={addTask}>Ajouter</Button>
          </>
        }
      >
        <div className="space-y-4">
          <div>
            <label className="label">Tâche</label>
            <input
              autoFocus
              className="field"
              placeholder="Réserver le DJ"
              value={draft.title}
              onChange={(e) => setDraft((d) => ({ ...d, title: e.target.value }))}
              onKeyDown={(e) => e.key === 'Enter' && addTask()}
            />
          </div>
          <div>
            <label className="label">Échéance</label>
            <select
              className="field"
              value={draft.phase}
              onChange={(e) => setDraft((d) => ({ ...d, phase: e.target.value }))}
            >
              {PHASES.map((p) => (
                <option key={p.key} value={p.key}>
                  {p.label}
                </option>
              ))}
            </select>
          </div>
        </div>
      </Modal>
    </div>
  )
}
