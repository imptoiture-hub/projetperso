// Aides liées aux dates et à la sélection quotidienne déterministe.
// La sélection est basée sur le numéro de jour calendaire local, afin que
// les deux partenaires voient la même question/défi le même jour.

const DAY_MS = 24 * 60 * 60 * 1000

export function startOfDay(date = new Date()) {
  const d = new Date(date)
  d.setHours(0, 0, 0, 0)
  return d
}

// Clé locale stable au format AAAA-MM-JJ.
export function dateKey(date = new Date()) {
  const d = startOfDay(date)
  const y = d.getFullYear()
  const m = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  return `${y}-${m}-${day}`
}

// Nombre de jours depuis l'époque, dérivé de la date calendaire locale.
export function dayNumber(date = new Date()) {
  return Math.floor(Date.parse(`${dateKey(date)}T00:00:00Z`) / DAY_MS)
}

// Index quotidien stable dans une liste de longueur `length`.
export function dailyIndex(length, offset = 0, date = new Date()) {
  if (!length) return 0
  return (((dayNumber(date) + offset) % length) + length) % length
}

// Différence (en jours entiers) entre deux clés AAAA-MM-JJ.
export function daysApart(keyA, keyB) {
  if (!keyA || !keyB) return null
  const a = Date.parse(`${keyA}T00:00:00Z`)
  const b = Date.parse(`${keyB}T00:00:00Z`)
  if (Number.isNaN(a) || Number.isNaN(b)) return null
  return Math.round((b - a) / DAY_MS)
}

// Nombre de jours écoulés depuis une date de départ (clé AAAA-MM-JJ).
export function daysSince(startKey, date = new Date()) {
  const diff = daysApart(startKey, dateKey(date))
  if (diff === null) return null
  return Math.max(0, diff)
}

export function formatLongDate(date = new Date()) {
  return new Intl.DateTimeFormat('fr-FR', {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
    year: 'numeric',
  }).format(date)
}

// Met une majuscule à la première lettre (ex. « lundi » -> « Lundi »).
export function capitalize(str) {
  if (!str) return ''
  return str.charAt(0).toUpperCase() + str.slice(1)
}
