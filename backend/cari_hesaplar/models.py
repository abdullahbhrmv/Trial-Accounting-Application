from django.db import models
from muhasebe_kullanicilar.models import User

class CurrentAccount(models.Model):
    ACCOUNT_TYPES = [
        ('customer', 'Müşteri'),
        ('supplier', 'Tedarikçi'),
        ('other', 'Diğer'),
    ]
    
    name = models.CharField(max_length=200, verbose_name='Hesap Adı')
    account_type = models.CharField(max_length=20, choices=ACCOUNT_TYPES, default='customer', verbose_name='Hesap Tipi')
    tax_number = models.CharField(max_length=20, blank=True, null=True, verbose_name='Vergi No')
    tax_office = models.CharField(max_length=100, blank=True, null=True, verbose_name='Vergi Dairesi')
    phone = models.CharField(max_length=20, blank=True, null=True, verbose_name='Telefon')
    email = models.EmailField(blank=True, null=True, verbose_name='E-posta')
    address = models.TextField(blank=True, null=True, verbose_name='Adres')
    
    # Finansal durum
    total_debt = models.DecimalField(max_digits=15, decimal_places=2, default=0, verbose_name='Toplam Borç')
    total_paid = models.DecimalField(max_digits=15, decimal_places=2, default=0, verbose_name='Toplam Ödenen')
    balance = models.DecimalField(max_digits=15, decimal_places=2, default=0, verbose_name='Bakiye')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    updated_at = models.DateTimeField(auto_now=True, verbose_name='Güncellenme Tarihi')
    is_active = models.BooleanField(default=True, verbose_name='Aktif')
    
    class Meta:
        verbose_name = 'Cari Hesap'
        verbose_name_plural = 'Cari Hesaplar'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.name} ({self.get_account_type_display()})"
    
    def update_balance(self):
        """Bakiyeyi günceller"""
        self.balance = self.total_debt - self.total_paid
        self.save()

class CurrentAccountTransaction(models.Model):
    TRANSACTION_TYPES = [
        ('debt', 'Borç'),
        ('payment', 'Ödeme'),
        ('income', 'Gelir'),
        ('expense', 'Gider'),
    ]
    
    current_account = models.ForeignKey(CurrentAccount, on_delete=models.CASCADE, related_name='transactions', verbose_name='Cari Hesap')
    transaction_type = models.CharField(max_length=20, choices=TRANSACTION_TYPES, verbose_name='İşlem Tipi')
    amount = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Tutar')
    description = models.TextField(verbose_name='Açıklama')
    reference_number = models.CharField(max_length=100, blank=True, null=True, verbose_name='Referans No')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    
    class Meta:
        verbose_name = 'Cari Hesap İşlemi'
        verbose_name_plural = 'Cari Hesap İşlemleri'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.current_account.name} - {self.get_transaction_type_display()} - {self.amount} TL"
    
    def save(self, *args, **kwargs):
        super().save(*args, **kwargs)
        # Cari hesap bakiyesini güncelle
        if self.transaction_type in ['debt']:
            self.current_account.total_debt += self.amount
        elif self.transaction_type in ['payment']:
            self.current_account.total_paid += self.amount
        self.current_account.update_balance()
