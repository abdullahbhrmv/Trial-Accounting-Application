from rest_framework import serializers
from .models import CurrentAccount, CurrentAccountTransaction

class CurrentAccountSerializer(serializers.ModelSerializer):
    class Meta:
        model = CurrentAccount
        fields = '__all__'
        read_only_fields = ['balance', 'created_at', 'updated_at', 'created_by']
    
    def create(self, validated_data):
        # created_by alanını request.user ile doldur
        request = self.context.get('request')
        if request and request.user:
            validated_data['created_by'] = request.user
        return super().create(validated_data)
    
    def validate(self, data):
        # Name alanı zorunlu
        if not data.get('name'):
            raise serializers.ValidationError({
                'name': 'Hesap adı zorunludur.'
            })
        
        # Account type zorunlu
        if not data.get('account_type'):
            raise serializers.ValidationError({
                'account_type': 'Hesap türü zorunludur.'
            })
        
        return data

class CurrentAccountTransactionSerializer(serializers.ModelSerializer):
    current_account_name = serializers.CharField(source='current_account.name', read_only=True)
    
    class Meta:
        model = CurrentAccountTransaction
        fields = '__all__'
        read_only_fields = ['created_at']
    
    def create(self, validated_data):
        # created_by alanını request.user ile doldur
        request = self.context.get('request')
        if request and request.user:
            validated_data['created_by'] = request.user
        return super().create(validated_data)
    
    def validate(self, data):
        # Current account zorunlu
        if not data.get('current_account'):
            raise serializers.ValidationError({
                'current_account': 'Cari hesap zorunludur.'
            })
        
        # Transaction type zorunlu
        if not data.get('transaction_type'):
            raise serializers.ValidationError({
                'transaction_type': 'İşlem türü zorunludur.'
            })
        
        # Amount zorunlu ve pozitif olmalı
        amount = data.get('amount')
        if not amount or amount <= 0:
            raise serializers.ValidationError({
                'amount': 'Tutar pozitif bir sayı olmalıdır.'
            })
        
        # Description zorunlu
        if not data.get('description'):
            raise serializers.ValidationError({
                'description': 'Açıklama zorunludur.'
            })
        
        return data

class CurrentAccountDetailSerializer(CurrentAccountSerializer):
    transactions = CurrentAccountTransactionSerializer(many=True, read_only=True)
    total_debt_count = serializers.SerializerMethodField()
    total_paid_count = serializers.SerializerMethodField()
    
    class Meta(CurrentAccountSerializer.Meta):
        fields = '__all__'
    
    def get_total_debt_count(self, obj):
        return obj.transactions.filter(transaction_type='debt').count()
    
    def get_total_paid_count(self, obj):
        return obj.transactions.filter(transaction_type='payment').count()
