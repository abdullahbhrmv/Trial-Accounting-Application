from rest_framework import viewsets, status, filters
from rest_framework.decorators import action
from rest_framework.response import Response
from django_filters.rest_framework import DjangoFilterBackend
from django.db import models
from .models import CurrentAccount, CurrentAccountTransaction
from .serializers import (
    CurrentAccountSerializer, 
    CurrentAccountDetailSerializer,
    CurrentAccountTransactionSerializer
)

class CurrentAccountViewSet(viewsets.ModelViewSet):
    queryset = CurrentAccount.objects.all()
    serializer_class = CurrentAccountSerializer
    filter_backends = [DjangoFilterBackend]
    filterset_fields = ['account_type', 'is_active']
    search_fields = ['name', 'tax_number', 'phone', 'email']
    ordering_fields = ['created_at', 'name']
    ordering = ['-created_at']
    
    @action(detail=True, methods=['get'])
    def transactions(self, request, pk=None):
        """Cari hesap işlemlerini getir"""
        current_account = self.get_object()
        transactions = current_account.transactions.all()
        
        # Filtreleme
        transaction_type = request.query_params.get('transaction_type', None)
        if transaction_type:
            transactions = transactions.filter(transaction_type=transaction_type)
        
        # Tarih aralığı
        start_date = request.query_params.get('start_date', None)
        end_date = request.query_params.get('end_date', None)
        if start_date:
            transactions = transactions.filter(created_at__date__gte=start_date)
        if end_date:
            transactions = transactions.filter(created_at__date__lte=end_date)
        
        serializer = CurrentAccountTransactionSerializer(transactions, many=True)
        return Response(serializer.data)
    
    @action(detail=True, methods=['get'])
    def balance(self, request, pk=None):
        """Cari hesap bakiyesini getir"""
        current_account = self.get_object()
        return Response({
            'total_debt': current_account.total_debt,
            'total_paid': current_account.total_paid,
            'balance': current_account.balance
        })
    
    @action(detail=False, methods=['get'])
    def summary(self, request):
        """Cari hesap özetini getir"""
        queryset = self.get_queryset()
        
        # Hesap tipine göre özet
        customer_count = queryset.filter(account_type='customer').count()
        supplier_count = queryset.filter(account_type='supplier').count()
        other_count = queryset.filter(account_type='other').count()
        
        # Toplam bakiye
        total_balance = queryset.aggregate(
            total_debt=models.Sum('total_debt'),
            total_paid=models.Sum('total_paid')
        )
        
        total_debt = total_balance['total_debt'] or 0
        total_paid = total_balance['total_paid'] or 0
        
        return Response({
            'total_accounts': queryset.count(),
            'customer_count': customer_count,
            'supplier_count': supplier_count,
            'other_count': other_count,
            'total_debt': total_debt,
            'total_paid': total_paid,
            'total_balance': total_debt - total_paid
        })
    
    def retrieve(self, request, *args, **kwargs):
        """Detay görünüm için özel serializer kullan"""
        instance = self.get_object()
        serializer = CurrentAccountDetailSerializer(instance)
        return Response(serializer.data)

class CurrentAccountTransactionViewSet(viewsets.ModelViewSet):
    queryset = CurrentAccountTransaction.objects.all()
    serializer_class = CurrentAccountTransactionSerializer
    filter_backends = [DjangoFilterBackend]
    filterset_fields = ['current_account', 'transaction_type']
    search_fields = ['description', 'reference_number']
    ordering_fields = ['created_at', 'amount']
    ordering = ['-created_at']
    
    @action(detail=False, methods=['get'])
    def summary(self, request):
        """İşlem özeti"""
        queryset = self.get_queryset()
        
        # İşlem tipine göre özet
        debt_total = queryset.filter(transaction_type='debt').aggregate(
            total=models.Sum('amount')
        )['total'] or 0
        
        payment_total = queryset.filter(transaction_type='payment').aggregate(
            total=models.Sum('amount')
        )['total'] or 0
        
        income_total = queryset.filter(transaction_type='income').aggregate(
            total=models.Sum('amount')
        )['total'] or 0
        
        expense_total = queryset.filter(transaction_type='expense').aggregate(
            total=models.Sum('amount')
        )['total'] or 0
        
        return Response({
            'total_transactions': queryset.count(),
            'debt_total': debt_total,
            'payment_total': payment_total,
            'income_total': income_total,
            'expense_total': expense_total,
            'net_flow': (income_total + payment_total) - (debt_total + expense_total)
        })
