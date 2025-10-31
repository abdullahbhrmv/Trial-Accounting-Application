from rest_framework import serializers
from .models import CollectionMessage, CollectionCampaign, CollectionRecord, NameBasedCollection, Tahsilat
from muhasebe_kullanicilar.models import User
from cari_hesaplar.models import CurrentAccount


class CollectionMessageSerializer(serializers.ModelSerializer):
    created_by_name = serializers.CharField(source='created_by.username', read_only=True)
    
    class Meta:
        model = CollectionMessage
        fields = [
            'id', 'name', 'message_type', 'title', 'content', 'is_active', 
            'created_by', 'created_by_name', 'created_at', 'updated_at'
        ]
        read_only_fields = ['created_by', 'created_at', 'updated_at']


class CollectionCampaignSerializer(serializers.ModelSerializer):
    message_template_name = serializers.CharField(source='message_template.name', read_only=True)
    created_by_name = serializers.CharField(source='created_by.username', read_only=True)
    records_count = serializers.SerializerMethodField()
    
    class Meta:
        model = CollectionCampaign
        fields = [
            'id', 'name', 'description', 'message_template', 'message_template_name',
            'min_debt_amount', 'max_debt_amount', 'overdue_days',
            'start_date', 'end_date', 'status', 'created_by', 'created_by_name',
            'records_count', 'created_at'
        ]
        read_only_fields = ['created_by', 'created_at']
    
    def get_records_count(self, obj):
        return obj.records.count()


class CollectionRecordSerializer(serializers.ModelSerializer):
    current_account_name = serializers.CharField(source='current_account.name', read_only=True)
    campaign_name = serializers.CharField(source='campaign.name', read_only=True)
    
    class Meta:
        model = CollectionRecord
        fields = [
            'id', 'campaign', 'campaign_name', 'current_account', 'current_account_name',
            'recipient', 'message_content', 'status', 'sent_at', 'delivered_at',
            'response', 'responded_at', 'error_message', 'created_at'
        ]
        read_only_fields = ['created_at']


class NameBasedCollectionSerializer(serializers.ModelSerializer):
    current_account_name = serializers.CharField(source='current_account.name', read_only=True)
    collected_by_name = serializers.CharField(source='collected_by.username', read_only=True)
    reference_debt_info = serializers.SerializerMethodField()
    
    class Meta:
        model = NameBasedCollection
        fields = [
            'id', 'current_account', 'current_account_name', 'collected_by', 'collected_by_name',
            'amount', 'collection_date', 'description', 'payment_method',
            'reference_debt', 'reference_debt_info', 'created_by', 'created_at'
        ]
        read_only_fields = ['created_by', 'created_at']
    
    def get_reference_debt_info(self, obj):
        if obj.reference_debt:
            return {
                'id': obj.reference_debt.id,
                'description': obj.reference_debt.description,
                'amount': obj.reference_debt.amount,
                'remaining_amount': obj.reference_debt.remaining_amount
            }
        return None
    
    def create(self, validated_data):
        # Set created_by from request context
        request = self.context.get('request')
        if request and request.user:
            validated_data['created_by'] = request.user
        return super().create(validated_data)


class TahsilatSerializer(serializers.ModelSerializer):
    current_account_name = serializers.CharField(source='current_account.name', read_only=True)
    reference_debt_info = serializers.SerializerMethodField()
    payment_method_display = serializers.CharField(source='get_payment_method_display', read_only=True)
    
    class Meta:
        model = Tahsilat
        fields = [
            'id', 'current_account', 'current_account_name', 'amount', 'collection_date',
            'description', 'payment_method', 'payment_method_display', 'reference_debt',
            'reference_debt_info', 'created_by', 'created_at'
        ]
        read_only_fields = ['created_by', 'created_at']
    
    def get_reference_debt_info(self, obj):
        if obj.reference_debt:
            return {
                'id': obj.reference_debt.id,
                'description': obj.reference_debt.description,
                'amount': obj.reference_debt.amount,
                'remaining_amount': obj.reference_debt.remaining_amount
            }
        return None
    
    def create(self, validated_data):
        # Set created_by from request context
        request = self.context.get('request')
        if request and request.user:
            validated_data['created_by'] = request.user
        return super().create(validated_data)
