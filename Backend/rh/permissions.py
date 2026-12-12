from rest_framework.permissions import BasePermission


class ModuleAccess(BasePermission):
    """Filtre d'accès aux modules ; le périmètre des lignes est filtré dans get_queryset."""
    ALLOWED = {
        "comptes": {"Administrateur", "Responsable RH"},
        "roles": {"Administrateur", "Responsable RH"},
        "droits": {"Administrateur", "Responsable RH"},
        "offres": {"Administrateur", "Responsable RH", "Chef de service", "Candidat"},
        "candidatures": {"Administrateur", "Responsable RH", "Candidat"},
        "entretiens": {"Administrateur", "Responsable RH", "Candidat"},
        "employes": {"Administrateur", "Responsable RH", "Chef de service", "Employé"},
        "services": {"Administrateur", "Responsable RH", "Chef de service"},
        "candidats": {"Administrateur", "Responsable RH", "Candidat"},
        "besoins": {"Administrateur", "Responsable RH", "Chef de service"},
        "contrats": {"Administrateur", "Responsable RH", "Chef de service", "Employé"},
        "affectations": {"Administrateur", "Responsable RH", "Chef de service", "Employé"},
        "permissions": {"Administrateur", "Responsable RH", "Chef de service", "Employé"},
        "heures-sup": {"Administrateur", "Responsable RH", "Chef de service", "Employé"},
        "periodes-paie": {"Administrateur", "Responsable RH"},
        "bulletins": {"Administrateur", "Responsable RH", "Employé"},
        "elements-paie": {"Administrateur", "Responsable RH"},
    }

    def has_permission(self, request, view):
        return getattr(request.user, "role", "") in self.ALLOWED.get(getattr(view, "resource", ""), set())
