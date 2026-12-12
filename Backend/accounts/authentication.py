from rest_framework.authentication import BaseAuthentication, get_authorization_header
from rest_framework.exceptions import AuthenticationFailed
from rest_framework_simplejwt.tokens import AccessToken
from rest_framework_simplejwt.exceptions import TokenError
from rh.models import Comptes

class AccountUser:
    def __init__(self, compte):
        self.compte = compte
        self.id = compte.id_compte
        self.pk = compte.id_compte
        self.email = compte.email
        self.role = compte.id_role.nom
        self.employe_id = compte.id_employe_id
        self.candidat_id = compte.id_candidat_id
        self.is_authenticated = True
        self.is_anonymous = False

class AccountJWTAuthentication(BaseAuthentication):
    def authenticate(self, request):
        parts = get_authorization_header(request).split()
        if not parts: return None
        if len(parts) != 2 or parts[0].lower() != b"bearer":
            raise AuthenticationFailed("Format Authorization attendu : Bearer <token>.")
        try:
            token = AccessToken(parts[1].decode("utf-8"))
            compte = Comptes.objects.select_related("id_role").get(id_compte=token["account_id"], actif=True)
        except (TokenError, KeyError, ValueError, UnicodeDecodeError):
            raise AuthenticationFailed("Jeton invalide ou expiré.")
        except Comptes.DoesNotExist:
            raise AuthenticationFailed("Compte introuvable ou désactivé.")
        return AccountUser(compte), token
