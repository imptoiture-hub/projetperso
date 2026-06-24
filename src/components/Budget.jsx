import { useMemo, useState } from 'react'
import { useWedding } from '../store/wedding.jsx'
import { Card, PageHeader, ProgressBar, Button, Modal, EmptyState, Badge } from './ui.jsx'
import { BUDGET_CATEGORIES, BUDGET_LABEL } from '../data/wedding.js'
import { budgetStats } from '../lib/stats.js'
import { euros } from '../lib/format.js'

const BLANK = { category: 'lieu', label: '', estimated: '', actual: '', paid: '' }

export default function Budget() {
  const { data, addItem, updateItem, removeItem } = useWedding()
  const [editing, setEditing] = useState(null) // objet en cours d'édition, ou 'new'
  const [draft, setDraft] = useState(BLANK)

  const stats = useMemo(
    () => budgetStats(data.budgetItems, data.budgetTarget),
    [data.budgetItems, data.budgetTarget],
  )

  // Total engagé par catégorie, pour la répartition visuelle.
  const byCategory = useMemo(() => {
    const map = {}
    for (const it of data.budgetItems) {
      const val = Number(it.actual) || Number(it.estimated) || 0
      map[it.category] = (map[it.category] || 0) + val
    }
    return map
  }, [data.budgetItems])

  const maxCat = Math.max(1, ...Object.values(byCategory))

  function openNew() {
    setDraft(BLANK)
    setEditing('new')
  }
  function openEdit(item) {
    setDraft({
      category: item.category,
      label: item.label,
      estimated: item.estimated ?? '',
      actual: item.actual ?? '',
      paid: item.paid ?? '',
    })
    setEditing(item)
  }

  function save() {
    const payload = {
      category: draft.category,
      label: draft.label.trim() || BUDGET_LABEL[draft.category],
      estimated: Number(draft.estimated) || 0,
      actual: Number(draft.actual) || 0,
      paid: Number(draft.paid) || 0,
    }
    if (editing === 'new') addItem('budgetItems', payload)
    else updateItem('budgetItems', editing.id, payload)
    setEditing(null)
  }

  const over = stats.remainingBudget < 0

  return (
    <div>
      <PageHeader
        eyebrow="Finances"
        title="Budget"
        subtitle="Suivez vos dépenses, vos acomptes et ce qu’il reste à régler."
      >
        <Button onClick={openNew}>+ Dépense</Button>
      </PageHeader>

      {/* Synthèse */}
      <Card className="mb-6 p-6">
        <div className="grid grid-cols-2 gap-4 sm:grid-cols-4">
          <Figure label="Budget prévu" value={euros(stats.target)} />
          <Figure label="Engagé" value={euros(stats.committed)} tone="blush" />
          <Figure label="Déjà versé" value={euros(stats.paid)} tone="sage" />
          <Figure
            label={over ? 'Dépassement' : 'Marge restante'}
            value={euros(Math.abs(stats.remainingBudget))}
            tone={over ? 'blush' : 'sage'}
          />
        </div>
        <div className="mt-5">
          <div className="mb-1.5 flex justify-between text-xs text-ink/55">
            <span>Engagé sur budget prévu</span>
            <span>
              {stats.target > 0 ? Math.round((stats.committed / stats.target) * 100) : 0}%
            </span>
          </div>
          <ProgressBar
            value={stats.committed}
            max={stats.target || stats.committed || 1}
            tone={over ? 'blush' : 'sage'}
          />
        </div>
        <p className="mt-4 text-sm text-ink/60">
          Reste à régler aux prestataires :{' '}
          <span className="font-semibold text-blush-600">{euros(stats.remainingToPay)}</span>
        </p>
      </Card>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
        {/* Répartition par poste */}
        <Card className="p-6">
          <h2 className="mb-4 font-display text-xl font-semibold text-ink">Par poste</h2>
          {Object.keys(byCategory).length ? (
            <ul className="space-y-3">
              {BUDGET_CATEGORIES.filter((c) => byCategory[c.key]).map((c) => (
                <li key={c.key}>
                  <div className="mb-1 flex justify-between text-sm">
                    <span className="text-ink/70">{c.label}</span>
                    <span className="font-medium text-ink">{euros(byCategory[c.key])}</span>
                  </div>
                  <ProgressBar value={byCategory[c.key]} max={maxCat} tone="gold" />
                </li>
              ))}
            </ul>
          ) : (
            <p className="text-sm text-ink/45">Ajoutez des dépenses pour voir la répartition.</p>
          )}
        </Card>

        {/* Liste des dépenses */}
        <div className="lg:col-span-2">
          {data.budgetItems.length ? (
            <Card className="divide-y divide-blush-50">
              {data.budgetItems.map((it) => {
                const committed = Number(it.actual) || Number(it.estimated) || 0
                const remaining = Math.max(0, committed - (Number(it.paid) || 0))
                return (
                  <button
                    key={it.id}
                    type="button"
                    onClick={() => openEdit(it)}
                    className="flex w-full items-center gap-3 px-5 py-3.5 text-left transition hover:bg-blush-50/40"
                  >
                    <div className="min-w-0 flex-1">
                      <p className="truncate font-medium text-ink">{it.label}</p>
                      <p className="text-xs text-ink/50">{BUDGET_LABEL[it.category]}</p>
                    </div>
                    <div className="text-right">
                      <p className="font-semibold text-ink">{euros(committed)}</p>
                      <p className="text-xs text-ink/50">
                        {remaining > 0 ? `reste ${euros(remaining)}` : '✓ soldé'}
                      </p>
                    </div>
                  </button>
                )
              })}
            </Card>
          ) : (
            <EmptyState
              icon="💶"
              title="Aucune dépense pour l’instant"
              hint="Ajoutez vos postes (lieu, traiteur, photographe…) pour suivre votre budget."
              action={<Button onClick={openNew}>+ Ajouter une dépense</Button>}
            />
          )}
        </div>
      </div>

      <Modal
        open={Boolean(editing)}
        onClose={() => setEditing(null)}
        title={editing === 'new' ? 'Nouvelle dépense' : 'Modifier la dépense'}
        footer={
          <>
            {editing && editing !== 'new' && (
              <Button
                variant="danger"
                className="mr-auto"
                onClick={() => {
                  removeItem('budgetItems', editing.id)
                  setEditing(null)
                }}
              >
                Supprimer
              </Button>
            )}
            <Button variant="ghost" onClick={() => setEditing(null)}>
              Annuler
            </Button>
            <Button onClick={save}>Enregistrer</Button>
          </>
        }
      >
        <div className="space-y-4">
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label className="label">Poste</label>
              <select
                className="field"
                value={draft.category}
                onChange={(e) => setDraft((d) => ({ ...d, category: e.target.value }))}
              >
                {BUDGET_CATEGORIES.map((c) => (
                  <option key={c.key} value={c.key}>
                    {c.label}
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="label">Intitulé</label>
              <input
                className="field"
                placeholder="Ex. Acompte traiteur"
                value={draft.label}
                onChange={(e) => setDraft((d) => ({ ...d, label: e.target.value }))}
              />
            </div>
          </div>
          <div className="grid grid-cols-3 gap-3">
            <NumField
              label="Estimé"
              value={draft.estimated}
              onChange={(v) => setDraft((d) => ({ ...d, estimated: v }))}
            />
            <NumField
              label="Réel"
              value={draft.actual}
              onChange={(v) => setDraft((d) => ({ ...d, actual: v }))}
            />
            <NumField
              label="Versé"
              value={draft.paid}
              onChange={(v) => setDraft((d) => ({ ...d, paid: v }))}
            />
          </div>
          <p className="text-xs text-ink/45">
            « Réel » prend le pas sur « Estimé » dans les totaux. « Versé » correspond aux acomptes
            déjà payés.
          </p>
        </div>
      </Modal>
    </div>
  )
}

function Figure({ label, value, tone }) {
  const color = tone === 'sage' ? 'text-sage-600' : tone === 'blush' ? 'text-blush-600' : 'text-ink'
  return (
    <div>
      <p className={`font-display text-2xl font-semibold ${color}`}>{value}</p>
      <p className="text-xs uppercase tracking-wide text-ink/50">{label}</p>
    </div>
  )
}

function NumField({ label, value, onChange }) {
  return (
    <div>
      <label className="label">{label} (€)</label>
      <input
        type="number"
        min="0"
        step="50"
        className="field"
        value={value}
        onChange={(e) => onChange(e.target.value)}
      />
    </div>
  )
}
