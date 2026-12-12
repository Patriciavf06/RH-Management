import { useCallback, useEffect, useState } from 'react'

// URL de base de l'API Django (modifiable dans le fichier .env : VITE_API_URL)
const BASE = import.meta.env.VITE_API_URL || 'http://127.0.0.1:8000/api'

// Transforme une erreur DRF ({detail}, {champ:[...]} ou [...]) en phrase lisible
function messageErreur(d) {
  if (!d) return 'Erreur serveur'
  if (Array.isArray(d)) return d.join(' ')
  if (d.detail) return d.detail
  return Object.entries(d).map(([k, v]) => `${k} : ${[].concat(v).join(' ')}`).join(' · ')
}

// Envoie une requête JSON avec le jeton ; renvoie le JSON ou lève une Error au message lisible
async function requete(methode, chemin, corps) {
  const token = localStorage.getItem('token') // jeton enregistré à la connexion
  const rep = await fetch(BASE + chemin, {
    method: methode,
    headers: { 'Content-Type': 'application/json', ...(token && { Authorization: `Token ${token}` }) },
    body: corps ? JSON.stringify(corps) : undefined,
  })
  if (rep.status === 401 && token) { // jeton refusé : on vide la session et on revient à la connexion
    localStorage.clear()
    window.location.href = '/'
    return
  }
  const donnees = await rep.json().catch(() => null)
  if (!rep.ok) throw new Error(messageErreur(donnees))
  return donnees
}

// Raccourcis : api.get('/offres/'), api.post('/offres/', {...}), api.patch('/offres/1/', {...})
export const api = {
  get: (p) => requete('GET', p),
  post: (p, corps) => requete('POST', p, corps ?? {}),
  patch: (p, corps) => requete('PATCH', p, corps),
}

// Hook : charge un chemin de l'API (au montage et quand il change) ; recharger() relance l'appel
export function useApi(chemin) {
  const [data, setData] = useState(null)
  const [erreur, setErreur] = useState('')
  const recharger = useCallback(
    () => api.get(chemin).then((d) => { setData(d); setErreur('') }).catch((e) => setErreur(e.message)),
    [chemin]
  )
  useEffect(() => { recharger() }, [recharger])
  return { data, erreur, recharger }
}
