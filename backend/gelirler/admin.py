from django.contrib import admin
from .models import Income, IncomeCategory, IncomeCategoryAssignment

@admin.register(IncomeCategory)
class IncomeCategoryAdmin(admin.ModelAdmin):
    list_display = ['name', 'color', 'created_by', 'created_at']
    search_fields = ['name', 'description']
    list_filter = ['created_at']

@admin.register(Income)
class IncomeAdmin(admin.ModelAdmin):
    list_display = ['current_account', 'income_type', 'amount', 'payment_method', 'income_date', 'created_at']
    list_filter = ['income_type', 'payment_method', 'income_date', 'created_at']
    search_fields = ['current_account__name', 'description', 'reference_number']
    readonly_fields = ['created_at', 'updated_at']
    
    fieldsets = (
        ('Gelir Bilgileri', {
            'fields': ('current_account', 'income_type', 'amount', 'income_date')
        }),
        ('Detaylar', {
            'fields': ('description', 'reference_number', 'payment_method')
        }),
        ('Sistem Bilgileri', {
            'fields': ('created_by', 'created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )

@admin.register(IncomeCategoryAssignment)
class IncomeCategoryAssignmentAdmin(admin.ModelAdmin):
    list_display = ['income', 'category', 'amount']
    search_fields = ['income__description', 'category__name']
    list_filter = ['category']
