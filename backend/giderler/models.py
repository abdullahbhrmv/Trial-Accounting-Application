from django.db import models
from muhasebe_kullanicilar.models import User
from cari_hesaplar.models import CurrentAccount

class Expense(models.Model):
    EXPENSE_TYPES = [
        ('rent', 'Kira Gideri'),
        ('utility', 'Faturalar'),
        ('salary', 'Maaş Ödemeleri'),
        ('marketing', 'Pazarlama'),
        ('office', 'Ofis Giderleri'),
        ('transport', 'Ulaşım'),
        ('insurance', 'Sigorta'),
        ('maintenance', 'Bakım'),
        ('tax', 'Vergiler'),
        ('other', 'Diğer Gider'),
    ]
    
    PAYMENT_METHODS = [
        ('cash', 'Nakit'),
        ('bank_transfer', 'Banka Transferi'),
        ('credit_card', 'Kredi Kartı'),
        ('check', 'Çek'),
        ('other', 'Diğer'),
    ]
    
    current_account = models.ForeignKey(CurrentAccount, on_delete=models.CASCADE, related_name='expenses', 
                                        null=True, blank=True, verbose_name='Cari Hesap/Sağlayıcı')
    expense_type = models.CharField(max_length=20, choices=EXPENSE_TYPES, default='other', verbose_name='Gider Tipi')
    amount = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Gider Tutarı')
    
    description = models.TextField(verbose_name='Açıklama')
    reference_number = models.CharField(max_length=100, blank=True, null=True, verbose_name='Referans No/Fatura No')
    payment_method = models.CharField(max_length=20, choices=PAYMENT_METHODS, default='cash', verbose_name='Ödeme Yöntemi')
    
    expense_date = models.DateField(verbose_name='Gider Tarihi')
    
    # KDV bilgileri
    has_vat = models.BooleanField(default=True, verbose_name='KDV Dahil')
    vat_rate = models.DecimalField(max_digits=5, decimal_places=2, default=18, verbose_name='KDV Oranı (%)')
    vat_amount = models.DecimalField(max_digits=15, decimal_places=2, default=0, verbose_name='KDV Tutarı')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    updated_at = models.DateTimeField(auto_now=True, verbose_name='Güncellenme Tarihi')
    
    class Meta:
        verbose_name = 'Gider'
        verbose_name_plural = 'Giderler'
        ordering = ['-created_at']
    
    def __str__(self):
        account_name = self.current_account.name if self.current_account else 'Genel'
        return f"{account_name} - {self.get_expense_type_display()} - {self.amount} TL"
    
    def save(self, *args, **kwargs):
        # KDV tutarını hesapla
        if self.has_vat and self.vat_rate > 0:
            self.vat_amount = (self.amount * self.vat_rate) / 100
        else:
            self.vat_amount = 0
        
        super().save(*args, **kwargs)
        
        # Eğer cari hesap bağlı ise, cari hesap işlemi oluştur
        if self.current_account:
            from cari_hesaplar.models import CurrentAccountTransaction
            
            transaction = CurrentAccountTransaction.objects.create(
                current_account=self.current_account,
                transaction_type='expense',
                amount=self.amount,
                description=f"{self.get_expense_type_display()}: {self.description}",
                reference_number=self.reference_number or '',
                created_by=self.created_by
            )

class ExpenseCategory(models.Model):
    name = models.CharField(max_length=100, unique=True, verbose_name='Kategori Adı')
    description = models.TextField(blank=True, null=True, verbose_name='Açıklama')
    color = models.CharField(max_length=7, default='#dc3545', verbose_name='Renk Kodu')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    
    class Meta:
        verbose_name = 'Gider Kategorisi'
        verbose_name_plural = 'Gider Kategorileri'
        ordering = ['name']
    
    def __str__(self):
        return self.name

class ExpenseCategoryAssignment(models.Model):
    expense = models.ForeignKey(Expense, on_delete=models.CASCADE, related_name='category_assignments', verbose_name='Gider')
    category = models.ForeignKey(ExpenseCategory, on_delete=models.CASCADE, related_name='expense_assignments', verbose_name='Kategori')
    amount = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Kategori Tutarı')
    
    class Meta:
        verbose_name = 'Gider Kategori Ataması'
        verbose_name_plural = 'Gider Kategori Atamaları'
        unique_together = ['expense', 'category']
    
    def __str__(self):
        return f"{self.expense.description} - {self.category.name}"

class RecurringExpense(models.Model):
    FREQUENCY_CHOICES = [
        ('daily', 'Günlük'),
        ('weekly', 'Haftalık'),
        ('monthly', 'Aylık'),
        ('quarterly', '3 Aylık'),
        ('yearly', 'Yıllık'),
    ]
    
    current_account = models.ForeignKey(CurrentAccount, on_delete=models.CASCADE, related_name='recurring_expenses', 
                                        null=True, blank=True, verbose_name='Cari Hesap/Sağlayıcı')
    expense_type = models.CharField(max_length=20, choices=Expense.EXPENSE_TYPES, default='other', verbose_name='Gider Tipi')
    amount = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Gider Tutarı')
    
    description = models.TextField(verbose_name='Açıklama')
    frequency = models.CharField(max_length=20, choices=FREQUENCY_CHOICES, default='monthly', verbose_name='Tekrarlama Sıklığı')
    
    start_date = models.DateField(verbose_name='Başlangıç Tarihi')
    end_date = models.DateField(null=True, blank=True, verbose_name='Bitiş Tarihi')
    last_generated = models.DateField(null=True, blank=True, verbose_name='Son Oluşturulan Tarih')
    
    is_active = models.BooleanField(default=True, verbose_name='Aktif')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    
    class Meta:
        verbose_name = 'Tekrarlayan Gider'
        verbose_name_plural = 'Tekrarlayan Giderler'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.description} - {self.frequency} ({self.amount} TL)"
