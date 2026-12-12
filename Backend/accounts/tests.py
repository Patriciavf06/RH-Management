from types import SimpleNamespace
from django.test import SimpleTestCase
from rest_framework.test import APIRequestFactory
from .permissions import RolePermission


class RolePermissionTests(SimpleTestCase):
    def setUp(self):
        self.permission = RolePermission()
        self.factory = APIRequestFactory()

    def allowed(self, method, role, resource, action='list'):
        request = getattr(self.factory, method.lower())('/api/')
        request.user = SimpleNamespace(is_authenticated=True, role=role)
        view = SimpleNamespace(resource=resource, action=action)
        return self.permission.has_permission(request, view)

    def test_candidate_can_read_published_offers_resource(self):
        self.assertTrue(self.allowed('GET', 'Candidat', 'offres'))

    def test_candidate_cannot_read_employee_records(self):
        self.assertFalse(self.allowed('GET', 'Candidat', 'employes'))

    def test_employee_cannot_read_payroll_periods(self):
        self.assertFalse(self.allowed('GET', 'Employé', 'periodes-paie'))

    def test_employee_can_submit_permission(self):
        self.assertTrue(self.allowed('POST', 'Employé', 'permissions', 'create'))

    def test_candidate_cannot_change_application_stage(self):
        self.assertFalse(self.allowed('POST', 'Candidat', 'candidatures', 'change_stage'))

    def test_anonymous_user_is_denied(self):
        request = self.factory.get('/api/offres/')
        request.user = SimpleNamespace(is_authenticated=False, role='')
        self.assertFalse(self.permission.has_permission(request, SimpleNamespace(resource='offres', action='list')))
