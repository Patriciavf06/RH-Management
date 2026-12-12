from django.test import SimpleTestCase
from django.urls import resolve
from .views import HealthView, DashboardView


class ApiRoutingTests(SimpleTestCase):
    def test_health_route_resolves(self):
        self.assertEqual(resolve('/api/health/').func.view_class, HealthView)

    def test_dashboard_route_resolves(self):
        self.assertEqual(resolve('/api/dashboard/').func.view_class, DashboardView)

    def test_recruitment_routes_are_registered(self):
        self.assertEqual(resolve('/api/offres/').url_name, 'offres-list')
        self.assertEqual(resolve('/api/candidatures/').url_name, 'candidatures-list')
        self.assertEqual(resolve('/api/entretiens/').url_name, 'entretiens-list')
