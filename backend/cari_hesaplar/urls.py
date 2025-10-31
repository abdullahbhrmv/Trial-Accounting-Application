from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import CurrentAccountViewSet, CurrentAccountTransactionViewSet

router = DefaultRouter()
router.register(r'current-accounts', CurrentAccountViewSet)
router.register(r'transactions', CurrentAccountTransactionViewSet)

urlpatterns = [
    path('', include(router.urls)),
]
