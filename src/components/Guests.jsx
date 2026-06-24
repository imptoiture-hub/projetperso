import { useMemo, useState } from 'react'
import { useWedding } from '../store/wedding.jsx'
import { Card, PageHeader, Button, Modal, Badge, EmptyState, Stat } from './ui.jsx'
import { GUEST_GROUPS, RSVP, RSVP_LABEL } from '../data/wedding.js'
import { guestStats, headcount } from '../lib/stats.js'

const BLANK = {
  name: '',
  group: GUEST_GROUPS[0],
  rsvp: 'pending',
  party: 0,
  diet: '',
  note: '',
  meals: { vin: true, repas: true, brunch: false },
}

const RSVP_TONE = { pending: 'neutral', yes: 'ok', no: 'no' }

export default function Guests() {
  const { data, addItem, updateItem, removeItem } = useWedding()
  const [filter, setFilter] = useState('all')
  const [query, setQuery] = useState('')
  const [editing, setEditing] = useState(null)
  const [draft, setDraft] = useState(BLANK)

  const stats = useMemo(() => guestStats(data.guests), [data.guests])

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase()
    return data.guests.filter((g) => {
      if (filter !== 'all' && g.rsvp !== filter) return false
      if (q && !g.name.toLowerCase().includes(q) && !(g.group || '').toLowerCase().includes(q))
        return false
      return true
    })
  }, [data.guests, filter, query])

  // Personnes attendues au repas (pour le traiteur).
  const repasCount = useMemo(
    () =>
      data.guests
        .filter((g) => g.rsvp === 'yes' && g.meals?.repas !== false)
        .reduce((sum, g) => sum + headcount(g), 0),
    [data.guests],
  )

  function openNew() {
    setDraft(BLANK)
    setEditing('new')
  }
  function openEdit(g) {
    setDraft({ ...BLANK, ...g, meals: { ...BLANK.meals, ...g.meals } })
    setEditing(g)
  }
  function save() {
    const name = draft.name.trim()
    if (!name) return
    const payload = {
      name,
      group: draft.group,
      rsvp: draft.rsvp,
      party: Number(draft.party) || 0,
      diet: draft.diet.trim(),
      note: draft.note.trim(),
      meals: draft.meals,
    }
    if (editing === 'new') addItem('guests', { ...payload, tableId: '' })
    else updateItem('guests', editing.id, payload)
    setEditing(null)
  }

  return (
    <div>
      <PageHeader
        eyebrow="Convives"
        title="Invités"
        subtitle="Gérez votre liste, les réponses et les régimes alimentaires."
      >
        <Button onClick={openNew}>+ Invité</Button>
      </PageHeader>

      {/* Synthèse */}
      <Card className="mb-6 grid grid-cols-2 gap-4 p-6 sm:grid-cols-4">
        <Stat value={stats.yesPeople} label="Personnes confirmées" tone="sage" sub={`${stats.yes} foyers`} />
        <Stat value={stats.pending} label="En attente" />
        <Stat value={stats.no} label="Absent·es" tone="blush" />
        <Stat value={repasCount} label="Couverts au repas" />
      </Card>

      {/* Filtres */}
      <div className="mb-4 flex flex-wrap items-center gap-2">
        <FilterChip active={filter === 'all'} onClick={() => setFilter('all')}>
          Tous ({data.guests.length})
        </FilterChip>
        {RSVP.map((r) => (
          <FilterChip key={r.key} active={filter === r.key} onClick={() => setFilter(r.key)}>
            {r.label}
          </FilterChip>
        ))}
        <input
          className="field ml-auto max-w-[12rem]"
          placeholder="Rechercher…"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
        />
      </div>

      {data.guests.length ? (
        filtered.length ? (
          <Card className="divide-y divide-blush-50">
            {filtered.map((g) => (
              <div key={g.id} className="flex items-center gap-3 px-4 py-3 sm:px-5">
                <button
                  type="button"
                  onClick={() => openEdit(g)}
                  className="min-w-0 flex-1 text-left"
                >
                  <p className="truncate font-medium text-ink">
                    {g.name}
                    {g.party > 0 && <span className="text-ink/45"> +{g.party}</span>}
                  </p>
                  <p className="truncate text-xs text-ink/50">
                    {g.group}
                    {g.diet ? ` · ${g.diet}` : ''}
                  </p>
                </button>
                {/* Réponse RSVP cliquable, fait défiler les statuts */}
                <button
                  type="button"
                  onClick={() => cycleRsvp(g, updateItem)}
                  title="Changer la réponse"
                >
                  <Badge tone={RSVP_TONE[g.rsvp]}>{RSVP_LABEL[g.rsvp]}</Badge>
                </button>
                <button
                  type="button"
                  onClick={() => removeItem('guests', g.id)}
                  className="text-ink/25 transition hover:text-blush-500"
                  aria-label="Supprimer"
                >
                  <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                    <path d="M3 6h18M8 6V4h8v2m-1 0v14H9V6" strokeLinecap="round" strokeLinejoin="round" />
                  </svg>
                </button>
              </div>
            ))}
          </Card>
        ) : (
          <p className="py-10 text-center text-sm text-ink/45">Aucun invité ne correspond.</p>
        )
      ) : (
        <EmptyState
          icon="💌"
          title="Votre liste d’invités est vide"
          hint="Ajoutez vos proches un par un, ou par foyer, et suivez leurs réponses."
          action={<Button onClick={openNew}>+ Ajouter un invité</Button>}
        />
      )}

      <GuestModal
        editing={editing}
        draft={draft}
        setDraft={setDraft}
        onClose={() => setEditing(null)}
        onSave={save}
        onDelete={() => {
          removeItem('guests', editing.id)
          setEditing(null)
        }}
      />
    </div>
  )
}

