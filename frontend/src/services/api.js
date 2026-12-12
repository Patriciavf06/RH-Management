import axios from 'axios'

const api = axios.create({
  baseURL: import.meta.env.VITE_API_URL || 'http://127.0.0.1:8000/api/',
  headers: { 'Content-Type': 'application/json' },
  timeout: 15000,
})

api.interceptors.request.use((config) => {
  const token = localStorage.getItem('access_token')
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

let refreshing = false
let waiting = []
const resolveWaiting = (error, token = null) => {
  waiting.forEach(({ resolve, reject }) => (error ? reject(error) : resolve(token)))
  waiting = []
}

api.interceptors.response.use((response) => response, async (error) => {
  const original = error.config
  if (error.response?.status === 401 && !original?._retry && !original?.url?.includes('auth/login')) {
    const refresh = localStorage.getItem('refresh_token')
    if (!refresh) {
      localStorage.removeItem('access_token')
      localStorage.removeItem('refresh_token')
      window.dispatchEvent(new Event('rh:unauthorized'))
      return Promise.reject(error)
    }
    if (refreshing) {
      return new Promise((resolve, reject) => waiting.push({ resolve, reject }))
        .then((token) => { original.headers.Authorization = `Bearer ${token}`; return api(original) })
    }
    original._retry = true
    refreshing = true
    try {
      const { data } = await axios.post(`${api.defaults.baseURL}auth/refresh/`, { refresh })
      localStorage.setItem('access_token', data.access)
      resolveWaiting(null, data.access)
      original.headers.Authorization = `Bearer ${data.access}`
      return api(original)
    } catch (refreshError) {
      resolveWaiting(refreshError)
      localStorage.removeItem('access_token')
      localStorage.removeItem('refresh_token')
      window.dispatchEvent(new Event('rh:unauthorized'))
      return Promise.reject(refreshError)
    } finally { refreshing = false }
  }
  return Promise.reject(error)
})

export const apiError = (error) => {
  const data = error?.response?.data
  if (!data) return error?.message || 'Le serveur est injoignable.'
  if (typeof data === 'string') return data
  return data.detail || data.message || Object.entries(data).map(([key, value]) => `${key} : ${Array.isArray(value) ? value.join(', ') : value}`).join(' · ')
}

export default api
