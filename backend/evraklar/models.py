from django.db import models
from muhasebe_kullanicilar.models import User
from cari_hesaplar.models import CurrentAccount

class Document(models.Model):
    DOCUMENT_TYPES = [
        ('invoice', 'Fatura'),
        ('proforma_invoice', 'Proforma Fatura'),
        ('receipt', 'Makbuz'),
        ('contract', 'Sözleşme'),
        ('purchase_order', 'Satın Alma Siparişi'),
        ('delivery_note', 'Teslimat Notu'),
        ('bank_statement', 'Banka Dekontosu'),
        ('tax_return', 'Vergi Beyannamesi'),
        ('insurance', 'Sigorta Poliçesi'),
        ('license', 'Lisans Belgesi'),
        ('other', 'Diğer'),
    ]
    
    STATUS_CHOICES = [
        ('draft', 'Taslak'),
        ('sent', 'Gönderildi'),
        ('approved', 'Onaylandı'),
        ('paid', 'Ödendi'),
        ('cancelled', 'İptal Edildi'),
        ('archived', 'Arşivlendi'),
    ]
    
    # Temel bilgiler
    document_number = models.CharField(max_length=100, unique=True, verbose_name='Evrak No')
    document_type = models.CharField(max_length=20, choices=DOCUMENT_TYPES, verbose_name='Evrak Tipi')
    title = models.CharField(max_length=200, verbose_name='Başlık')
    
    # Taraflar
    current_account = models.ForeignKey(CurrentAccount, on_delete=models.CASCADE, related_name='documents', 
                                      null=True, blank=True, verbose_name='Cari Hesap')
    
    # Finansal bilgiler
    amount = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True, verbose_name='Tutar')
    currency = models.CharField(max_length=10, default='TL', verbose_name='Para Birimi')
    vat_rate = models.DecimalField(max_digits=5, decimal_places=2, default=18, verbose_name='KDV Oranı (%)')
    vat_amount = models.DecimalField(max_digits=15, decimal_places=2, default=0, verbose_name='KDV Tutarı')
    total_amount = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True, verbose_name='Toplam Tutar')
    
    # Tarih bilgileri
    issue_date = models.DateField(verbose_name='Düzenleme Tarihi')
    due_date = models.DateField(null=True, blank=True, verbose_name='Vade Tarihi')
    
    # Durum
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='draft', verbose_name='Durum')
    
    # Açıklama
    description = models.TextField(blank=True, null=True, verbose_name='Açıklama')
    notes = models.TextField(blank=True, null=True, verbose_name='Notlar')
    
    # Dosya bilgileri
    file = models.FileField(upload_to='documents/', null=True, blank=True, verbose_name='Dosya')
    file_size = models.BigIntegerField(null=True, blank=True, verbose_name='Dosya Boyutu')
    
    # İlişkili kayıtlar
    related_income = models.ForeignKey('gelirler.Income', on_delete=models.SET_NULL, null=True, blank=True, 
                                      related_name='related_documents', verbose_name='İlgili Gelir')
    related_expense = models.ForeignKey('giderler.Expense', on_delete=models.SET_NULL, null=True, blank=True, 
                                       related_name='related_documents', verbose_name='İlgili Gider')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    updated_at = models.DateTimeField(auto_now=True, verbose_name='Güncellenme Tarihi')
    
    class Meta:
        verbose_name = 'Evrak'
        verbose_name_plural = 'Evraklar'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.get_document_type_display()} - {self.document_number}"
    
    def save(self, *args, **kwargs):
        # KDV tutarını hesapla
        if self.amount and self.vat_rate:
            self.vat_amount = (self.amount * self.vat_rate) / 100
            self.total_amount = self.amount + self.vat_amount
        super().save(*args, **kwargs)

class DocumentItem(models.Model):
    document = models.ForeignKey(Document, on_delete=models.CASCADE, related_name='items', verbose_name='Evrak')
    
    # Ürün/Hizmet bilgileri
    product_code = models.CharField(max_length=50, blank=True, null=True, verbose_name='Ürün Kodu')
    product_name = models.CharField(max_length=200, verbose_name='Ürün/Hizmet Adı')
    description = models.TextField(blank=True, null=True, verbose_name='Açıklama')
    
    # Miktar ve birim
    quantity = models.DecimalField(max_digits=10, decimal_places=2, verbose_name='Miktar')
    unit = models.CharField(max_length=20, default='Adet', verbose_name='Birim')
    
    # Fiyat bilgileri
    unit_price = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Birim Fiyat')
    discount_rate = models.DecimalField(max_digits=5, decimal_places=2, default=0, verbose_name='İndirim Oranı (%)')
    discount_amount = models.DecimalField(max_digits=15, decimal_places=2, default=0, verbose_name='İndirim Tutarı')
    vat_rate = models.DecimalField(max_digits=5, decimal_places=2, default=18, verbose_name='KDV Oranı (%)')
    
    # Toplamlar
    subtotal = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Ara Toplam')
    vat_amount = models.DecimalField(max_digits=15, decimal_places=2, default=0, verbose_name='KDV Tutarı')
    total = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Toplam')
    
    class Meta:
        verbose_name = 'Evrak Kalemi'
        verbose_name_plural = 'Evrak Kalemleri'
        ordering = ['id']
    
    def __str__(self):
        return f"{self.product_name} - {self.quantity} {self.unit}"
    
    def save(self, *args, **kwargs):
        # İndirim tutarını hesapla
        if self.discount_rate > 0:
            self.discount_amount = (self.quantity * self.unit_price * self.discount_rate) / 100
        
        # Ara toplamı hesapla
        self.subtotal = (self.quantity * self.unit_price) - self.discount_amount
        
        # KDV tutarını hesapla
        if self.vat_rate > 0:
            self.vat_amount = (self.subtotal * self.vat_rate) / 100
        
        # Toplamı hesapla
        self.total = self.subtotal + self.vat_amount
        
        super().save(*args, **kwargs)

