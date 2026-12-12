import { NavLink, Outlet, useNavigate } from 'react-router-dom'
import { useAuth } from '../context/AuthContext'

const navigation = [
  { section: 'PILOTAGE', items: [
    { to: '/', label: 'Tableau de bord', icon: '▦', roles: ['Responsable RH','Administrateur','Chef de service'] },
  ]},
  { section: 'RECRUTEMENT', items: [
    { to: '/recrutement/offres', label: 'Offres d’emploi', icon: '▤', roles: ['Responsable RH','Administrateur','Candidat'] },
    { to: '/recrutement/candidatures', label: 'Candidatures', icon: '▧', roles: ['Responsable RH','Administrateur','Candidat'] },
    { to: '/recrutement/entretiens', label: 'Entretiens', icon: '◷', roles: ['Responsable RH','Administrateur','Candidat'] },
  ]},
  { section: 'GESTION DU PERSONNEL', items: [
    { to: '/rh/besoins', label: 'Besoins en personnel', icon: '＋', roles: ['Responsable RH','Administrateur','Chef de service'] },
    { to: '/rh/personnel', label: 'Personnel & contrats', icon: '♙', roles: ['Responsable RH','Administrateur','Chef de service'] },
    { to: '/rh/temps', label: 'Permissions & heures sup.', icon: '◷', roles: ['Responsable RH','Administrateur','Chef de service','Employé'] },
  ]},
  { section: 'RÉMUNÉRATION', items: [
    { to: '/paie', label: 'Paie & bulletins', icon: '▣', roles: ['Responsable RH','Administrateur'] },
    { to: '/mon-espace', label: 'Mon espace employé', icon: '◎', roles: ['Employé'] },
  ]},
  { section: 'RESSOURCES', items: [
    { to: '/referentiel', label: 'Droit & conformité', icon: '§', roles: ['Responsable RH','Administrateur','Chef de service','Employé'] },
  ]},
]
export default function ProtectedLayout() {
  const { user, logout } = useAuth(); const navigate = useNavigate()
  const signOut = () => { logout(); navigate('/connexion', { replace: true }) }
  return <div className="app-shell"><aside className="sidebar"><div className="brand"><span className="brand-mark">RH</span><div><b>RH Management</b><small>GESTION DU PERSONNEL</small></div></div><div className="sidebar-scroll">{navigation.map(group=>{const visible=group.items.filter(item=>item.roles.includes(user?.role));return visible.length?<div className="nav-group" key={group.section}><div className="nav-caption">{group.section}</div><nav>{visible.map(item=><NavLink end={item.to==='/'} key={item.to} to={item.to}><span className="nav-icon">{item.icon}</span>{item.label}</NavLink>)}</nav></div>:null})}</div><div className="sidebar-bottom"><span className="avatar">{user?.email?.slice(0,1).toUpperCase()}</span><div className="user-meta"><b>{user?.email}</b><small>{user?.role}</small></div><button className="logout" onClick={signOut} title="Déconnexion">↗</button></div></aside><main className="main-area"><header className="topbar"><span>RH Management <i>/</i> Espace de gestion</span><span className="connected"><i/> Session authentifiée</span></header><div className="page-content"><Outlet/></div></main></div>
}
