from django.contrib.auth.hashers import check_password
from django.utils import timezone
from rest_framework import serializers
from rest_framework.exceptions import AuthenticationFailed
from rest_framework_simplejwt.tokens import RefreshToken
from rh.models import Comptes

class LoginSerializer(serializers.Serializer):
    email = serializers.EmailField()
    password = serializers.CharField(write_only=True, trim_whitespace=False)
    def validate(self, data):
        compte = Comptes.objects.select_related("id_role").filter(email__iexact=data["email"].strip(), actif=True).first()
        if not compte or not check_password(data["password"], compte.mot_de_passe_hash):
            raise AuthenticationFailed("Adresse e-mail ou mot de passe incorrect.")
        Comptes.objects.filter(pk=compte.pk).update(derniere_connexion=timezone.now())
        refresh = RefreshToken(); refresh["account_id"] = compte.id_compte
        refresh["email"] = compte.email; refresh["role"] = compte.id_role.nom
        return {"refresh": str(refresh), "access": str(refresh.access_token), "user": {"id": compte.id_compte, "email": compte.email, "role": compte.id_role.nom, "employe_id": compte.id_employe_id, "candidat_id": compte.id_candidat_id}}
