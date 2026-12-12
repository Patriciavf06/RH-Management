from rest_framework.permissions import BasePermission


class RolePermission(BasePermission):
    """RBAC explicite : une interface masquée ne remplace jamais ce contrôle serveur."""
    READ_ROLES = {
        "offres": {"Administrateur", "Responsable RH", "Chef de service", "Candidat"},
        "candidatures": {"Administrateur", "Responsable RH", "Candidat"},
        "entretiens": {"Administrateur", "Responsable RH", "Candidat"},
        "employes": {"Administrateur", "Responsable RH", "Chef de service", "Employé"},
        "services": {"Administrateur", "Responsable RH", "Chef de service"},
        "candidats": {"Administrateur", "Responsable RH", "Candidat"},
        "comptes": {"Administrateur", "Responsable RH"},
        "roles": {"Administrateur", "Responsable RH"},
        "droits": {"Administrateur", "Responsable RH"},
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
        user = request.user
        if not getattr(user, "is_authenticated", False):
            return False
        role = getattr(user, "role", "")
        resource = getattr(view, "resource", "")
        action = getattr(view, "action", "")
        if request.method in ("GET", "HEAD", "OPTIONS"):
            return role in self.READ_ROLES.get(resource, set())
        if role in {"Administrateur", "Responsable RH"}:
            return resource not in {"roles", "droits"} or role == "Administrateur"
        if role == "Chef de service":
            return (resource == "besoins" and action in {"create", "update", "partial_update"}) or (resource in {"permissions", "heures-sup"} and action == "decide")
        if role == "Employé":
            return (resource == "permissions" and action == "create") or (resource == "heures-sup" and action == "create")
        if role == "Candidat":
            return resource == "candidatures" and action == "create"
        return False
