import { createContext, useCallback, useContext, useMemo } from 'react'
import { useLocalStorage } from '../hooks/useLocalStorage.js'
import { uid } from '../lib/format.js'
import { defaultTasks, defaultSchedule } from '../data/wedding.js'

// Toutes les données du mariage tiennent dans un seul objet, persisté en local.
// Ce choix facilite la sauvegarde / restauration (export-import JSON).
const STORAGE_KEY = 'jourj.data'

// Les collections (tableaux d'objets) gérées de façon générique.
export const COLLECTIONS = ['tasks', 'budgetItems', 'guests', 'vendors', 'tables', 'schedule']

export function emptyData() {
  return {
    setup: false,
    couple: { a: '', b: '' },
    date: '',
    venue: '',
    city: '',
    budgetTarget: 20000,
    guestsTarget: 100,
    tasks: [],
    budgetItems: [],
    guests: [],
    vendors: [],
    tables: [],
    schedule: [],
    site: {
      title: '',
      message: '',
      story: '',
      ceremony: '',
      reception: '',
      dressCode: '',
      practical: '',
      rsvpNote: '',
      rsvpContact: '',
      showCountdown: true,
      showSchedule: true,
    },
  }
}

const WeddingContext = createContext(null)

export function WeddingProvider({ children }) {
  const [data, setData] = useLocalStorage(STORAGE_KEY, emptyData())

  // Fusionne des champs de premier niveau (date, lieu, budget, site…).
  const patch = useCallback(
    (partial) => setData((prev) => ({ ...prev, ...partial })),
    [setData],
  )

  // Fusionne des champs imbriqués sous une clé objet (ex. « site », « couple »).
  const patchNested = useCallback(
    (key, partial) =>
      setData((prev) => ({ ...prev, [key]: { ...prev[key], ...partial } })),
    [setData],
  )

  const addItem = useCallback(
    (collection, item) => {
      const withId = { id: uid(collection[0] + '_'), ...item }
      setData((prev) => ({ ...prev, [collection]: [...prev[collection], withId] }))
      return withId
    },
    [setData],
  )

  const updateItem = useCallback(
    (collection, id, partial) =>
      setData((prev) => ({
        ...prev,
        [collection]: prev[collection].map((it) =>
          it.id === id
            ? { ...it, ...(typeof partial === 'function' ? partial(it) : partial) }
            : it,
        ),
      })),
    [setData],
  )

  const removeItem = useCallback(
    (collection, id) =>
      setData((prev) => {
        const next = { ...prev, [collection]: prev[collection].filter((it) => it.id !== id) }
        // Si on supprime une table, on libère les invités qui y étaient placés.
        if (collection === 'tables') {
          next.guests = prev.guests.map((g) => (g.tableId === id ? { ...g, tableId: '' } : g))
        }
        return next
      }),
    [setData],
  )

  // Première configuration : on garnit le rétroplanning et le déroulé types.
  const initWedding = useCallback(
    (info) =>
      setData((prev) => ({
        ...prev,
        ...info,
        setup: true,
        tasks: prev.tasks.length ? prev.tasks : defaultTasks(),
        schedule: prev.schedule.length ? prev.schedule : defaultSchedule(),
        site: {
          ...prev.site,
          title: prev.site.title || `${info.couple?.a || ''} & ${info.couple?.b || ''}`.trim(),
        },
      })),
    [setData],
  )

  const resetAll = useCallback(() => setData(emptyData()), [setData])

  // Restauration depuis une sauvegarde : on complète les champs manquants,
  // y compris dans les objets imbriqués (couple, site).
  const replaceAll = useCallback(
    (incoming) => {
      const base = emptyData()
      setData({
        ...base,
        ...incoming,
        couple: { ...base.couple, ...incoming?.couple },
        site: { ...base.site, ...incoming?.site },
      })
    },
    [setData],
  )

  const value = useMemo(
    () => ({
      data,
      patch,
      patchNested,
      addItem,
      updateItem,
      removeItem,
      initWedding,
      resetAll,
      replaceAll,
    }),
    [data, patch, patchNested, addItem, updateItem, removeItem, initWedding, resetAll, replaceAll],
  )

  return <WeddingContext.Provider value={value}>{children}</WeddingContext.Provider>
}

export function useWedding() {
  const ctx = useContext(WeddingContext)
  if (!ctx) throw new Error('useWedding doit être utilisé dans un WeddingProvider')
  return ctx
}
