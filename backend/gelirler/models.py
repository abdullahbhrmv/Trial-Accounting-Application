from django.db import models
from muhasebe_kullanicilar.models import User
from cari_hesaplar.models import CurrentAccount

class Income(models.Model):
    INCOME_TYPES = [
        ('sale', 'Satış Geliri'),
        ('service', 'Hizmet Geliri'),
        ('rent', 'Kira Geliri'),
        ('interest', 'Faiz Geliri'),
        ('other', 'Diğer Gelir'),
    ]
    
    PAYMENT_METHODS = [
        ('cash', 'Nakit'),
        ('bank_transfer', 'Banka Transferi'),
        ('credit_card', 'Kredi Kartı'),
        ('check', 'Çek'),
        ('other', 'Diğer'),
    ]
    
    current_account = models.ForeignKey(CurrentAccount, on_delete=models.CASCADE, related_name='incomes', 
                                        null=True, blank=True, verbose_name='Cari Hesap')
    income_type = models.CharField(max_length=20, choices=INCOME_TYPES, default='sale', verbose_name='Gelir Tipi')
    amount = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Gelir Tutarı')
    
    description = models.TextField(verbose_name='Açıklama')
    reference_number = models.CharField(max_length=100, blank=True, null=True, verbose_name='Referans No/Invoice No')
    payment_method = models.CharField(max_length=20, choices=PAYMENT_METHODS, default='cash', verbose_name='Ödeme Yöntemi')
    
    income_date = models.DateField(verbose_name='Gelir Tarihi')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    updated_at = models.DateTimeField(auto_now=True, verbose_name='Güncellenme Tarihi')
    
    class Meta:
        verbose_name = 'Gelir'
        verbose_name_plural = 'Gelirler'
        ordering = ['-created_at']
    
    def __str__(self):
        account_name = self.current_account.name if self.current_account else 'Genel'
        return f"{account_name} - {self.get_income_type_display()} - {self.amount} TL"
    
    def save(self, *args, **kwargs):
        super().save(*args, **kwargs)
        
        # Eğer cari hesap bağlı ise, cari hesap işlemi oluştur
        if self.current_account:
            from cari_hesaplar.models import CurrentAccountTransaction
            
            transaction = CurrentAccountTransaction.objects.create(
                current_account=self.current_account,
                transaction_type='income',
                amount=self.amount,
                description=f"{self.get_income_type_display()}: {self.description}",
                reference_number=self.reference_number or '',
                created_by=self.created_by
            )

class IncomeCategory(models.Model):
    name = models.CharField(max_length=100, unique=True, verbose_name='Kategori Adı')
    description = models.TextField(blank=True, null=True, verbose_name='Açıklama')
    color = models.CharField(max_length=7, default='#007bff', verbose_name='Renk Kodu')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    
    class Meta:
        verbose_name = 'Gelir Kategorisi'
        verbose_name_plural = 'Gelir Kategorileri'
        ordering = ['name']
    
    def __str__(self):
        return self.name

class IncomeCategoryAssignment(models.Model):
    income = models.ForeignKey(Income, on_delete=models.CASCADE, related_name='category_assignments', verbose_name='Gelir')
    category = models.ForeignKey(IncomeCategory, on_delete=models.CASCADE, related_name='income_assignments', verbose_name='Kategori')
    amount = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Kategori Tutarı')
    
    class Meta:
        verbose_name = 'Gelir Kategori Ataması'
        verbose_name_plural = 'Gelir Kategori Atamaları'
        unique_together = ['income', 'category']
    
    def __str__(self):
        return f"{self.income.description} - {self.category.name}"
