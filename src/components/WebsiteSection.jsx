import { useState } from 'react'
import { useWedding } from '../store/wedding.jsx'
import { Card, PageHeader, Button } from './ui.jsx'
import PublicSite from './PublicSite.jsx'
import { encodeShare } from '../lib/share.js'

export default function WebsiteSection() {
  const { data, patchNested } = useWedding()
  const { site } = data
  const [copied, setCopied] = useState(false)

  const set = (key) => (e) => patchNested('site', { [key]: e.target.value })
  const toggle = (key) => () => patchNested('site', { [key]: !site[key] })

  // Le lien embarque les données publiques : partageable même sans serveur.
  const siteUrl = `${window.location.origin}${window.location.pathname}#/site?d=${encodeShare(data)}`

  function copyLink() {
    navigator.clipboard?.writeText(siteUrl).then(
      () => {
        setCopied(true)
        setTimeout(() => setCopied(false), 2000)
      },
      () => {},
    )
  }

  return (
    <div>
      <PageHeader
        eyebrow="Pour vos invités"
        title="Site du mariage"
        subtitle="Composez une jolie page à partager : date, lieu, programme et RSVP."
      >
        <Button variant="ghost" onClick={copyLink}>
          {copied ? '✓ Lien copié' : '🔗 Copier le lien'}
        </Button>
        <a
          href="#/site"
          className="inline-flex items-center justify-center gap-1.5 rounded-xl bg-blush-500 px-4 py-2 text-sm font-medium text-white transition hover:bg-blush-600"
        >
          Ouvrir le site ↗
        </a>
      </PageHeader>

      <div className="grid grid-cols-1 gap-6 xl:grid-cols-2">
        {/* Éditeur */}
        <Card className="space-y-5 p-6">
          <Field label="Titre / surtitre">
            <input className="field" placeholder="Nous nous marions !" value={site.title} onChange={set('title')} />
          </Field>

          <Field label="Mot d’accueil" hint="Affiché en grand sous vos prénoms.">
            <textarea
              rows={2}
              className="field resize-none"
              placeholder="Nous serions honoré·es de vous compter parmi nous…"
              value={site.message}
              onChange={set('message')}
            />
          </Field>

          <Field label="Notre histoire" hint="Quelques mots sur votre rencontre (optionnel).">
            <textarea
              rows={3}
              className="field resize-none"
              placeholder="Tout a commencé un soir d’été…"
              value={site.story}
              onChange={set('story')}
            />
          </Field>

          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <Field label="Cérémonie">
              <textarea
                rows={2}
                className="field resize-none"
                placeholder="14h — Mairie de…"
                value={site.ceremony}
                onChange={set('ceremony')}
              />
            </Field>
            <Field label="Réception">
              <textarea
                rows={2}
                className="field resize-none"
                placeholder="16h30 — Domaine…"
                value={site.reception}
                onChange={set('reception')}
              />
            </Field>
          </div>

          <Field label="Dress code">
            <input className="field" placeholder="Tenue de cocktail, touches de vert sauge" value={site.dressCode} onChange={set('dressCode')} />
          </Field>

          <Field label="Informations pratiques" hint="Parking, hébergements, navette…">
            <textarea
              rows={3}
              className="field resize-none"
              placeholder="Hébergements à proximité, parking sur place…"
              value={site.practical}
              onChange={set('practical')}
            />
          </Field>

          <Field label="Mot pour le RSVP">
            <input
              className="field"
              placeholder="Merci de confirmer avant le 1er juin"
              value={site.rsvpNote}
              onChange={set('rsvpNote')}
            />
          </Field>

          <Field label="Contact RSVP" hint="Un e-mail devient un bouton « Confirmer ». Sinon, affiché tel quel.">
            <input className="field" placeholder="rsvp@notremariage.fr" value={site.rsvpContact} onChange={set('rsvpContact')} />
          </Field>

          <div className="flex flex-wrap gap-2 pt-1">
            <Toggle active={site.showCountdown} onClick={toggle('showCountdown')}>
              Compte à rebours
            </Toggle>
            <Toggle active={site.showSchedule} onClick={toggle('showSchedule')}>
              Déroulé de la journée
            </Toggle>
          </div>
        </Card>

        {/* Aperçu en direct */}
        <div>
          <p className="mb-2 text-xs font-medium uppercase tracking-wide text-ink/45">
            Aperçu en direct
          </p>
          <div className="overflow-hidden rounded-2xl border border-blush-100 shadow-card">
            <div className="max-h-[80vh] overflow-y-auto bg-cream">
              <PublicSite embedded />
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

function Field({ label, hint, children }) {
  return (
    <div>
      <label className="label">{label}</label>
      {children}
      {hint && <p className="mt-1 text-xs text-ink/40">{hint}</p>}
    </div>
  )
}

function Toggle({ active, onClick, children }) {
  return (
    <button
      type="button"
      onClick={onClick}
      className={`rounded-full px-3.5 py-1.5 text-sm font-medium transition ${
        active
          ? 'bg-sage-100 text-sage-700 ring-1 ring-inset ring-sage-200'
          : 'bg-ink/5 text-ink/40'
      }`}
    >
      {active ? '✓ ' : ''}
      {children}
    </button>
  )
}
