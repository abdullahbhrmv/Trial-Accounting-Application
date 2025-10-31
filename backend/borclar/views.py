from rest_framework import viewsets, status, filters
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from django_filters.rest_framework import DjangoFilterBackend
from django.db import models
from django.utils import timezone
from .models import Debt, DebtPayment
from .serializers import (
    DebtSerializer,
    DebtListSerializer,
    DebtPaymentSerializer,
    DebtSummarySerializer,
)


class DebtViewSet(viewsets.ModelViewSet):
    """Borç yönetimi için ViewSet"""

    queryset = Debt.objects.all()
    permission_classes = [IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ['status', 'current_account']
    search_fields = ['description', 'reference_number', 'current_account__name']
    ordering_fields = ['created_at', 'due_date', 'amount', 'remaining_amount']
    ordering = ['-created_at']

    def get_serializer_class(self):
        """Liste görünümünde basit serileştirici, detayda tam serileştirici kullan"""
        if self.action == 'list':
            return DebtListSerializer
        return DebtSerializer

    def get_queryset(self):
        """Sadece kullanıcının borçlarını getir"""
        queryset = super().get_queryset()

        # Sadece kullanıcının oluşturduğu borçları göster
        queryset = queryset.filter(created_by=self.request.user)

        # Vade durumuna göre filtreleme
        overdue = self.request.query_params.get('overdue', None)
        if overdue == 'true':
            queryset = queryset.filter(
                due_date__lt=timezone.now().date(),
                status__in=['pending', 'partial']
            )

        return queryset.select_related('current_account').prefetch_related('payments')

    @action(detail=True, methods=['get'])
    def payments(self, request, pk=None):
        """Borç ödemelerini getir"""
        debt = self.get_object()
        payments = debt.payments.all()
        serializer = DebtPaymentSerializer(payments, many=True)
        return Response(serializer.data)

    @action(detail=True, methods=['post'])
    def make_payment(self, request, pk=None):
        """Borç ödemesi yap"""
        debt = self.get_object()

        serializer = DebtPaymentSerializer(
            data=request.data,
            context={'request': request}
        )

        if serializer.is_valid():
            # Ödeme tutarı kontrolü
            payment_amount = serializer.validated_data['amount']
            if payment_amount > debt.remaining_amount:
                return Response(
                    {'error': 'Ödeme tutarı kalan tutardan fazla olamaz'},
                    status=status.HTTP_400_BAD_REQUEST
                )

            serializer.save(debt=debt)
            return Response(serializer.data, status=status.HTTP_201_CREATED)

        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    @action(detail=True, methods=['post'])
    def cancel(self, request, pk=None):
        """Borcu iptal et"""
        debt = self.get_object()

        if debt.status == 'paid':
            return Response(
                {'error': 'Ödenmiş borç iptal edilemez'},
                status=status.HTTP_400_BAD_REQUEST
            )

        debt.status = 'cancelled'
        debt.save()

        serializer = self.get_serializer(debt)
        return Response(serializer.data)

    @action(detail=False, methods=['get'])
    def summary(self, request):
        """Borç özet bilgilerini getir"""
        queryset = self.get_queryset()

        # Durum bazında sayılar
        pending_count = queryset.filter(status='pending').count()
        partial_count = queryset.filter(status='partial').count()
        paid_count = queryset.filter(status='paid').count()
        cancelled_count = queryset.filter(status='cancelled').count()

        # Toplam tutarlar
        totals = queryset.aggregate(
            total_amount=models.Sum('amount'),
            total_paid_amount=models.Sum('paid_amount'),
            total_remaining_amount=models.Sum('remaining_amount')
        )

        # Vadesi geçmiş borçlar
        overdue_count = queryset.filter(
            due_date__lt=timezone.now().date(),
            status__in=['pending', 'partial']
        ).count()

        summary_data = {
            'total_debts': queryset.count(),
            'pending_count': pending_count,
            'partial_count': partial_count,
            'paid_count': paid_count,
            'cancelled_count': cancelled_count,
            'total_amount': totals['total_amount'] or 0,
            'total_paid_amount': totals['total_paid_amount'] or 0,
            'total_remaining_amount': totals['total_remaining_amount'] or 0,
            'overdue_count': overdue_count,
        }

        serializer = DebtSummarySerializer(summary_data)
        return Response(serializer.data)


class DebtPaymentViewSet(viewsets.ModelViewSet):
    """Borç ödemesi yönetimi için ViewSet"""

    queryset = DebtPayment.objects.all()
    serializer_class = DebtPaymentSerializer
    permission_classes = [IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.OrderingFilter]
    filterset_fields = ['debt', 'payment_method']
    ordering_fields = ['payment_date', 'created_at', 'amount']
    ordering = ['-payment_date']

    def get_queryset(self):
        """Sadece kullanıcının ödeme kayıtlarını getir"""
        queryset = super().get_queryset()
        queryset = queryset.filter(created_by=self.request.user)

        # Tarih aralığı filtreleme
        start_date = self.request.query_params.get('start_date', None)
        end_date = self.request.query_params.get('end_date', None)

        if start_date:
            queryset = queryset.filter(payment_date__gte=start_date)
        if end_date:
            queryset = queryset.filter(payment_date__lte=end_date)

        return queryset.select_related('debt', 'debt__current_account')

    @action(detail=False, methods=['get'])
    def summary(self, request):
        """Ödeme özet bilgilerini getir"""
        queryset = self.get_queryset()

        # Ödeme yöntemine göre özet
        payment_summary = queryset.values('payment_method').annotate(
            total_amount=models.Sum('amount'),
            payment_count=models.Count('id')
        )

        # Toplam ödeme tutarı
        total_payments = queryset.aggregate(
            total_amount=models.Sum('amount')
        )

        return Response({
            'total_payment_count': queryset.count(),
            'total_payment_amount': total_payments['total_amount'] or 0,
            'payment_methods': payment_summary,
        })
