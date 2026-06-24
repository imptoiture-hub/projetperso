import { useMemo, useState } from 'react'
import { useWedding } from '../store/wedding.jsx'
import { Card, PageHeader, Button, Modal, Badge, EmptyState } from './ui.jsx'
import {
  VENDOR_CATEGORIES,
  VENDOR_LABEL,
  VENDOR_ICON,
  VENDOR_STATUS,
  VENDOR_STATUS_LABEL,
} from '../data/wedding.js'
import { euros } from '../lib/format.js'

const STATUS_TONE = { a_contacter: 'neutral', contacte: 'info', devis: 'warn', reserve: 'ok' }
const BLANK = {
  category: 'lieu',
  name: '',
  contact: '',
  phone: '',
  email: '',
  status: 'a_contacter',
  quote: '',
  note: '',
}

export default function Vendors() {
  const { data, addItem, updateItem, removeItem } = useWedding()
  const [editing, setEditing] = useState(null)
  const [draft, setDraft] = useState(BLANK)

  const booked = useMemo(
    () => data.vendors.filter((v) => v.status === 'reserve').length,
    [data.vendors],
  )
  const quotedTotal = useMemo(
    () =>
      data.vendors
        .filter((v) => v.status === 'reserve')
        .reduce((sum, v) => sum + (Number(v.quote) || 0), 0),
    [data.vendors],
  )

  function openNew() {
    setDraft(BLANK)
    setEditing('new')
  }
  function openEdit(v) {
    setDraft({ ...BLANK, ...v, quote: v.quote ?? '' })
    setEditing(v)
  }
  function save() {
    const name = draft.name.trim()
    if (!name) return
    const payload = {
      category: draft.category,
      name,
      contact: draft.contact.trim(),
      phone: draft.phone.trim(),
      email: draft.email.trim(),
      status: draft.status,
      quote: Number(draft.quote) || 0,
      note: draft.note.trim(),
    }
    if (editing === 'new') addItem('vendors', payload)
    else updateItem('vendors', editing.id, payload)
    setEditing(null)
  }

  const set = (key) => (e) => setDraft((d) => ({ ...d, [key]: e.target.value }))

  return (
    <div>
      <PageHeader
        eyebrow="Carnet d’adresses"
        title="Prestataires"
        subtitle="Centralisez vos contacts, devis et réservations."
      >
        <Button onClick={openNew}>+ Prestataire</Button>
      </PageHeader>

      {data.vendors.length > 0 && (
        <Card className="mb-6 flex flex-wrap items-center gap-x-8 gap-y-3 p-5 text-sm">
          <span className="text-ink/60">
            <span className="font-display text-2xl font-semibold text-ink">{data.vendors.length}</span>{' '}
            prestataires
          </span>
          <span className="text-ink/60">
            <span className="font-display text-2xl font-semibold text-sage-600">{booked}</span> réservés
          </span>
          <span className="text-ink/60">
            <span className="font-display text-2xl font-semibold text-blush-600">{euros(quotedTotal)}</span>{' '}
            engagés (réservés)
          </span>
        </Card>
      )}

      {data.vendors.length ? (
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-3">
          {data.vendors.map((v) => (
            <Card
              key={v.id}
              className="cursor-pointer p-5 transition hover:shadow-soft"
              onClick={() => openEdit(v)}
            >
              <div className="mb-2 flex items-start justify-between gap-2">
                <div className="flex items-center gap-2">
                  <span className="text-2xl">{VENDOR_ICON[v.category]}</span>
                  <div>
                    <p className="font-display text-lg font-semibold leading-tight text-ink">
                      {v.name}
                    </p>
                    <p className="text-xs text-ink/50">{VENDOR_LABEL[v.category]}</p>
                  </div>
                </div>
                <Badge tone={STATUS_TONE[v.status]}>{VENDOR_STATUS_LABEL[v.status]}</Badge>
              </div>
              {(v.contact || v.phone || v.email) && (
                <div className="mt-3 space-y-0.5 text-sm text-ink/60">
                  {v.contact && <p>👤 {v.contact}</p>}
                  {v.phone && <p>📞 {v.phone}</p>}
                  {v.email && <p className="truncate">✉️ {v.email}</p>}
                </div>
              )}
              {v.quote > 0 && (
                <p className="mt-3 font-semibold text-ink">{euros(v.quote)}</p>
              )}
            </Card>
          ))}
        </div>
      ) : (
        <EmptyState
          icon="🤝"
          title="Aucun prestataire enregistré"
          hint="Ajoutez le lieu, le traiteur, le photographe… et suivez l’avancement de chaque réservation."
          action={<Button onClick={openNew}>+ Ajouter un prestataire</Button>}
        />
      )}

      <Modal
        open={Boolean(editing)}
        onClose={() => setEditing(null)}
        title={editing === 'new' ? 'Nouveau prestataire' : 'Modifier le prestataire'}
        footer={
          <>
            {editing && editing !== 'new' && (
              <Button
                variant="danger"
                className="mr-auto"
                onClick={() => {
                  removeItem('vendors', editing.id)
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
              <label className="label">Type</label>
              <select className="field" value={draft.category} onChange={set('category')}>
                {VENDOR_CATEGORIES.map((c) => (
                  <option key={c.key} value={c.key}>
                    {c.icon} {c.label}
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="label">Statut</label>
              <select className="field" value={draft.status} onChange={set('status')}>
                {VENDOR_STATUS.map((s) => (
                  <option key={s.key} value={s.key}>
                    {s.label}
                  </option>
                ))}
              </select>
            </div>
          </div>
          <div>
            <label className="label">Nom / enseigne</label>
            <input autoFocus className="field" placeholder="Domaine des Oliviers" value={draft.name} onChange={set('name')} />
          </div>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label className="label">Contact</label>
              <input className="field" placeholder="Marie L." value={draft.contact} onChange={set('contact')} />
            </div>
            <div>
              <label className="label">Téléphone</label>
              <input className="field" placeholder="06 12 34 56 78" value={draft.phone} onChange={set('phone')} />
            </div>
          </div>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label className="label">E-mail</label>
              <input className="field" placeholder="contact@domaine.fr" value={draft.email} onChange={set('email')} />
            </div>
            <div>
              <label className="label">Devis / montant (€)</label>
              <input type="number" min="0" step="50" className="field" value={draft.quote} onChange={set('quote')} />
            </div>
          </div>
          <div>
            <label className="label">Note</label>
            <input className="field" placeholder="Acompte de 30 % à la réservation…" value={draft.note} onChange={set('note')} />
          </div>
        </div>
      </Modal>
    </div>
  )
}
