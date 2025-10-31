from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import (
    CollectionMessageViewSet,
    CollectionCampaignViewSet,
    CollectionRecordViewSet,
    NameBasedCollectionViewSet,
    TahsilatViewSet,
)

router = DefaultRouter()
router.register(r'messages', CollectionMessageViewSet, basename='collection-messages')
router.register(r'campaigns', CollectionCampaignViewSet, basename='collection-campaigns')
router.register(r'records', CollectionRecordViewSet, basename='collection-records')
router.register(r'collections', NameBasedCollectionViewSet, basename='name-based-collections')
router.register(r'tahsilatlar', TahsilatViewSet, basename='tahsilatlar')

urlpatterns = [
    path('', include(router.urls)),
]
