// Données de référence pour l'organisation du mariage : phases du
// rétroplanning, checklist par défaut, catégories de budget et de prestataires.
import { uid } from '../lib/format.js'

// Les grandes étapes du rétroplanning, de la plus lointaine au jour J.
export const PHASES = [
  { key: '12+', label: 'Plus de 12 mois avant', short: '12 mois +' },
  { key: '9-12', label: '9 à 12 mois avant', short: '9–12 mois' },
  { key: '6-9', label: '6 à 9 mois avant', short: '6–9 mois' },
  { key: '4-6', label: '4 à 6 mois avant', short: '4–6 mois' },
  { key: '2-4', label: '2 à 4 mois avant', short: '2–4 mois' },
  { key: '1', label: 'Le dernier mois', short: '1 mois' },
  { key: 'week', label: 'La dernière semaine', short: 'J–7' },
  { key: 'day', label: 'Le jour J', short: 'Jour J' },
]

export const PHASE_LABEL = Object.fromEntries(PHASES.map((p) => [p.key, p.label]))

// Modèle de rétroplanning : tâches classiques d'un mariage en France.
const TASK_SEED = [
  ['12+', 'Définir le style et l’ambiance du mariage'],
  ['12+', 'Établir une première estimation du budget'],
  ['12+', 'Dresser la liste préliminaire des invités'],
  ['12+', 'Choisir une ou plusieurs dates possibles'],
  ['12+', 'Visiter et réserver le lieu de réception'],

  ['9-12', 'Réserver le traiteur'],
  ['9-12', 'Réserver le photographe et/ou vidéaste'],
  ['9-12', 'Réserver le DJ ou le groupe de musique'],
  ['9-12', 'Réfléchir au thème et à la décoration'],
  ['9-12', 'Réserver la salle ou la mairie pour la cérémonie'],

  ['6-9', 'Choisir les tenues des mariés'],
  ['6-9', 'Sélectionner le fleuriste'],
  ['6-9', 'Choisir les témoins et le cortège'],
  ['6-9', 'Réserver les hébergements pour les invités'],
  ['6-9', 'Ouvrir une liste de mariage'],
  ['6-9', 'Créer le site internet du mariage'],

  ['4-6', 'Envoyer les faire-part'],
  ['4-6', 'Organiser la cérémonie (laïque, religieuse, civile)'],
  ['4-6', 'Goûter le menu et valider avec le traiteur'],
  ['4-6', 'Choisir les alliances'],
  ['4-6', 'Réserver la voiture / le moyen de transport'],

  ['2-4', 'Finaliser le plan de table'],
  ['2-4', 'Choisir les cadeaux d’invités'],
  ['2-4', 'Organiser l’enterrement de vie de garçon / de jeune fille'],
  ['2-4', 'Prévoir les essayages de tenues'],
  ['2-4', 'Définir le déroulé de la journée'],

  ['1', 'Relancer les invités sans réponse (RSVP)'],
  ['1', 'Communiquer le nombre final d’invités au traiteur'],
  ['1', 'Confirmer les horaires avec tous les prestataires'],
  ['1', 'Préparer les discours et animations'],
  ['1', 'Régler les soldes des prestataires'],

  ['week', 'Préparer la valise / trousse de secours du jour J'],
  ['week', 'Confirmer la météo et le plan B en cas de pluie'],
  ['week', 'Répéter la cérémonie'],
  ['week', 'Déposer la décoration sur le lieu si possible'],

  ['day', 'Profiter de chaque instant ❤'],
  ['day', 'Confier la coordination à un témoin ou un wedding planner'],
  ['day', 'Prévoir de manger et de s’hydrater'],
]

export function defaultTasks() {
  return TASK_SEED.map(([phase, title]) => ({
    id: uid('t_'),
    phase,
    title,
    done: false,
    custom: false,
  }))
}

