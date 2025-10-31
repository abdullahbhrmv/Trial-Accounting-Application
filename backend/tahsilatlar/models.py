from django.db import models
from muhasebe_kullanicilar.models import User
from cari_hesaplar.models import CurrentAccount

class CollectionMessage(models.Model):
    MESSAGE_TYPES = [
        ('sms', 'SMS'),
        ('email', 'E-posta'),
        ('whatsapp', 'WhatsApp'),
        ('letter', 'Mektup'),
    ]
    
    name = models.CharField(max_length=200, verbose_name='Mesaj Adı')
    message_type = models.CharField(max_length=20, choices=MESSAGE_TYPES, default='sms', verbose_name='Mesaj Tipi')
    
    # Mesaj şablonu alanları
    title = models.CharField(max_length=200, blank=True, null=True, verbose_name='Başlık')
    content = models.TextField(verbose_name='Mesaj İçeriği')
    
    # Değişkenler: {musteri_adi}, {borc_tutari}, {vade_tarihi}, {firma_adi}
    
    is_active = models.BooleanField(default=True, verbose_name='Aktif')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    updated_at = models.DateTimeField(auto_now=True, verbose_name='Güncellenme Tarihi')
    
    class Meta:
        verbose_name = 'Tahsilat Mesajı'
        verbose_name_plural = 'Tahsilat Mesajları'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.name} ({self.get_message_type_display()})"

class CollectionCampaign(models.Model):
    STATUS_CHOICES = [
        ('draft', 'Taslak'),
        ('active', 'Aktif'),
        ('completed', 'Tamamlandı'),
        ('cancelled', 'İptal Edildi'),
    ]
    
    name = models.CharField(max_length=200, verbose_name='Kampanya Adı')
    description = models.TextField(blank=True, null=True, verbose_name='Açıklama')
    
    message_template = models.ForeignKey(CollectionMessage, on_delete=models.CASCADE, verbose_name='Mesaj Şablonu')
    
    # Filtreleme kriterleri
    min_debt_amount = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True, verbose_name='Min Borç Tutarı')
    max_debt_amount = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True, verbose_name='Max Borç Tutarı')
    overdue_days = models.IntegerField(null=True, blank=True, verbose_name='Gecikme Günü')
    
    start_date = models.DateTimeField(verbose_name='Başlangıç Tarihi')
    end_date = models.DateTimeField(null=True, blank=True, verbose_name='Bitiş Tarihi')
    
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='draft', verbose_name='Durum')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    
    class Meta:
        verbose_name = 'Tahsilat Kampanyası'
        verbose_name_plural = 'Tahsilat Kampanyaları'
        ordering = ['-created_at']
    
    def __str__(self):
        return self.name

class CollectionRecord(models.Model):
    STATUS_CHOICES = [
        ('pending', 'Beklemede'),
        ('sent', 'Gönderildi'),
        ('delivered', 'İletildi'),
        ('failed', 'Başarısız'),
        ('responded', 'Yanıtlandı'),
    ]
    
    campaign = models.ForeignKey(CollectionCampaign, on_delete=models.CASCADE, related_name='records', verbose_name='Kampanya')
    current_account = models.ForeignKey(CurrentAccount, on_delete=models.CASCADE, verbose_name='Cari Hesap')
    
    # Gönderilen mesaj bilgileri
    recipient = models.CharField(max_length=200, verbose_name='Alıcı')
    message_content = models.TextField(verbose_name='Mesaj İçeriği')
    
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='pending', verbose_name='Durum')
    sent_at = models.DateTimeField(null=True, blank=True, verbose_name='Gönderim Tarihi')
    delivered_at = models.DateTimeField(null=True, blank=True, verbose_name='İletim Tarihi')
    
    response = models.TextField(blank=True, null=True, verbose_name='Yanıt')
    responded_at = models.DateTimeField(null=True, blank=True, verbose_name='Yanıt Tarihi')
    
    error_message = models.TextField(blank=True, null=True, verbose_name='Hata Mesajı')
    
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    
    class Meta:
        verbose_name = 'Tahsilat Kaydı'
        verbose_name_plural = 'Tahsilat Kayıtları'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.current_account.name} - {self.get_status_display()}"

