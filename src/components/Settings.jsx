import { useRef, useState } from 'react'
import { useWedding } from '../store/wedding.jsx'
import { Card, PageHeader, Button } from './ui.jsx'

export default function Settings() {
  const { data, patch, patchNested, replaceAll, resetAll } = useWedding()
  const fileRef = useRef(null)
  const [message, setMessage] = useState(null)

  const setCouple = (key) => (e) => patchNested('couple', { [key]: e.target.value })
  const setField = (key, asNumber = false) => (e) =>
    patch({ [key]: asNumber ? Number(e.target.value) || 0 : e.target.value })

  function exportData() {
    const blob = new Blob([JSON.stringify(data, null, 2)], { type: 'application/json' })
    const url = URL.createObjectURL(blob)
    const a = document.createElement('a')
    const stamp = data.date || 'mariage'
    a.href = url
    a.download = `jour-j-${stamp}.json`
    a.click()
    URL.revokeObjectURL(url)
    flash('Sauvegarde téléchargée ✓')
  }

  function importData(e) {
    const file = e.target.files?.[0]
    if (!file) return
    const reader = new FileReader()
    reader.onload = () => {
      try {
        const parsed = JSON.parse(reader.result)
        if (!parsed || typeof parsed !== 'object') throw new Error('format')
        replaceAll({ ...parsed, setup: true })
        flash('Données restaurées ✓')
      } catch {
        flash('Fichier invalide ✗')
      }
    }
    reader.readAsText(file)
    e.target.value = ''
  }

  function flash(text) {
    setMessage(text)
    setTimeout(() => setMessage(null), 2500)
  }

  function reset() {
    if (
      window.confirm(
        'Tout effacer et recommencer ? Cette action est irréversible. Pensez à exporter une sauvegarde avant.',
      )
    ) {
      resetAll()
    }
  }

  return (
    <div>
      <PageHeader eyebrow="Paramètres" title="Réglages" subtitle="Vos informations et la sauvegarde de vos données." />

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        {/* Détails du mariage */}
        <Card className="space-y-4 p-6">
          <h2 className="font-display text-xl font-semibold text-ink">Détails du mariage</h2>
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="label">Premier prénom</label>
              <input className="field" value={data.couple.a} onChange={setCouple('a')} />
            </div>
            <div>
              <label className="label">Second prénom</label>
              <input className="field" value={data.couple.b} onChange={setCouple('b')} />
            </div>
          </div>
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="label">Date</label>
              <input type="date" className="field" value={data.date} onChange={setField('date')} />
            </div>
            <div>
              <label className="label">Ville</label>
              <input className="field" value={data.city} onChange={setField('city')} />
            </div>
          </div>
          <div>
            <label className="label">Lieu de réception</label>
            <input className="field" value={data.venue} onChange={setField('venue')} />
          </div>
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="label">Budget prévu (€)</label>
              <input
                type="number"
                min="0"
                step="500"
                className="field"
                value={data.budgetTarget}
                onChange={setField('budgetTarget', true)}
              />
            </div>
            <div>
              <label className="label">Invités estimés</label>
              <input
                type="number"
                min="0"
                step="5"
                className="field"
                value={data.guestsTarget}
                onChange={setField('guestsTarget', true)}
              />
            </div>
          </div>
        </Card>

        {/* Sauvegarde & données */}
        <div className="space-y-6">
          <Card className="space-y-4 p-6">
            <h2 className="font-display text-xl font-semibold text-ink">Sauvegarde</h2>
            <p className="text-sm text-ink/55">
              Vos données vivent uniquement dans ce navigateur. Exportez régulièrement une
              sauvegarde, et restaurez-la sur un autre appareil au besoin.
            </p>
            <div className="flex flex-wrap gap-2">
              <Button variant="sage" onClick={exportData}>
                ⬇ Exporter
              </Button>
              <Button variant="ghost" onClick={() => fileRef.current?.click()}>
                ⬆ Restaurer
              </Button>
              <input
                ref={fileRef}
                type="file"
                accept="application/json,.json"
                className="hidden"
                onChange={importData}
              />
            </div>
            {message && <p className="text-sm font-medium text-sage-600">{message}</p>}
          </Card>

          <Card className="space-y-3 p-6">
            <h2 className="font-display text-xl font-semibold text-ink">Zone sensible</h2>
            <p className="text-sm text-ink/55">
              Effacer toutes les données et revenir à l’écran de départ.
            </p>
            <Button variant="danger" onClick={reset}>
              Tout réinitialiser
            </Button>
          </Card>
        </div>
      </div>
    </div>
  )
}
