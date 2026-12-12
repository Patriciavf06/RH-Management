from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import ResourceViewSet, DashboardView, HealthView
from .serializers import MODEL_FIELDS
router=DefaultRouter()
for resource in MODEL_FIELDS:
    view=type(resource.title().replace("-","")+"ViewSet",(ResourceViewSet,),{"resource":resource,"__module__":__name__})
    router.register(resource,view,basename=resource)
urlpatterns=[path("health/",HealthView.as_view()),path("dashboard/",DashboardView.as_view()),path("",include(router.urls))]
