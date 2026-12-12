import { NavLink, Navigate, Outlet, useLocation } from 'react-router-dom'
import { useAuth } from '../context.jsx'
import { LIB, MENUS } from '../data.js'
import { Btn, Logo } from './ui.jsx'

// Sidebar + barre supérieure partagées par toutes les pages après connexion
export default function Layout() {
  const { user, logout } = useAuth() // utilisateur renvoyé par l'API à la connexion
  const { pathname } = useLocation()
  if (!user) return <Navigate to="/" replace /> // non connecté → page de connexion

  const menu = MENUS[user.role] ?? [] // le menu dépend du rôle
  const titre = menu.find(([to]) => to === pathname)?.[1] ?? 'Rh_management'

  return (
    <div className="app">
      <aside className="sidebar">
        <div className="logo"><Logo size={72} /></div>
        {menu.map(([to, label]) => <NavLink key={to} to={to}>{label}</NavLink>)}
      </aside>
      <div>
        <header className="topbar">
          <h1>{titre}</h1>
          <div className="user">
            <div><b>{user.nom}</b><br /><small className="muted">{LIB[user.role]}{user.service ? ` · ${user.service}` : ''}</small></div>
            <Btn tone="muted" onClick={logout}>Déconnexion</Btn>
          </div>
        </header>
        <main className="content"><Outlet /></main>
      </div>
    </div>
  )
}
