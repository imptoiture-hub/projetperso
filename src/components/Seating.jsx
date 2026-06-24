import { useMemo, useState } from 'react'
import { useWedding } from '../store/wedding.jsx'
import { Card, PageHeader, Button, Modal, Badge, EmptyState } from './ui.jsx'
import { headcount } from '../lib/stats.js'

export default function Seating() {
  const { data, addItem, updateItem, removeItem } = useWedding()
  const [editing, setEditing] = useState(null)
  const [draft, setDraft] = useState({ name: '', seats: 8 })

  // Invités à placer : tous ceux qui ne sont pas absents.
  const placeable = useMemo(() => data.guests.filter((g) => g.rsvp !== 'no'), [data.guests])
  const unassigned = useMemo(() => placeable.filter((g) => !g.tableId), [placeable])
  const seatedCount = useMemo(
    () => placeable.filter((g) => g.tableId).reduce((s, g) => s + headcount(g), 0),
    [placeable],
  )
  const totalSeats = useMemo(
    () => data.tables.reduce((s, t) => s + (Number(t.seats) || 0), 0),
    [data.tables],
  )

  function openNew() {
    setDraft({ name: `Table ${data.tables.length + 1}`, seats: 8 })
    setEditing('new')
  }
  function openEdit(t) {
    setDraft({ name: t.name, seats: t.seats })
    setEditing(t)
  }
  function save() {
    const name = draft.name.trim() || `Table ${data.tables.length + 1}`
    const payload = { name, seats: Number(draft.seats) || 0 }
    if (editing === 'new') addItem('tables', payload)
    else updateItem('tables', editing.id, payload)
    setEditing(null)
  }

  return (
    <div>
      <PageHeader
        eyebrow="Réception"
        title="Plan de table"
        subtitle="Répartissez vos invités confirmés autour des tables."
      >
        <Button onClick={openNew}>+ Table</Button>
      </PageHeader>

      <Card className="mb-6 flex flex-wrap items-center gap-x-8 gap-y-2 p-5 text-sm text-ink/60">
        <span>
          <span className="font-display text-2xl font-semibold text-ink">{data.tables.length}</span> tables
        </span>
        <span>
          <span className="font-display text-2xl font-semibold text-ink">{seatedCount}</span> placés
        </span>
        <span>
          <span className="font-display text-2xl font-semibold text-blush-600">{unassigned.length}</span> à placer
        </span>
        <span>
          <span className="font-display text-2xl font-semibold text-ink">{totalSeats}</span> places au total
        </span>
      </Card>

      {data.tables.length === 0 ? (
        <EmptyState
          icon="🪑"
          title="Aucune table pour l’instant"
          hint="Créez vos tables, puis attribuez à chacune les invités qui s’y assoiront."
          action={<Button onClick={openNew}>+ Créer une table</Button>}
        />
      ) : (
        <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
          {/* Invités à placer */}
          <Card className="p-5">
            <h2 className="mb-1 font-display text-lg font-semibold text-ink">À placer</h2>
            <p className="mb-3 text-xs text-ink/50">
              Choisissez une table pour chaque invité.
            </p>
            {unassigned.length ? (
              <ul className="space-y-2">
                {unassigned.map((g) => (
                  <li key={g.id} className="flex items-center gap-2 rounded-xl bg-blush-50/60 px-3 py-2">
                    <span className="min-w-0 flex-1 truncate text-sm text-ink">
                      {g.name}
                      {g.party > 0 && <span className="text-ink/45"> +{g.party}</span>}
                    </span>
                    <select
                      className="rounded-lg border border-blush-200 bg-white px-2 py-1 text-xs text-ink outline-none focus:border-blush-400"
                      value=""
                      onChange={(e) => updateItem('guests', g.id, { tableId: e.target.value })}
                    >
                      <option value="" disabled>
                        Table…
                      </option>
                      {data.tables.map((t) => (
                        <option key={t.id} value={t.id}>
                          {t.name}
                        </option>
                      ))}
                    </select>
                  </li>
                ))}
              </ul>
            ) : (
              <p className="rounded-xl bg-sage-50 px-3 py-6 text-center text-sm text-sage-700">
                Tout le monde est placé 🎉
              </p>
            )}
          </Card>

          {/* Tables */}
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:col-span-2">
            {data.tables.map((t) => {
              const seated = placeable.filter((g) => g.tableId === t.id)
              const occ = seated.reduce((s, g) => s + headcount(g), 0)
              const full = occ > t.seats
              return (
                <Card key={t.id} className="flex flex-col p-5">
                  <div className="mb-3 flex items-center justify-between">
                    <button
                      type="button"
                      onClick={() => openEdit(t)}
                      className="font-display text-lg font-semibold text-ink hover:text-blush-600"
                    >
                      {t.name}
                    </button>
                    <Badge tone={full ? 'no' : occ === t.seats ? 'ok' : 'neutral'}>
                      {occ}/{t.seats}
                    </Badge>
                  </div>
                  {seated.length ? (
                    <ul className="flex-1 space-y-1.5">
                      {seated.map((g) => (
                        <li
                          key={g.id}
                          className="group flex items-center gap-2 rounded-lg px-2 py-1 text-sm hover:bg-blush-50/60"
                        >
                          <span className="min-w-0 flex-1 truncate text-ink/80">
                            {g.name}
                            {g.party > 0 && <span className="text-ink/40"> +{g.party}</span>}
                            {g.rsvp === 'pending' && <span className="text-gold-600"> (en attente)</span>}
                          </span>
                          <button
                            type="button"
                            onClick={() => updateItem('guests', g.id, { tableId: '' })}
                            className="text-ink/30 opacity-0 transition hover:text-blush-500 group-hover:opacity-100"
                            aria-label="Retirer de la table"
                          >
                            ✕
                          </button>
                        </li>
                      ))}
                    </ul>
                  ) : (
                    <p className="flex-1 text-sm text-ink/40">Table vide</p>
                  )}
                  <button
                    type="button"
                    onClick={() => removeItem('tables', t.id)}
                    className="mt-3 self-start text-xs text-ink/40 transition hover:text-blush-500"
                  >
                    Supprimer la table
                  </button>
                </Card>
              )
            })}
          </div>
        </div>
      )}

      <Modal
        open={Boolean(editing)}
        onClose={() => setEditing(null)}
        title={editing === 'new' ? 'Nouvelle table' : 'Modifier la table'}
        footer={
          <>
            <Button variant="ghost" onClick={() => setEditing(null)}>
              Annuler
            </Button>
            <Button onClick={save}>Enregistrer</Button>
          </>
        }
      >
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <label className="label">Nom de la table</label>
            <input
              autoFocus
              className="field"
              placeholder="Table des mariés"
              value={draft.name}
              onChange={(e) => setDraft((d) => ({ ...d, name: e.target.value }))}
            />
          </div>
          <div>
            <label className="label">Nombre de places</label>
            <input
              type="number"
              min="1"
              step="1"
              className="field"
              value={draft.seats}
              onChange={(e) => setDraft((d) => ({ ...d, seats: e.target.value }))}
            />
          </div>
        </div>
      </Modal>
    </div>
  )
}
