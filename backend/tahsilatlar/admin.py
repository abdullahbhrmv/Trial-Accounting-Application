from django.contrib import admin
from .models import CollectionMessage, CollectionCampaign, CollectionRecord, NameBasedCollection

@admin.register(CollectionMessage)
class CollectionMessageAdmin(admin.ModelAdmin):
    list_display = ['name', 'message_type', 'is_active', 'created_at']
    list_filter = ['message_type', 'is_active', 'created_at']
    search_fields = ['name', 'content']
    readonly_fields = ['created_at', 'updated_at']
    
    fieldsets = (
        ('Mesaj Bilgileri', {
            'fields': ('name', 'message_type', 'title', 'content', 'is_active')
        }),
        ('Sistem Bilgileri', {
            'fields': ('created_by', 'created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )

@admin.register(CollectionCampaign)
class CollectionCampaignAdmin(admin.ModelAdmin):
    list_display = ['name', 'message_template', 'status', 'start_date', 'created_at']
    list_filter = ['status', 'message_template__message_type', 'start_date']
    search_fields = ['name', 'description']
    readonly_fields = ['created_at']
    
    fieldsets = (
        ('Kampanya Bilgileri', {
            'fields': ('name', 'description', 'message_template', 'status')
        }),
        ('Filtreleme Kriterleri', {
            'fields': ('min_debt_amount', 'max_debt_amount', 'overdue_days')
        }),
        ('Tarihler', {
            'fields': ('start_date', 'end_date')
        }),
        ('Sistem Bilgileri', {
            'fields': ('created_by', 'created_at'),
            'classes': ('collapse',)
        }),
    )

@admin.register(CollectionRecord)
class CollectionRecordAdmin(admin.ModelAdmin):
    list_display = ['campaign', 'current_account', 'status', 'sent_at', 'created_at']
    list_filter = ['status', 'sent_at', 'created_at']
    search_fields = ['campaign__name', 'current_account__name', 'recipient']
    readonly_fields = ['created_at']
    
    fieldsets = (
        ('Kayıt Bilgileri', {
            'fields': ('campaign', 'current_account', 'recipient', 'message_content', 'status')
        }),
        ('Tarihler', {
            'fields': ('sent_at', 'delivered_at', 'responded_at')
        }),
        ('Yanıt', {
            'fields': ('response', 'error_message'),
            'classes': ('collapse',)
        }),
        ('Sistem Bilgileri', {
            'fields': ('created_at',),
            'classes': ('collapse',)
        }),
    )

@admin.register(NameBasedCollection)
class NameBasedCollectionAdmin(admin.ModelAdmin):
    list_display = ['current_account', 'amount', 'collection_date', 'collected_by', 'created_at']
    list_filter = ['collection_date', 'created_at', 'payment_method']
    search_fields = ['current_account__name', 'description']
    readonly_fields = ['created_at']
    
    fieldsets = (
        ('Tahsilat Bilgileri', {
            'fields': ('current_account', 'amount', 'collection_date', 'payment_method', 'description')
        }),
        ('Referans', {
            'fields': ('reference_debt', 'collected_by')
        }),
        ('Sistem Bilgileri', {
            'fields': ('created_by', 'created_at'),
            'classes': ('collapse',)
        }),
    )
