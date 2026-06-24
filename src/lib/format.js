// Formatage des montants en euros.

const EUR = new Intl.NumberFormat('fr-FR', {
  style: 'currency',
  currency: 'EUR',
  maximumFractionDigits: 0,
})

const EUR2 = new Intl.NumberFormat('fr-FR', {
  style: 'currency',
  currency: 'EUR',
  minimumFractionDigits: 2,
  maximumFractionDigits: 2,
})

// Montant arrondi (ex. « 1 200 € »). Utilise les décimales si demandé.
export function euros(value, withCents = false) {
  const n = Number(value) || 0
  return withCents ? EUR2.format(n) : EUR.format(n)
}

// Identifiant court et unique, sans dépendance externe.
export function uid(prefix = '') {
  const rand =
    typeof crypto !== 'undefined' && crypto.randomUUID
      ? crypto.randomUUID().slice(0, 8)
      : Math.random().toString(36).slice(2, 10)
  return `${prefix}${rand}`
}