class NameBasedCollection(models.Model):
    """İsim ile tahsilat modülü - belirli kişi/group'lara göre tahsilat"""
    
    current_account = models.ForeignKey(CurrentAccount, on_delete=models.CASCADE, verbose_name='Cari Hesap')
    collected_by = models.ForeignKey(User, on_delete=models.CASCADE, related_name='collections_made', verbose_name='Tahsilatı Yapan')
    
    amount = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Tahsilat Tutarı')
    collection_date = models.DateField(verbose_name='Tahsilat Tarihi')
    
    description = models.TextField(verbose_name='Açıklama')
    payment_method = models.CharField(max_length=50, default='Nakit', verbose_name='Ödeme Yöntemi')
    
    # Referans bilgileri
    reference_debt = models.ForeignKey('borclar.Debt', on_delete=models.SET_NULL, null=True, blank=True, verbose_name='Referans Borç')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Kaydı Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    
    class Meta:
        verbose_name = 'İsim Bazlı Tahsilat'
        verbose_name_plural = 'İsim Bazlı Tahsilatlar'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.current_account.name} - {self.amount} TL ({self.collection_date})"
    
    def save(self, *args, **kwargs):
        super().save(*args, **kwargs)
        
        # Cari hesap işlemi oluştur
        from cari_hesaplar.models import CurrentAccountTransaction
        
        transaction = CurrentAccountTransaction.objects.create(
            current_account=self.current_account,
            transaction_type='payment',
            amount=self.amount,
            description=f"Tahsilat: {self.description}",
            reference_number=self.payment_method,
            created_by=self.created_by
        )
        
        # Eğer referans borç varsa, borç ödemesi olarak işaretle
        if self.reference_debt:
            from borclar.models import DebtPayment
            
            payment = DebtPayment.objects.create(
                debt=self.reference_debt,
                amount=self.amount,
                payment_date=self.collection_date,
                description=f"İsim bazlı tahsilat: {self.description}",
                payment_method=self.payment_method,
                created_by=self.created_by
            )


class Tahsilat(models.Model):
    """Basit tahsilat modeli - Flutter uygulaması için"""
    
    PAYMENT_METHODS = [
        ('nakit', 'Nakit'),
        ('banka_havale', 'Banka Havale'),
        ('kredi_karti', 'Kredi Kartı'),
        ('cek', 'Çek'),
        ('senet', 'Senet'),
        ('diger', 'Diğer'),
    ]
    
    current_account = models.ForeignKey(CurrentAccount, on_delete=models.CASCADE, verbose_name='Cari Hesap')
    amount = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Tahsilat Tutarı')
    collection_date = models.DateField(verbose_name='Tahsilat Tarihi')
    description = models.TextField(verbose_name='Açıklama')
    payment_method = models.CharField(max_length=20, choices=PAYMENT_METHODS, default='nakit', verbose_name='Ödeme Yöntemi')
    
    # Referans bilgileri
    reference_debt = models.ForeignKey('borclar.Debt', on_delete=models.SET_NULL, null=True, blank=True, verbose_name='Referans Borç')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Kaydı Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    
    class Meta:
        verbose_name = 'Tahsilat'
        verbose_name_plural = 'Tahsilatlar'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.current_account.name} - {self.amount} TL ({self.collection_date})"
    
    def save(self, *args, **kwargs):
        super().save(*args, **kwargs)
        
        # Cari hesap işlemi oluştur
        from cari_hesaplar.models import CurrentAccountTransaction
        
        transaction = CurrentAccountTransaction.objects.create(
            current_account=self.current_account,
            transaction_type='payment',
            amount=self.amount,
            description=f"Tahsilat: {self.description}",
            reference_number=self.payment_method,
            created_by=self.created_by
        )
        
        # Eğer referans borç varsa, borç ödemesi olarak işaretle
        if self.reference_debt:
            from borclar.models import DebtPayment
            
            payment = DebtPayment.objects.create(
                debt=self.reference_debt,
                amount=self.amount,
                payment_date=self.collection_date,
                description=f"Tahsilat: {self.description}",
                payment_method=self.payment_method,
                created_by=self.created_by
            )