// Catégories de budget avec une part indicative du budget total.
export const BUDGET_CATEGORIES = [
  { key: 'lieu', label: 'Lieu de réception', hint: 0.15 },
  { key: 'traiteur', label: 'Traiteur & boissons', hint: 0.3 },
  { key: 'photo', label: 'Photo & vidéo', hint: 0.1 },
  { key: 'musique', label: 'Musique & animation', hint: 0.08 },
  { key: 'tenues', label: 'Tenues & beauté', hint: 0.1 },
  { key: 'deco', label: 'Décoration & fleurs', hint: 0.08 },
  { key: 'papeterie', label: 'Faire-part & papeterie', hint: 0.03 },
  { key: 'alliances', label: 'Alliances', hint: 0.04 },
  { key: 'transport', label: 'Transport & hébergement', hint: 0.04 },
  { key: 'divers', label: 'Divers & imprévus', hint: 0.08 },
]

export const BUDGET_LABEL = Object.fromEntries(
  BUDGET_CATEGORIES.map((c) => [c.key, c.label]),
)

// Catégories de prestataires, dans l'ordre de priorité de réservation.
export const VENDOR_CATEGORIES = [
  { key: 'lieu', label: 'Lieu de réception', icon: '🏛️' },
  { key: 'traiteur', label: 'Traiteur', icon: '🍽️' },
  { key: 'photo', label: 'Photographe', icon: '📷' },
  { key: 'video', label: 'Vidéaste', icon: '🎥' },
  { key: 'musique', label: 'DJ / Musique', icon: '🎵' },
  { key: 'fleurs', label: 'Fleuriste', icon: '💐' },
  { key: 'deco', label: 'Décoration', icon: '🕯️' },
  { key: 'patisserie', label: 'Pâtissier / Gâteau', icon: '🎂' },
  { key: 'beaute', label: 'Coiffure & maquillage', icon: '💄' },
  { key: 'tenues', label: 'Tenues', icon: '👗' },
  { key: 'transport', label: 'Transport', icon: '🚗' },
  { key: 'officiant', label: 'Officiant de cérémonie', icon: '📜' },
  { key: 'autre', label: 'Autre', icon: '✨' },
]

export const VENDOR_LABEL = Object.fromEntries(
  VENDOR_CATEGORIES.map((c) => [c.key, c.label]),
)
export const VENDOR_ICON = Object.fromEntries(
  VENDOR_CATEGORIES.map((c) => [c.key, c.icon]),
)

export const VENDOR_STATUS = [
  { key: 'a_contacter', label: 'À contacter', tone: 'neutral' },
  { key: 'contacte', label: 'Contacté', tone: 'info' },
  { key: 'devis', label: 'Devis reçu', tone: 'warn' },
  { key: 'reserve', label: 'Réservé', tone: 'ok' },
]
export const VENDOR_STATUS_LABEL = Object.fromEntries(
  VENDOR_STATUS.map((s) => [s.key, s.label]),
)

// Groupes d'invités (côté famille / amis…).
export const GUEST_GROUPS = [
  'Famille (marié·e A)',
  'Famille (marié·e B)',
  'Amis',
  'Collègues',
  'Témoins',
  'Enfants',
  'Autre',
]

export const RSVP = [
  { key: 'pending', label: 'En attente', tone: 'neutral' },
  { key: 'yes', label: 'Présent·e', tone: 'ok' },
  { key: 'no', label: 'Absent·e', tone: 'no' },
]
export const RSVP_LABEL = Object.fromEntries(RSVP.map((r) => [r.key, r.label]))

// Déroulé type d'une journée de mariage, proposé au démarrage.
export function defaultSchedule() {
  return [
    ['14:00', 'Cérémonie civile (mairie)'],
    ['15:30', 'Cérémonie laïque / d’engagement'],
    ['16:30', 'Vin d’honneur & cocktail'],
    ['19:30', 'Entrée des mariés & dîner'],
    ['22:00', 'Ouverture du bal'],
    ['00:00', 'Pièce montée & soirée dansante'],
  ].map(([time, title]) => ({ id: uid('s_'), time, title, note: '' }))
}
