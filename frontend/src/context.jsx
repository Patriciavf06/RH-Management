import { createContext, useContext, useState } from 'react'
import { api } from './api.js'

const Ctx = createContext(null)

// Fournit l'utilisateur connecté (nom, rôle, service) à toute l'application
export function AuthProvider({ children }) {
  // On restaure la session enregistrée dans le navigateur (si elle existe)
  const [user, setUser] = useState(() => JSON.parse(localStorage.getItem('user') || 'null'))

  // Appelle POST /api/auth/login/ ; enregistre le jeton et le profil renvoyés par Django
  const login = async (email, password) => {
    const r = await api.post('/auth/login/', { email, password })
    localStorage.setItem('token', r.token)
    localStorage.setItem('user', JSON.stringify(r.user))
    setUser(r.user)
    return r.user
  }
  // Déconnexion : on efface le jeton et le profil
  const logout = () => { localStorage.clear(); setUser(null) }

  return <Ctx.Provider value={{ user, login, logout }}>{children}</Ctx.Provider>
}
export const useAuth = () => useContext(Ctx)
