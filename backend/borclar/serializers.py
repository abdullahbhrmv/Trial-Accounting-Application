from rest_framework import serializers
from .models import Debt, DebtPayment
from cari_hesaplar.models import CurrentAccount


class DebtPaymentSerializer(serializers.ModelSerializer):
    """Borç ödemesi serileştirici"""

    class Meta:
        model = DebtPayment
        fields = [
            'id',
            'debt',
            'amount',
            'payment_date',
            'payment_method',
            'description',
            'created_by',
            'created_at',
        ]
        read_only_fields = ['id', 'created_at', 'created_by']

    def create(self, validated_data):
        """Ödemeyi oluştur ve created_by alanını otomatik doldur"""
        validated_data['created_by'] = self.context['request'].user
        return super().create(validated_data)


class DebtSerializer(serializers.ModelSerializer):
    """Borç serileştirici"""

    current_account_name = serializers.CharField(
        source='current_account.name',
        read_only=True
    )
    payments = DebtPaymentSerializer(many=True, read_only=True)

    class Meta:
        model = Debt
        fields = [
            'id',
            'current_account',
            'current_account_name',
            'amount',
            'paid_amount',
            'remaining_amount',
            'description',
            'reference_number',
            'due_date',
            'status',
            'created_by',
            'created_at',
            'updated_at',
            'payments',
        ]
        read_only_fields = [
            'id',
            'paid_amount',
            'remaining_amount',
            'status',
            'created_at',
            'updated_at',
            'created_by',
        ]

    def create(self, validated_data):
        """Borcu oluştur ve created_by alanını otomatik doldur"""
        validated_data['created_by'] = self.context['request'].user
        return super().create(validated_data)


class DebtListSerializer(serializers.ModelSerializer):
    """Borç listesi için basit serileştirici (ödeme detayları olmadan)"""

    current_account_name = serializers.CharField(
        source='current_account.name',
        read_only=True
    )

    class Meta:
        model = Debt
        fields = [
            'id',
            'current_account',
            'current_account_name',
            'amount',
            'paid_amount',
            'remaining_amount',
            'description',
            'reference_number',
            'due_date',
            'status',
            'created_at',
            'updated_at',
        ]
        read_only_fields = [
            'id',
            'paid_amount',
            'remaining_amount',
            'status',
            'created_at',
            'updated_at',
        ]


class DebtSummarySerializer(serializers.Serializer):
    """Borç özet bilgileri için serileştirici"""

    total_debts = serializers.IntegerField()
    pending_count = serializers.IntegerField()
    partial_count = serializers.IntegerField()
    paid_count = serializers.IntegerField()
    cancelled_count = serializers.IntegerField()
    total_amount = serializers.DecimalField(max_digits=15, decimal_places=2)
    total_paid_amount = serializers.DecimalField(max_digits=15, decimal_places=2)
    total_remaining_amount = serializers.DecimalField(max_digits=15, decimal_places=2)
    overdue_count = serializers.IntegerField()
