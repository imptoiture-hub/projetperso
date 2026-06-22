import { useEffect, useState } from 'react'

// Persiste un état dans localStorage avec une valeur initiale de repli.
export function useLocalStorage(key, initialValue) {
  const [value, setValue] = useState(() => {
    try {
      const raw = window.localStorage.getItem(key)
      return raw !== null ? JSON.parse(raw) : initialValue
    } catch {
      return initialValue
    }
  })

  useEffect(() => {
    try {
      window.localStorage.setItem(key, JSON.stringify(value))
    } catch {
      // Stockage indisponible (navigation privée, quota dépassé…) : on ignore.
    }
  }, [key, value])

  return [value, setValue]
}
