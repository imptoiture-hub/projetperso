import { useMemo, useState } from 'react'
import { useWedding } from '../store/wedding.jsx'
import { PageHeader, Button, Modal, EmptyState, Card } from './ui.jsx'

const BLANK = { time: '', title: '', note: '' }

export default function Schedule() {
  const { data, addItem, updateItem, removeItem } = useWedding()
  const [editing, setEditing] = useState(null)
  const [draft, setDraft] = useState(BLANK)

  // Trié par horaire croissant.
  const moments = useMemo(
    () => [...data.schedule].sort((a, b) => (a.time || '').localeCompare(b.time || '')),
    [data.schedule],
  )

  function openNew() {
    setDraft(BLANK)
    setEditing('new')
  }
  function openEdit(m) {
    setDraft({ time: m.time, title: m.title, note: m.note || '' })
    setEditing(m)
  }
  function save() {
    const title = draft.title.trim()
    if (!title) return
    const payload = { time: draft.time, title, note: draft.note.trim() }
    if (editing === 'new') addItem('schedule', payload)
    else updateItem('schedule', editing.id, payload)
    setEditing(null)
  }

  const set = (key) => (e) => setDraft((d) => ({ ...d, [key]: e.target.value }))

  return (
    <div>
      <PageHeader
        eyebrow="Le grand jour"
        title="Déroulé du jour J"
        subtitle="Minutez votre journée, de la cérémonie à la dernière danse."
      >
        <Button onClick={openNew}>+ Moment</Button>
      </PageHeader>

      {moments.length ? (
        <Card className="p-6 sm:p-8">
          <ol className="relative border-l-2 border-blush-200">
            {moments.map((m) => (
              <li key={m.id} className="group relative mb-7 pl-6 last:mb-0">
                <span className="absolute -left-[9px] top-1.5 h-4 w-4 rounded-full border-2 border-blush-400 bg-cream" />
                <div className="flex items-start justify-between gap-3">
                  <div className="min-w-0">
                    <p className="font-display text-lg font-semibold leading-tight text-ink">
                      <span className="text-blush-600">{m.time || '—'}</span> · {m.title}
                    </p>
                    {m.note && <p className="mt-0.5 text-sm text-ink/55">{m.note}</p>}
                  </div>
                  <div className="flex shrink-0 gap-1 opacity-0 transition group-hover:opacity-100">
                    <button
                      type="button"
                      onClick={() => openEdit(m)}
                      className="rounded-lg p-1.5 text-ink/40 hover:bg-blush-50 hover:text-ink"
                      aria-label="Modifier"
                    >
                      ✎
                    </button>
                    <button
                      type="button"
                      onClick={() => removeItem('schedule', m.id)}
                      className="rounded-lg p-1.5 text-ink/40 hover:bg-blush-50 hover:text-blush-500"
                      aria-label="Supprimer"
                    >
                      ✕
                    </button>
                  </div>
                </div>
              </li>
            ))}
          </ol>
        </Card>
      ) : (
        <EmptyState
          icon="⏱️"
          title="Composez le déroulé de la journée"
          hint="Cérémonie, vin d’honneur, dîner, ouverture du bal… ajoutez chaque moment clé."
          action={<Button onClick={openNew}>+ Ajouter un moment</Button>}
        />
      )}

      <Modal
        open={Boolean(editing)}
        onClose={() => setEditing(null)}
        title={editing === 'new' ? 'Nouveau moment' : 'Modifier le moment'}
        footer={
          <>
            {editing && editing !== 'new' && (
              <Button
                variant="danger"
                className="mr-auto"
                onClick={() => {
                  removeItem('schedule', editing.id)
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
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
            <div>
              <label className="label">Heure</label>
              <input type="time" className="field" value={draft.time} onChange={set('time')} />
            </div>
            <div className="sm:col-span-2">
              <label className="label">Intitulé</label>
              <input
                autoFocus
                className="field"
                placeholder="Vin d’honneur"
                value={draft.title}
                onChange={set('title')}
              />
            </div>
          </div>
          <div>
            <label className="label">Précisions</label>
            <input
              className="field"
              placeholder="Cocktail dans le jardin, animation photobooth…"
              value={draft.note}
              onChange={set('note')}
            />
          </div>
        </div>
      </Modal>
    </div>
  )
}
