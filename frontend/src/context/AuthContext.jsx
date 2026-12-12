import { createContext, useContext, useEffect, useMemo, useState } from 'react'
import api, { apiError } from '../services/api'

const AuthContext = createContext(null)
export function AuthProvider({ children }) {
  const [user, setUser] = useState(null)
  const [loading, setLoading] = useState(true)

  const logout = () => {
    localStorage.removeItem('access_token')
    localStorage.removeItem('refresh_token')
    setUser(null)
  }

  useEffect(() => {
    const unauthorized = () => setUser(null)
    window.addEventListener('rh:unauthorized', unauthorized)
    const token = localStorage.getItem('access_token')
    if (!token) { setLoading(false); return () => window.removeEventListener('rh:unauthorized', unauthorized) }
    api.get('auth/me/').then(({ data }) => setUser(data)).catch(logout).finally(() => setLoading(false))
    return () => window.removeEventListener('rh:unauthorized', unauthorized)
  }, [])

  const login = async (email, password) => {
    try {
      const { data } = await api.post('auth/login/', { email, password })
      localStorage.setItem('access_token', data.access)
      localStorage.setItem('refresh_token', data.refresh)
      const profile = await api.get('auth/me/')
      setUser(profile.data)
      return profile.data
    } catch (error) { throw new Error(apiError(error)) }
  }

  const value = useMemo(() => ({ user, loading, login, logout }), [user, loading])
  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>
}
export const useAuth = () => useContext(AuthContext)