class DocumentTemplate(models.Model):
    DOCUMENT_TYPES = [
        ('invoice', 'Fatura'),
        ('proforma_invoice', 'Proforma Fatura'),
        ('receipt', 'Makbuz'),
        ('contract', 'Sözleşme'),
        ('other', 'Diğer'),
    ]
    
    name = models.CharField(max_length=200, verbose_name='Şablon Adı')
    document_type = models.CharField(max_length=20, choices=DOCUMENT_TYPES, verbose_name='Evrak Tipi')
    
    # Şablon içeriği (HTML formatında)
    header_content = models.TextField(blank=True, null=True, verbose_name='Başlık İçeriği')
    body_content = models.TextField(verbose_name='Gövde İçeriği')
    footer_content = models.TextField(blank=True, null=True, verbose_name='Alt Bilgi İçeriği')
    
    # CSS stilleri
    css_styles = models.TextField(blank=True, null=True, verbose_name='CSS Stilleri')
    
    # Şablon değişkenleri
    available_variables = models.JSONField(default=dict, verbose_name='Mevcut Değişkenler')
    
    is_default = models.BooleanField(default=False, verbose_name='Varsayılan Şablon')
    is_active = models.BooleanField(default=True, verbose_name='Aktif')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    updated_at = models.DateTimeField(auto_now=True, verbose_name='Güncellenme Tarihi')
    
    class Meta:
        verbose_name = 'Evrak Şablonu'
        verbose_name_plural = 'Evrak Şablonları'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.name} ({self.get_document_type_display()})"

class DocumentAttachment(models.Model):
    document = models.ForeignKey(Document, on_delete=models.CASCADE, related_name='attachments', verbose_name='Evrak')
    
    file = models.FileField(upload_to='document_attachments/', verbose_name='Dosya')
    file_name = models.CharField(max_length=200, verbose_name='Dosya Adı')
    file_size = models.BigIntegerField(verbose_name='Dosya Boyutu')
    file_type = models.CharField(max_length=50, verbose_name='Dosya Tipi')
    
    description = models.TextField(blank=True, null=True, verbose_name='Açıklama')
    
    uploaded_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Yükleyen')
    uploaded_at = models.DateTimeField(auto_now_add=True, verbose_name='Yükleme Tarihi')
    
    class Meta:
        verbose_name = 'Evrak Eki'
        verbose_name_plural = 'Evrak Ekleri'
        ordering = ['-uploaded_at']
    
    def __str__(self):
        return f"{self.document.document_number} - {self.file_name}"

class DocumentWorkflow(models.Model):
    WORKFLOW_TYPES = [
        ('approval', 'Onay Süreci'),
        ('review', 'İnceleme Süreci'),
        ('signature', 'İmza Süreci'),
        ('payment', 'Ödeme Süreci'),
    ]
    
    STATUS_CHOICES = [
        ('pending', 'Beklemede'),
        ('in_progress', 'Devam Ediyor'),
        ('completed', 'Tamamlandı'),
        ('rejected', 'Reddedildi'),
        ('cancelled', 'İptal Edildi'),
    ]
    
    document = models.ForeignKey(Document, on_delete=models.CASCADE, related_name='workflows', verbose_name='Evrak')
    workflow_type = models.CharField(max_length=20, choices=WORKFLOW_TYPES, verbose_name='Süreç Tipi')
    
    # Süreç bilgileri
    title = models.CharField(max_length=200, verbose_name='Süreç Adı')
    description = models.TextField(blank=True, null=True, verbose_name='Açıklama')
    
    # Atanan kullanıcılar
    assigned_to = models.ManyToManyField(User, related_name='assigned_workflows', verbose_name='Atanan Kullanıcılar')
    
    # Durum ve tarihler
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='pending', verbose_name='Durum')
    start_date = models.DateTimeField(null=True, blank=True, verbose_name='Başlangıç Tarihi')
    end_date = models.DateTimeField(null=True, blank=True, verbose_name='Bitiş Tarihi')
    
    # Tamamlama bilgileri
    completed_by = models.ForeignKey(User, on_delete=models.SET_NULL, null=True, blank=True, 
                                   related_name='completed_workflows', verbose_name='Tamamlayan')
    completion_notes = models.TextField(blank=True, null=True, verbose_name='Tamamlama Notları')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    
    class Meta:
        verbose_name = 'Evrak Süreci'
        verbose_name_plural = 'Evrak Süreçleri'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.document.document_number} - {self.title}"
