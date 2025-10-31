from rest_framework import viewsets, status, filters
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from django_filters.rest_framework import DjangoFilterBackend
from django.db import models
from django.utils import timezone
from .models import CollectionMessage, CollectionCampaign, CollectionRecord, NameBasedCollection, Tahsilat
from .serializers import (
    CollectionMessageSerializer,
    CollectionCampaignSerializer,
    CollectionRecordSerializer,
    NameBasedCollectionSerializer,
    TahsilatSerializer,
)


class CollectionMessageViewSet(viewsets.ModelViewSet):
    """Tahsilat mesajları yönetimi için ViewSet"""
    
    queryset = CollectionMessage.objects.all()
    permission_classes = [IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ['message_type', 'is_active']
    search_fields = ['name', 'title', 'content']
    ordering_fields = ['created_at', 'name']
    ordering = ['-created_at']

    def get_queryset(self):
        """Sadece kullanıcının oluşturduğu mesajları getir"""
        queryset = super().get_queryset()
        return queryset.filter(created_by=self.request.user)

    def get_serializer_class(self):
        return CollectionMessageSerializer

    def perform_create(self, serializer):
        serializer.save(created_by=self.request.user)


class CollectionCampaignViewSet(viewsets.ModelViewSet):
    """Tahsilat kampanyaları yönetimi için ViewSet"""
    
    queryset = CollectionCampaign.objects.all()
    permission_classes = [IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ['status', 'message_template']
    search_fields = ['name', 'description']
    ordering_fields = ['created_at', 'start_date', 'name']
    ordering = ['-created_at']

    def get_queryset(self):
        """Sadece kullanıcının oluşturduğu kampanyaları getir"""
        queryset = super().get_queryset()
        return queryset.filter(created_by=self.request.user).prefetch_related('records')

    def get_serializer_class(self):
        return CollectionCampaignSerializer

    def perform_create(self, serializer):
        serializer.save(created_by=self.request.user)

    @action(detail=True, methods=['post'])
    def activate(self, request, pk=None):
        """Kampanyayı aktif et"""
        campaign = self.get_object()
        campaign.status = 'active'
        campaign.save()
        
        # Kampanya başlatma mantığı buraya eklenebilir
        serializer = self.get_serializer(campaign)
        return Response(serializer.data)

    @action(detail=True, methods=['post'])
    def complete(self, request, pk=None):
        """Kampanyayı tamamla"""
        campaign = self.get_object()
        campaign.status = 'completed'
        campaign.save()
        
        serializer = self.get_serializer(campaign)
        return Response(serializer.data)

    @action(detail=True, methods=['post'])
    def cancel(self, request, pk=None):
        """Kampanyayı iptal et"""
        campaign = self.get_object()
        campaign.status = 'cancelled'
        campaign.save()
        
        serializer = self.get_serializer(campaign)
        return Response(serializer.data)


class CollectionRecordViewSet(viewsets.ModelViewSet):
    """Tahsilat kayıtları yönetimi için ViewSet"""
    
    queryset = CollectionRecord.objects.all()
    permission_classes = [IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ['campaign', 'current_account', 'status']
    search_fields = ['recipient', 'message_content']
    ordering_fields = ['created_at', 'sent_at', 'delivered_at']
    ordering = ['-created_at']

    def get_queryset(self):
        """Sadece kullanıcının kampanyalarına ait kayıtları getir"""
        queryset = super().get_queryset()
        return queryset.filter(campaign__created_by=self.request.user).select_related('campaign', 'current_account')

    def get_serializer_class(self):
        return CollectionRecordSerializer

    @action(detail=True, methods=['post'])
    def mark_delivered(self, request, pk=None):
        """Kaydı iletilmiş olarak işaretle"""
        record = self.get_object()
        record.status = 'delivered'
        record.delivered_at = timezone.now()
        record.save()
        
        serializer = self.get_serializer(record)
        return Response(serializer.data)

    @action(detail=True, methods=['post'])
    def add_response(self, request, pk=None):
        """Kayda yanıt ekle"""
        record = self.get_object()
        response = request.data.get('response', '')
        
        record.response = response
        record.status = 'responded'
        record.responded_at = timezone.now()
        record.save()
        
        serializer = self.get_serializer(record)
        return Response(serializer.data)


class NameBasedCollectionViewSet(viewsets.ModelViewSet):
    """İsim bazlı tahsilatlar yönetimi için ViewSet"""
    
    queryset = NameBasedCollection.objects.all()
    permission_classes = [IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ['current_account', 'payment_method', 'reference_debt']
    search_fields = ['description', 'current_account__name', 'payment_method']
    ordering_fields = ['created_at', 'collection_date', 'amount']
    ordering = ['-created_at']

    def get_queryset(self):
        """Sadece kullanıcının oluşturduğu tahsilatları getir"""
        queryset = super().get_queryset()
        return queryset.filter(created_by=self.request.user).select_related(
            'current_account', 'collected_by', 'reference_debt', 'created_by'
        )

    def get_serializer_class(self):
        return NameBasedCollectionSerializer

    @action(detail=False, methods=['get'])
    def summary(self, request):
        """Tahsilat özet bilgilerini getir"""
        queryset = self.get_queryset()

        # Ödeme yöntemine göre özet
        payment_summary = queryset.values('payment_method').annotate(
            total_amount=models.Sum('amount'),
            collection_count=models.Count('id')
        )

        # Tarih aralığına göre özet
        start_date = request.query_params.get('start_date')
        end_date = request.query_params.get('end_date')
        
        if start_date:
            queryset = queryset.filter(collection_date__gte=start_date)
        if end_date:
            queryset = queryset.filter(collection_date__lte=end_date)

        # Toplam özet
        totals = queryset.aggregate(
            total_amount=models.Sum('amount'),
            total_collections=models.Count('id'),
            avg_amount=models.Avg('amount')
        )

        # Günlük tahsilatlar (son 30 gün)
        from datetime import timedelta
        thirty_days_ago = timezone.now().date() - timedelta(days=30)
        daily_collections = queryset.filter(
            collection_date__gte=thirty_days_ago
        ).values('collection_date').annotate(
            daily_amount=models.Sum('amount'),
            daily_count=models.Count('id')
        ).order_by('collection_date')

        return Response({
            'total_collections': totals['total_collections'] or 0,
            'total_amount': totals['total_amount'] or 0,
            'average_amount': totals['avg_amount'] or 0,
            'payment_methods': list(payment_summary),
            'daily_collections': list(daily_collections),
        })

    @action(detail=False, methods=['get'])
    def outstanding_debts(self, request):
        """Tahsilatı bekleyen borçları listele"""
        from borclar.models import Debt
        
        account_id = request.query_params.get('account_id')
        debts = Debt.objects.filter(status='pending').select_related('current_account')
        
        if account_id:
            debts = debts.filter(current_account_id=account_id)

        debt_data = []
        for debt in debts:
            debt_data.append({
                'id': debt.id,
                'current_account': {
                    'id': debt.current_account.id,
                    'name': debt.current_account.name
                },
                'description': debt.description,
                'amount': debt.amount,
                'remaining_amount': debt.remaining_amount,
                'due_date': debt.due_date,
                'days_overdue': (timezone.now().date() - debt.due_date).days if debt.due_date < timezone.now().date() else 0
            })

        return Response(debt_data)


class TahsilatViewSet(viewsets.ModelViewSet):
    """Basit tahsilatlar yönetimi için ViewSet - Flutter uygulaması için"""
    
    queryset = Tahsilat.objects.all()
    permission_classes = [IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ['current_account', 'payment_method', 'reference_debt']
    search_fields = ['description', 'current_account__name', 'payment_method']
    ordering_fields = ['created_at', 'collection_date', 'amount']
    ordering = ['-created_at']

    def get_queryset(self):
        """Sadece kullanıcının oluşturduğu tahsilatları getir"""
        queryset = super().get_queryset()
        return queryset.filter(created_by=self.request.user).select_related(
            'current_account', 'reference_debt', 'created_by'
        )

    def get_serializer_class(self):
        return TahsilatSerializer

    def perform_create(self, serializer):
        serializer.save(created_by=self.request.user)

    @action(detail=False, methods=['get'])
    def summary(self, request):
        """Tahsilat özet bilgilerini getir"""
        queryset = self.get_queryset()

        # Ödeme yöntemine göre özet
        payment_summary = queryset.values('payment_method').annotate(
            total_amount=models.Sum('amount'),
            collection_count=models.Count('id')
        )

        # Tarih aralığına göre özet
        start_date = request.query_params.get('start_date')
        end_date = request.query_params.get('end_date')
        
        if start_date:
            queryset = queryset.filter(collection_date__gte=start_date)
        if end_date:
            queryset = queryset.filter(collection_date__lte=end_date)

        # Toplam özet
        totals = queryset.aggregate(
            total_amount=models.Sum('amount'),
            total_collections=models.Count('id'),
            avg_amount=models.Avg('amount')
        )

        # Günlük tahsilatlar (son 30 gün)
        from datetime import timedelta
        thirty_days_ago = timezone.now().date() - timedelta(days=30)
        daily_collections = queryset.filter(
            collection_date__gte=thirty_days_ago
        ).values('collection_date').annotate(
            daily_amount=models.Sum('amount'),
            daily_count=models.Count('id')
        ).order_by('collection_date')

        return Response({
            'total_collections': totals['total_collections'] or 0,
            'total_amount': totals['total_amount'] or 0,
            'average_amount': totals['avg_amount'] or 0,
            'payment_methods': list(payment_summary),
            'daily_collections': list(daily_collections),
        })

    @action(detail=False, methods=['get'])
    def outstanding_debts(self, request):
        """Tahsilatı bekleyen borçları listele"""
        from borclar.models import Debt
        
        account_id = request.query_params.get('account_id')
        debts = Debt.objects.filter(status='pending').select_related('current_account')
        
        if account_id:
            debts = debts.filter(current_account_id=account_id)

        debt_data = []
        for debt in debts:
            debt_data.append({
                'id': debt.id,
                'current_account': {
                    'id': debt.current_account.id,
                    'name': debt.current_account.name
                },
                'description': debt.description,
                'amount': debt.amount,
                'remaining_amount': debt.remaining_amount,
                'due_date': debt.due_date,
                'days_overdue': (timezone.now().date() - debt.due_date).days if debt.due_date < timezone.now().date() else 0
            })

        return Response(debt_data)
