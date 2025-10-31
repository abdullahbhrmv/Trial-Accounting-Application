from django.contrib import admin
from .models import Expense, ExpenseCategory, ExpenseCategoryAssignment, RecurringExpense

@admin.register(ExpenseCategory)
class ExpenseCategoryAdmin(admin.ModelAdmin):
    list_display = ['name', 'color', 'created_by', 'created_at']
    search_fields = ['name', 'description']
    list_filter = ['created_at']

@admin.register(Expense)
class ExpenseAdmin(admin.ModelAdmin):
    list_display = ['current_account', 'expense_type', 'amount', 'payment_method', 'expense_date', 'created_at']
    list_filter = ['expense_type', 'payment_method', 'expense_date', 'created_at']
    search_fields = ['current_account__name', 'description', 'reference_number']
    readonly_fields = ['vat_amount', 'created_at', 'updated_at']
    
    fieldsets = (
        ('Gider Bilgileri', {
            'fields': ('current_account', 'expense_type', 'amount', 'expense_date')
        }),
        ('KDV Bilgileri', {
            'fields': ('has_vat', 'vat_rate', 'vat_amount'),
            'classes': ('collapse',)
        }),
        ('Detaylar', {
            'fields': ('description', 'reference_number', 'payment_method')
        }),
        ('Sistem Bilgileri', {
            'fields': ('created_by', 'created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )

@admin.register(ExpenseCategoryAssignment)
class ExpenseCategoryAssignmentAdmin(admin.ModelAdmin):
    list_display = ['expense', 'category', 'amount']
    search_fields = ['expense__description', 'category__name']
    list_filter = ['category']

@admin.register(RecurringExpense)
class RecurringExpenseAdmin(admin.ModelAdmin):
    list_display = ['current_account', 'expense_type', 'amount', 'frequency', 'start_date', 'is_active']
    list_filter = ['expense_type', 'frequency', 'is_active', 'start_date']
    search_fields = ['current_account__name', 'description']
    readonly_fields = ['created_at']
    
    fieldsets = (
        ('Tekrarlayan Gider Bilgileri', {
            'fields': ('current_account', 'expense_type', 'amount', 'frequency')
        }),
        ('Tarihler', {
            'fields': ('start_date', 'end_date', 'last_generated')
        }),
        ('Detaylar', {
            'fields': ('description', 'is_active')
        }),
        ('Sistem Bilgileri', {
            'fields': ('created_by', 'created_at'),
            'classes': ('collapse',)
        }),
    )
