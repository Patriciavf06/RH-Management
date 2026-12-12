from rest_framework import serializers
from . import models

MODEL_FIELDS = {
"services": (models.Services, "id_service"), "employes": (models.Employes, "id_employe"),
"candidats": (models.Candidats, "id_candidat"), "offres": (models.OffresEmploi, "id_offre"),
"candidatures": (models.Candidatures, "id_candidature"), "entretiens": (models.Entretiens, "id_entretien"),
"besoins": (models.BesoinsPersonnel, "id_besoin"), "contrats": (models.Contrats, "id_contrat"),
"affectations": (models.Affectations, "id_affectation"), "permissions": (models.Permissions, "id_permission"),
"periodes-paie": (models.PeriodesPaie, "id_periode"), "heures-sup": (models.HeuresSup, "id_heure_sup"),
"bulletins": (models.BulletinsPaie, "id_bulletin"), "elements-paie": (models.ElementsPaie, "id_element"),
"roles": (models.Roles, "id_role"), "droits": (models.DroitsAcces, "id_droit"), "comptes": (models.Comptes, "id_compte"),
}
class SafeModelSerializer(serializers.ModelSerializer):
    class Meta: model = models.Services; fields = "__all__"

SERIALIZERS = {}
for resource, (model, pk) in MODEL_FIELDS.items():
    defaults = {"candidats": ("date_creation",), "offres": ("date_creation",), "candidatures": ("date_candidature",), "besoins": ("date_demande",), "bulletins": ("date_generation",)}
    meta = type("Meta", (), {"model": model, "fields": "__all__", "read_only_fields": defaults.get(resource, ())})
    serializer = type(model.__name__ + "Serializer", (serializers.ModelSerializer,), {"Meta": meta})
    SERIALIZERS[resource] = serializer

class CompteSerializer(serializers.ModelSerializer):
    role = serializers.CharField(source="id_role.nom", read_only=True)
    class Meta:
        model = models.Comptes
        exclude = ("mot_de_passe_hash",)
