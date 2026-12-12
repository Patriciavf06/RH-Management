import { useEffect, useState } from 'react'
import api, { apiError } from '../services/api'
import { useAuth } from '../context/AuthContext'
const stages = ['recue', 'preselection', 'entretien', 'retenue', 'rejetee', 'retiree']
export default function ApplicationsPage() {
  const { user } = useAuth()
  const isRH = ['Responsable RH', 'Administrateur'].includes(user?.role)
  const [items, setItems] = useState([]); const [error, setError] = useState('')
  const load = () => api.get('candidatures/').then(({ data }) => setItems(data.results || data)).catch((e) => setError(apiError(e)))
  useEffect(() => { load() }, [])
  const update = async (item, etape) => { try { await api.post(`candidatures/${item.id_candidature}/change_stage/`, { etape }); await load() } catch (e) { setError(apiError(e)) } }
  return <><div className="page-heading"><div><p className="eyebrow">RECRUTEMENT</p><h1>{isRH ? 'Suivi des candidatures' : 'Mes candidatures'}</h1><p className="muted">Suivi des dossiers et progression dans le processus de sélection.</p></div></div>{error && <div className="alert error">{error}</div>}<section className="panel"><div className="panel-title"><div><h2>Dossiers de candidature</h2><p>{items.length} candidature(s) chargée(s) depuis PostgreSQL</p></div></div><div className="table-wrap"><table><thead><tr><th>OFFRE</th><th>CANDIDAT</th><th>DATE</th><th>ÉTAPE</th>{isRH && <th>MISE À JOUR</th>}</tr></thead><tbody>{items.map((item) => <tr key={item.id_candidature}><td>{item.id_offre?.titre || `Offre #${item.id_offre}`}</td><td>{item.id_candidat?.prenom || ''} {item.id_candidat?.nom || `Candidat #${item.id_candidat}`}</td><td>{item.date_candidature ? new Date(item.date_candidature).toLocaleDateString('fr-FR') : '—'}</td><td><span className={`status ${item.etape}`}>{item.etape}</span></td>{isRH && <td><select value={item.etape} onChange={(e) => update(item, e.target.value)}>{stages.map((s) => <option key={s}>{s}</option>)}</select></td>}</tr>)}</tbody></table>{!items.length && <p className="empty">Aucune candidature enregistrée.</p>}</div></section></>
}