function cycleRsvp(g, updateItem) {
  const order = ['pending', 'yes', 'no']
  const next = order[(order.indexOf(g.rsvp) + 1) % order.length]
  updateItem('guests', g.id, { rsvp: next })
}

function FilterChip({ active, onClick, children }) {
  return (
    <button
      type="button"
      onClick={onClick}
      className={`rounded-full px-3.5 py-1.5 text-sm font-medium transition ${
        active ? 'bg-blush-500 text-white' : 'bg-white/70 text-ink/60 ring-1 ring-inset ring-blush-100'
      }`}
    >
      {children}
    </button>
  )
}

function GuestModal({ editing, draft, setDraft, onClose, onSave, onDelete }) {
  const set = (key) => (e) => setDraft((d) => ({ ...d, [key]: e.target.value }))
  const toggleMeal = (key) =>
    setDraft((d) => ({ ...d, meals: { ...d.meals, [key]: !d.meals[key] } }))

  return (
    <Modal
      open={Boolean(editing)}
      onClose={onClose}
      title={editing === 'new' ? 'Nouvel invité' : 'Modifier l’invité'}
      footer={
        <>
          {editing && editing !== 'new' && (
            <Button variant="danger" className="mr-auto" onClick={onDelete}>
              Supprimer
            </Button>
          )}
          <Button variant="ghost" onClick={onClose}>
            Annuler
          </Button>
          <Button onClick={onSave}>Enregistrer</Button>
        </>
      }
    >
      <div className="space-y-4">
        <div>
          <label className="label">Nom</label>
          <input autoFocus className="field" placeholder="Jeanne Dupont" value={draft.name} onChange={set('name')} />
        </div>
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <label className="label">Groupe</label>
            <select className="field" value={draft.group} onChange={set('group')}>
              {GUEST_GROUPS.map((g) => (
                <option key={g} value={g}>
                  {g}
                </option>
              ))}
            </select>
          </div>
          <div>
            <label className="label">Accompagnants</label>
            <input type="number" min="0" step="1" className="field" value={draft.party} onChange={set('party')} />
          </div>
        </div>
        <div>
          <label className="label">Réponse</label>
          <div className="flex gap-2">
            {RSVP.map((r) => (
              <button
                key={r.key}
                type="button"
                onClick={() => setDraft((d) => ({ ...d, rsvp: r.key }))}
                className={`flex-1 rounded-xl px-3 py-2 text-sm font-medium transition ${
                  draft.rsvp === r.key
                    ? 'bg-blush-500 text-white'
                    : 'bg-blush-50 text-ink/60 hover:bg-blush-100'
                }`}
              >
                {r.label}
              </button>
            ))}
          </div>
        </div>
        <div>
          <label className="label">Participe à</label>
          <div className="flex flex-wrap gap-2">
            {[
              ['vin', 'Vin d’honneur'],
              ['repas', 'Repas'],
              ['brunch', 'Brunch'],
            ].map(([key, label]) => (
              <button
                key={key}
                type="button"
                onClick={() => toggleMeal(key)}
                className={`rounded-full px-3 py-1.5 text-sm transition ${
                  draft.meals[key]
                    ? 'bg-sage-100 text-sage-700 ring-1 ring-inset ring-sage-200'
                    : 'bg-ink/5 text-ink/40'
                }`}
              >
                {draft.meals[key] ? '✓ ' : ''}
                {label}
              </button>
            ))}
          </div>
        </div>
        <div>
          <label className="label">Régime / allergies</label>
          <input className="field" placeholder="Végétarien, sans gluten…" value={draft.diet} onChange={set('diet')} />
        </div>
        <div>
          <label className="label">Note</label>
          <input className="field" placeholder="À placer près de…" value={draft.note} onChange={set('note')} />
        </div>
      </div>
    </Modal>
  )
}
