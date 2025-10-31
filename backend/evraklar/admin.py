from django.contrib import admin
from .models import Document, DocumentItem, DocumentTemplate, DocumentAttachment, DocumentWorkflow

@admin.register(DocumentTemplate)
class DocumentTemplateAdmin(admin.ModelAdmin):
    list_display = ['name', 'document_type', 'is_default', 'is_active', 'created_at']
    list_filter = ['document_type', 'is_default', 'is_active', 'created_at']
    search_fields = ['name', 'description']
    readonly_fields = ['created_at', 'updated_at']
    
    fieldsets = (
        ('Şablon Bilgileri', {
            'fields': ('name', 'document_type', 'is_default', 'is_active')
        }),
        ('İçerik', {
            'fields': ('header_content', 'body_content', 'footer_content', 'css_styles')
        }),
        ('Değişkenler', {
            'fields': ('available_variables',)
        }),
        ('Sistem Bilgileri', {
            'fields': ('created_by', 'created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )

@admin.register(Document)
class DocumentAdmin(admin.ModelAdmin):
    list_display = ['document_number', 'document_type', 'current_account', 'amount', 'status', 'issue_date']
    list_filter = ['document_type', 'status', 'issue_date', 'created_at']
    search_fields = ['document_number', 'title', 'current_account__name', 'description']
    readonly_fields = ['vat_amount', 'total_amount', 'created_at', 'updated_at']
    
    fieldsets = (
        ('Temel Bilgiler', {
            'fields': ('document_number', 'document_type', 'title', 'current_account')
        }),
        ('Finansal Bilgiler', {
            'fields': ('amount', 'currency', 'vat_rate', 'vat_amount', 'total_amount')
        }),
        ('Tarihler', {
            'fields': ('issue_date', 'due_date')
        }),
        ('Durum ve Açıklama', {
            'fields': ('status', 'description', 'notes')
        }),
        ('Dosya', {
            'fields': ('file', 'file_size')
        }),
        ('İlişkili Kayıtlar', {
            'fields': ('related_income', 'related_expense'),
            'classes': ('collapse',)
        }),
        ('Sistem Bilgileri', {
            'fields': ('created_by', 'created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )

@admin.register(DocumentItem)
class DocumentItemAdmin(admin.ModelAdmin):
    list_display = ['document', 'product_name', 'quantity', 'unit_price', 'total']
    search_fields = ['document__document_number', 'product_name', 'product_code', 'description']
    readonly_fields = ['subtotal', 'vat_amount', 'total']
    
    fieldsets = (
        ('Ürün/Hizmet Bilgileri', {
            'fields': ('document', 'product_code', 'product_name', 'description')
        }),
        ('Miktar ve Fiyat', {
            'fields': ('quantity', 'unit', 'unit_price')
        }),
        ('İndirim ve KDV', {
            'fields': ('discount_rate', 'discount_amount', 'vat_rate')
        }),
        ('Toplamlar', {
            'fields': ('subtotal', 'vat_amount', 'total'),
            'classes': ('collapse',)
        }),
    )

@admin.register(DocumentAttachment)
class DocumentAttachmentAdmin(admin.ModelAdmin):
    list_display = ['document', 'file_name', 'file_size', 'file_type', 'uploaded_at']
    list_filter = ['file_type', 'uploaded_at']
    search_fields = ['document__document_number', 'file_name', 'description']
    readonly_fields = ['file_size', 'uploaded_at']
    
    fieldsets = (
        ('Dosya Bilgileri', {
            'fields': ('document', 'file', 'file_name', 'file_type')
        }),
        ('Açıklama', {
            'fields': ('description',)
        }),
        ('Sistem Bilgileri', {
            'fields': ('file_size', 'uploaded_by', 'uploaded_at'),
            'classes': ('collapse',)
        }),
    )

@admin.register(DocumentWorkflow)
class DocumentWorkflowAdmin(admin.ModelAdmin):
    list_display = ['document', 'title', 'workflow_type', 'status', 'start_date', 'created_at']
    list_filter = ['workflow_type', 'status', 'start_date', 'created_at']
    search_fields = ['document__document_number', 'title', 'description']
    readonly_fields = ['created_at']
    
    fieldsets = (
        ('Süreç Bilgileri', {
            'fields': ('document', 'workflow_type', 'title', 'description')
        }),
        ('Atama', {
            'fields': ('assigned_to',)
        }),
        ('Durum ve Tarihler', {
            'fields': ('status', 'start_date', 'end_date')
        }),
        ('Tamamlama', {
            'fields': ('completed_by', 'completion_notes'),
            'classes': ('collapse',)
        }),
        ('Sistem Bilgileri', {
            'fields': ('created_by', 'created_at'),
            'classes': ('collapse',)
        }),
    )
