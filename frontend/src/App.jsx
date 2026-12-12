import { HashRouter, Navigate, Route, Routes } from 'react-router-dom'
import { AuthProvider, useAuth } from './context/AuthContext'
import ProtectedLayout from './components/ProtectedLayout'
import LoginPage from './pages/LoginPage'
import DashboardPage from './pages/DashboardPage'
import OffersPage from './pages/OffersPage'
import ApplicationsPage from './pages/ApplicationsPage'
import InterviewsPage from './pages/InterviewsPage'
import NeedsPage from './pages/NeedsPage'
import PersonnelPage from './pages/PersonnelPage'
import TimeManagementPage from './pages/TimeManagementPage'
import PayrollPage from './pages/PayrollPage'
import EmployeeSpacePage from './pages/EmployeeSpacePage'
import LegalPage from './pages/LegalPage'
import './App.css'

function RequireAuth({ children, roles }) {
  const { user, loading } = useAuth()
  if (loading) return <div className="screen-loading">Vérification de la session…</div>
  if (!user) return <Navigate to="/connexion" replace />
  if (roles && !roles.includes(user.role)) return <Navigate to={user.role === 'Candidat' ? '/recrutement/offres' : user.role === 'Employé' ? '/mon-espace' : '/'} replace />
  return children
}
function AppRoutes() {
  const { user, loading } = useAuth()
  if (loading) return <div className="screen-loading">Initialisation de RH Management…</div>
  const dashboardRoles = ['Responsable RH','Administrateur','Chef de service']
  const staffRoles = ['Responsable RH','Administrateur','Chef de service']
  const hrRoles = ['Responsable RH','Administrateur']
  return <Routes>
    <Route path="/connexion" element={user ? <Navigate to={user.role==='Candidat'?'/recrutement/offres':user.role==='Employé'?'/mon-espace':'/'} replace/> : <LoginPage/>}/>
    <Route element={<RequireAuth><ProtectedLayout/></RequireAuth>}>
      <Route index element={<RequireAuth roles={dashboardRoles}><DashboardPage/></RequireAuth>}/>
      <Route path="recrutement/offres" element={<RequireAuth roles={['Responsable RH','Administrateur','Candidat']}><OffersPage/></RequireAuth>}/>
      <Route path="recrutement/candidatures" element={<RequireAuth roles={['Responsable RH','Administrateur','Candidat']}><ApplicationsPage/></RequireAuth>}/>
      <Route path="recrutement/entretiens" element={<RequireAuth roles={['Responsable RH','Administrateur','Candidat']}><InterviewsPage/></RequireAuth>}/>
      <Route path="rh/besoins" element={<RequireAuth roles={staffRoles}><NeedsPage/></RequireAuth>}/>
      <Route path="rh/personnel" element={<RequireAuth roles={staffRoles}><PersonnelPage/></RequireAuth>}/>
      <Route path="rh/temps" element={<RequireAuth roles={[...staffRoles,'Employé']}><TimeManagementPage/></RequireAuth>}/>
      <Route path="paie" element={<RequireAuth roles={hrRoles}><PayrollPage/></RequireAuth>}/>
      <Route path="mon-espace" element={<RequireAuth roles={['Employé']}><EmployeeSpacePage/></RequireAuth>}/>
      <Route path="referentiel" element={<RequireAuth roles={['Responsable RH','Administrateur','Chef de service','Employé']}><LegalPage/></RequireAuth>}/>
    </Route>
    <Route path="*" element={<Navigate to={user ? (user.role==='Candidat'?'/recrutement/offres':user.role==='Employé'?'/mon-espace':'/') : '/connexion'} replace/>}/>
  </Routes>
}
export default function App(){
  return (
    <HashRouter>
      <AuthProvider>
        <AppRoutes/>
      </AuthProvider>
    </HashRouter>
  )
}