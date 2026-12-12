// Menus de la sidebar selon le rôle renvoyé par l'API : [chemin, libellé]
export const MENUS = {
  RH: [['/dashboard', 'Tableau de bord'], ['/recrutement', 'Recrutement'], ['/paie', 'Paie et rémunération'], ['/contrats', 'Contrats et affectations'], ['/demandes', 'Demandes en personnel']],
  CHEF_SERVICE: [['/chef', 'Tableau de bord'], ['/equipe', 'Mon équipe'], ['/demandes', 'Demandes en personnel']],
  EMPLOYE: [['/espace', 'Mon espace'], ['/bulletins', 'Mes bulletins de paie']],
}
// Libellés affichés pour les codes renvoyés par l'API (statuts, étapes, priorités, rôles)
export const LIB = {
  BROUILLON: 'Brouillon', PUBLIEE: 'Publiée', CLOTUREE: 'Clôturée',
  RECUE: 'Reçue', PRESELECTIONNEE: 'Présélectionnée', ENTRETIEN: 'Entretien', RETENUE: 'Retenue', REJETEE: 'Rejetée',
  EN_ATTENTE: 'En attente', APPROUVEE: 'Approuvée', REFUSEE: 'Refusée', COMPLEMENT: 'Complément demandé',
  OUVERTE: 'Ouverte', CALCULEE: 'Calculée', VALIDEE: 'Validée', CALCULE: 'Calculé', VALIDE: 'Validé',
  BASSE: 'Basse', NORMALE: 'Normale', HAUTE: 'Haute',
  RH: 'Responsable RH', CHEF_SERVICE: 'Chef de service', EMPLOYE: 'Employé',
}
// Ordre des étapes d'une candidature (colonnes du kanban)
export const ETAPES = ['RECUE', 'PRESELECTIONNEE', 'ENTRETIEN', 'RETENUE', 'REJETEE']
