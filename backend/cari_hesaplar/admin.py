from django.contrib import admin
from .models import CurrentAccount, CurrentAccountTransaction

@admin.register(CurrentAccount)
class CurrentAccountAdmin(admin.ModelAdmin):
    list_display = ['name', 'account_type', 'total_debt', 'total_paid', 'balance', 'is_active', 'created_at']
    list_filter = ['account_type', 'is_active', 'created_at']
    search_fields = ['name', 'tax_number', 'phone', 'email']
    readonly_fields = ['balance', 'created_at', 'updated_at']
    
    fieldsets = (
        ('Temel Bilgiler', {
            'fields': ('name', 'account_type', 'tax_number', 'tax_office')
        }),
        ('İletişim Bilgileri', {
            'fields': ('phone', 'email', 'address')
        }),
        ('Finansal Durum', {
            'fields': ('total_debt', 'total_paid', 'balance'),
            'classes': ('collapse',)
        }),
        ('Sistem Bilgileri', {
            'fields': ('is_active', 'created_by', 'created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )

@admin.register(CurrentAccountTransaction)
class CurrentAccountTransactionAdmin(admin.ModelAdmin):
    list_display = ['current_account', 'transaction_type', 'amount', 'description', 'created_at']
    list_filter = ['transaction_type', 'created_at']
    search_fields = ['current_account__name', 'description', 'reference_number']
    readonly_fields = ['created_at']
    
    fieldsets = (
        ('İşlem Bilgileri', {
            'fields': ('current_account', 'transaction_type', 'amount', 'description', 'reference_number')
        }),
        ('Sistem Bilgileri', {
            'fields': ('created_by', 'created_at'),
            'classes': ('collapse',)
        }),
    )
