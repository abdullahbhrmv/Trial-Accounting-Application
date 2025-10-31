from django.contrib import admin
from .models import Staff, StaffDocument, SalaryPayment, StaffLeave

@admin.register(Staff)
class StaffAdmin(admin.ModelAdmin):
    list_display = ['employee_id', 'first_name', 'last_name', 'department', 'position', 'status', 'hire_date']
    list_filter = ['status', 'department', 'gender', 'hire_date']
    search_fields = ['first_name', 'last_name', 'employee_id', 'email', 'phone']
    readonly_fields = ['created_at', 'updated_at']
    
    fieldsets = (
        ('Kişisel Bilgiler', {
            'fields': ('first_name', 'last_name', 'tc_kimlik', 'gender', 'birth_date', 'birth_place')
        }),
        ('İletişim Bilgileri', {
            'fields': ('phone', 'email', 'address')
        }),
        ('İş Bilgileri', {
            'fields': ('employee_id', 'department', 'position', 'hire_date', 'termination_date', 'status')
        }),
        ('Mali Bilgiler', {
            'fields': ('salary', 'bank_name', 'iban')
        }),
        ('Sistem İlişkileri', {
            'fields': ('user_account', 'created_by', 'created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )

@admin.register(StaffDocument)
class StaffDocumentAdmin(admin.ModelAdmin):
    list_display = ['staff', 'document_type', 'document_name', 'issue_date', 'expiry_date', 'created_at']
    list_filter = ['document_type', 'created_at', 'issue_date', 'expiry_date']
    search_fields = ['staff__first_name', 'staff__last_name', 'document_name']
    readonly_fields = ['file_size', 'created_at']
    
    fieldsets = (
        ('Belge Bilgileri', {
            'fields': ('staff', 'document_type', 'document_name', 'file', 'description')
        }),
        ('Tarih Bilgileri', {
            'fields': ('issue_date', 'expiry_date')
        }),
        ('Sistem Bilgileri', {
            'fields': ('file_size', 'created_by', 'created_at'),
            'classes': ('collapse',)
        }),
    )

@admin.register(SalaryPayment)
class SalaryPaymentAdmin(admin.ModelAdmin):
    list_display = ['staff', 'payment_type', 'gross_salary', 'net_salary', 'payment_date', 'created_at']
    list_filter = ['payment_type', 'payment_date', 'created_at']
    search_fields = ['staff__first_name', 'staff__last_name', 'description']
    readonly_fields = ['created_at']
    
    fieldsets = (
        ('Ödeme Bilgileri', {
            'fields': ('staff', 'payment_type', 'payment_date', 'period_start', 'period_end')
        }),
        ('Finansal Bilgiler', {
            'fields': ('gross_salary', 'tax_deduction', 'ssg_deduction', 'other_deductions', 'net_salary')
        }),
        ('Detaylar', {
            'fields': ('description', 'created_by', 'created_at'),
            'classes': ('collapse',)
        }),
    )

@admin.register(StaffLeave)
class StaffLeaveAdmin(admin.ModelAdmin):
    list_display = ['staff', 'leave_type', 'start_date', 'end_date', 'total_days', 'status', 'created_at']
    list_filter = ['leave_type', 'status', 'start_date', 'created_at']
    search_fields = ['staff__first_name', 'staff__last_name', 'reason']
    readonly_fields = ['created_at']
    
    fieldsets = (
        ('İzin Bilgileri', {
            'fields': ('staff', 'leave_type', 'start_date', 'end_date', 'return_date', 'total_days', 'used_annual_days')
        }),
        ('Durum ve Açıklama', {
            'fields': ('status', 'reason', 'notes')
        }),
        ('Onay Bilgileri', {
            'fields': ('approved_by', 'approved_at', 'created_by', 'created_at'),
            'classes': ('collapse',)
        }),
    )
