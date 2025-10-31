from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import DebtViewSet, DebtPaymentViewSet

router = DefaultRouter()
router.register(r'debts', DebtViewSet, basename='debt')
router.register(r'debt-payments', DebtPaymentViewSet, basename='debt-payment')

urlpatterns = [
    path('', include(router.urls)),
]
