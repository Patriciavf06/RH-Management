import { useState } from 'react'
import { Navigate, useNavigate } from 'react-router-dom'
import { useAuth } from '../context/AuthContext'

export default function LoginPage() {
  const { user, login } = useAuth()
  const navigate = useNavigate()
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [error, setError] = useState('')
  const [busy, setBusy] = useState(false)
  if (user) return <Navigate to="/" replace />
  const submit = async (event) => {
    event.preventDefault(); setError(''); setBusy(true)
    try { await login(email.trim(), password); navigate('/', { replace: true }) }
    catch (err) { setError(err.message) }
    finally { setBusy(false) }
  }
  return <main className="login-page"><section className="login-brand"><div className="brand-mark large">RH</div><p className="eyebrow">PLATEFORME DE GESTION RH</p><h1>Pilotez vos ressources humaines avec clarté.</h1><p>Une plateforme centralisée pour le recrutement, le suivi du personnel et la gestion administrative.</p><div className="login-footer">RH Management · Groupe 35</div></section><section className="login-panel"><form onSubmit={submit} className="login-form"><p className="eyebrow">ESPACE SÉCURISÉ</p><h2>Connexion</h2><p className="muted">Utilisez vos identifiants de compte.</p><label>Adresse e-mail<input type="email" autoComplete="username" required value={email} onChange={(e) => setEmail(e.target.value)} placeholder="nom@entreprise.cm" /></label><label>Mot de passe<input type="password" autoComplete="current-password" required value={password} onChange={(e) => setPassword(e.target.value)} placeholder="Votre mot de passe" /></label>{error && <div className="alert error">{error}</div>}<button className="primary full" disabled={busy}>{busy ? 'Connexion…' : 'Se connecter'} <span>→</span></button><p className="login-hint">L’authentification est vérifiée par Django à partir des comptes PostgreSQL. Aucun compte de démonstration fictif n’est utilisé.</p></form></section></main>
}
