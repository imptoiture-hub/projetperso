// Encode les informations publiques du mariage dans le lien lui-même.
// Comme l'application n'a pas de serveur, c'est ce qui permet de partager le
// site avec des invités qui n'ont pas vos données en local : tout voyage
// (de façon compacte) dans le hash de l'URL.

// Seules les données nécessaires à la page publique sont incluses.
function publicSubset(data) {
  return {
    couple: data.couple,
    date: data.date,
    venue: data.venue,
    city: data.city,
    site: data.site,
    schedule: data.schedule,
  }
}

export function encodeShare(data) {
  try {
    const json = JSON.stringify(publicSubset(data))
    const bytes = new TextEncoder().encode(json)
    let binary = ''
    bytes.forEach((b) => {
      binary += String.fromCharCode(b)
    })
    return btoa(binary)
  } catch {
    return ''
  }
}

export function decodeShare(token) {
  try {
    const binary = atob(token)
    const bytes = Uint8Array.from(binary, (c) => c.charCodeAt(0))
    const json = new TextDecoder().decode(bytes)
    const parsed = JSON.parse(json)
    return parsed && typeof parsed === 'object' ? parsed : null
  } catch {
    return null
  }
}

// Récupère un éventuel jeton de partage « ?d=… » dans le hash courant.
export function shareTokenFromHash(hash = window.location.hash) {
  const q = hash.indexOf('?')
  if (q === -1) return null
  const params = new URLSearchParams(hash.slice(q + 1))
  return params.get('d')
}
