// Aides de dates pour l'organisation du mariage : compte à rebours,
// formatage en français et calculs simples sur des dates ISO (AAAA-MM-JJ).

const DAY_MS = 24 * 60 * 60 * 1000

export function startOfToday() {
  const d = new Date()
  d.setHours(0, 0, 0, 0)
  return d
}

// Convertit une clé ISO (AAAA-MM-JJ) en Date locale à minuit.
export function fromISO(iso) {
  if (!iso) return null
  const [y, m, d] = iso.split('-').map(Number)
  if (!y || !m || !d) return null
  return new Date(y, m - 1, d)
}

// Date du jour au format ISO (AAAA-MM-JJ).
export function todayISO() {
  const d = startOfToday()
  const m = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  return `${d.getFullYear()}-${m}-${day}`
}

// Nombre de jours entiers d'aujourd'hui jusqu'à la date donnée (négatif si passée).
export function daysUntil(iso) {
  const target = fromISO(iso)
  if (!target) return null
  return Math.round((target.getTime() - startOfToday().getTime()) / DAY_MS)
}

// Décompose un nombre de jours en mois / semaines / jours approximatifs.
export function breakdown(days) {
  if (days == null) return null
  const abs = Math.abs(days)
  const months = Math.floor(abs / 30)
  const weeks = Math.floor((abs % 30) / 7)
  const remDays = abs % 7
  return { months, weeks, days: remDays }
}

export function formatLongDate(iso) {
  const d = fromISO(iso)
  if (!d) return ''
  return new Intl.DateTimeFormat('fr-FR', {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
    year: 'numeric',
  }).format(d)
}

export function formatShortDate(iso) {
  const d = fromISO(iso)
  if (!d) return ''
  return new Intl.DateTimeFormat('fr-FR', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
  }).format(d)
}

export function capitalize(str) {
  if (!str) return ''
  return str.charAt(0).toUpperCase() + str.slice(1)
}
