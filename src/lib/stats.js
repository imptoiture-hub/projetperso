// Calculs agrégés dérivés des données du mariage, partagés par le tableau de
// bord et les différentes sections.

export function taskStats(tasks = []) {
  const total = tasks.length
  const done = tasks.filter((t) => t.done).length
  return { total, done, pct: total ? Math.round((done / total) * 100) : 0 }
}

// Nombre de personnes représentées par un invité : lui-même + ses accompagnants.
export function headcount(guest) {
  return 1 + (Number(guest.party) || 0)
}

export function guestStats(guests = []) {
  let yesPeople = 0
  let pending = 0
  let no = 0
  let yes = 0
  for (const g of guests) {
    if (g.rsvp === 'yes') {
      yes += 1
      yesPeople += headcount(g)
    } else if (g.rsvp === 'no') {
      no += 1
    } else {
      pending += 1
    }
  }
  return { records: guests.length, yes, no, pending, yesPeople }
}

export function budgetStats(items = [], target = 0) {
  let estimated = 0
  let actual = 0
  let paid = 0
  for (const it of items) {
    estimated += Number(it.estimated) || 0
    actual += Number(it.actual) || 0
    paid += Number(it.paid) || 0
  }
  // Dépense engagée : le coût réel s'il est connu, sinon l'estimation.
  const committed = items.reduce(
    (sum, it) => sum + (Number(it.actual) || Number(it.estimated) || 0),
    0,
  )
  return {
    estimated,
    actual,
    paid,
    committed,
    remainingToPay: Math.max(0, committed - paid),
    remainingBudget: target - committed,
    target,
  }
}

export function vendorStats(vendors = []) {
  const total = vendors.length
  const booked = vendors.filter((v) => v.status === 'reserve').length
  return { total, booked }
}
