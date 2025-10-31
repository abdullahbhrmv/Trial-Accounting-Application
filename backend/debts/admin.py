from django.contrib import admin
from .models import Debt, DebtPayment


@admin.register(Debt)
class DebtAdmin(admin.ModelAdmin):
    list_display = [
        'id',
        'current_account',
        'amount',
        'paid_amount',
        'remaining_amount',
        'status',
        'due_date',
        'created_at',
    ]
    list_filter = ['status', 'due_date', 'created_at']
    search_fields = [
        'current_account__name',
        'description',
        'reference_number',
    ]
    readonly_fields = ['paid_amount', 'remaining_amount', 'status', 'created_at', 'updated_at']
    date_hierarchy = 'created_at'
    ordering = ['-created_at']

    fieldsets = (
        ('Genel Bilgiler', {
            'fields': ('current_account', 'amount', 'description', 'reference_number')
        }),
        ('Durum', {
            'fields': ('status', 'paid_amount', 'remaining_amount')
        }),
        ('Tarihler', {
            'fields': ('due_date', 'created_at', 'updated_at')
        }),
        ('Sistem', {
            'fields': ('created_by',)
        }),
    )


@admin.register(DebtPayment)
class DebtPaymentAdmin(admin.ModelAdmin):
    list_display = [
        'id',
        'debt',
        'amount',
        'payment_date',
        'payment_method',
        'created_at',
    ]
    list_filter = ['payment_method', 'payment_date', 'created_at']
    search_fields = ['debt__current_account__name', 'description']
    readonly_fields = ['created_at']
    date_hierarchy = 'payment_date'
    ordering = ['-payment_date']

    fieldsets = (
        ('Ödeme Bilgileri', {
            'fields': ('debt', 'amount', 'payment_date', 'payment_method', 'description')
        }),
        ('Sistem', {
            'fields': ('created_by', 'created_at')
        }),
    )
