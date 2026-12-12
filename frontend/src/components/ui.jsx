import { useState } from 'react'
import { LIB } from '../data.js'

// Couleur d'un badge selon le code de statut renvoyé par l'API
const TONE = { PUBLIEE: 'ok', BROUILLON: 'warn', CLOTUREE: 'muted', RECUE: 'blue', PRESELECTIONNEE: 'ok', ENTRETIEN: 'warn', RETENUE: 'ok', REJETEE: 'err',
  EN_ATTENTE: 'warn', APPROUVEE: 'ok', REFUSEE: 'err', COMPLEMENT: 'blue', OUVERTE: 'warn', CALCULEE: 'blue', VALIDEE: 'ok', CALCULE: 'blue', VALIDE: 'ok' }

// Pastille de statut : affiche le libellé français du code
export const Badge = ({ children, tone }) => <span className={'badge t-' + (tone ?? TONE[children] ?? 'muted')}>{LIB[children] ?? children}</span>
// Bouton (tone = couleur : blue, ok, err, muted ; navy par défaut)
export const Btn = ({ tone, ...p }) => <button className={'btn' + (tone ? ' t-' + tone : '')} {...p} />
// Bloc blanc avec titre facultatif
export const Card = ({ titre, children }) => <section className="card">{titre && <h3>{titre}</h3>}{children}</section>
// Carte d'indicateur : libellé, grande valeur, sous-texte coloré
export const Kpi = ({ label, valeur, sous, tone = 'blue' }) => (
  <div className="card kpi"><small>{label}</small><strong>{valeur}</strong><small className={'sub t-' + tone}>{sous}</small></div>
)
// Fenêtre modale : un clic sur le fond la ferme
export const Modal = ({ titre, onClose, children }) => (
  <div className="overlay" onClick={onClose}>
    <div className="modal" onClick={(e) => e.stopPropagation()}><h3>{titre}</h3>{children}</div>
  </div>
)

// Formats d'affichage : montants en FCFA et dates françaises
export const fcfa = (n) => (n == null ? '—' : Number(n).toLocaleString('fr-FR') + ' FCFA')
export const dateFr = (d) => (d ? new Date(d).toLocaleDateString('fr-FR') : '—')

// Affiché tant que l'API n'a pas répondu (ou si elle renvoie une erreur)
export const Etat = ({ erreur }) => (erreur ? <Card><p className="erreur">{erreur}</p></Card> : <p className="muted">Chargement…</p>)

// Tableau : cols = [{ h: 'Titre', k: 'clé' }] ou [{ h, render: (ligne) => JSX }]
export const Table = ({ cols, rows }) => (
  <div className="card table-wrap" style={{ padding: 0 }}>
    <table className="table">
      <thead><tr>{cols.map((c) => <th key={c.h}>{c.h}</th>)}</tr></thead>
      <tbody>{rows.map((r, i) => <tr key={r.id ?? i}>{cols.map((c) => <td key={c.h}>{c.render ? c.render(r) : r[c.k]}</td>)}</tr>)}</tbody>
    </table>
  </div>
)

// Garde uniquement les champs du formulaire, sans les valeurs vides (corps envoyé à l'API)
export const corpsDe = (champs, v) => Object.fromEntries(champs.filter((c) => v[c.k] !== undefined && v[c.k] !== '').map((c) => [c.k, v[c.k]]))

// Formulaire générique : champs = [{ k, label, type: text|number|date|datetime-local|textarea|select, options: [[valeur, libellé]] }]
export function Formulaire({ champs, valeurs, setValeurs, onSubmit, bouton = 'Enregistrer' }) {
  const maj = (k, v) => setValeurs({ ...valeurs, [k]: v }) // met à jour un seul champ
  return (
    <form className="stack" onSubmit={(e) => { e.preventDefault(); onSubmit() }}>
      {champs.map((c) => {
        const p = { value: valeurs[c.k] ?? '', onChange: (e) => maj(c.k, e.target.value) } // props communes
        return (
          <label className="field" key={c.k}>{c.label}
            {c.type === 'select' ? <select {...p}><option value="">—</option>{c.options.map(([v, l]) => <option key={v} value={v}>{l}</option>)}</select>
              : c.type === 'textarea' ? <textarea rows="3" {...p} />
              : <input type={c.type || 'text'} {...p} />}
          </label>
        )
      })}
      <Btn>{bouton}</Btn>
    </form>
  )
}

// Logo officiel : à placer dans public/logo.png (jamais redessiné ici)
export function Logo({ size = 72 }) {
  const [absent, setAbsent] = useState(false)
  return absent
    ? <div className="logo-vide" style={{ width: size, height: size }}>RH</div>
    : <img src="/logo.png" width={size} height={size} alt="Rh_management" style={{ borderRadius: size * 0.22 }} onError={() => setAbsent(true)} />
}
