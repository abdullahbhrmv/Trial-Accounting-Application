from django.db import models
from muhasebe_kullanicilar.models import User
from cari_hesaplar.models import CurrentAccount

class Debt(models.Model):
    STATUS_CHOICES = [
        ('pending', 'Beklemede'),
        ('paid', 'Ödenmiş'),
    ]
    
    current_account = models.ForeignKey(CurrentAccount, on_delete=models.CASCADE, related_name='debts', verbose_name='Cari Hesap')
    amount = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Borç Tutarı')
    paid_amount = models.DecimalField(max_digits=15, decimal_places=2, default=0, verbose_name='Ödenen Tutar')
    remaining_amount = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Kalan Tutar')
    
    description = models.TextField(verbose_name='Açıklama')
    reference_number = models.CharField(max_length=100, blank=True, null=True, verbose_name='Referans No')
    due_date = models.DateField(verbose_name='Vade Tarihi')
    
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='pending', verbose_name='Durum')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    updated_at = models.DateTimeField(auto_now=True, verbose_name='Güncellenme Tarihi')
    
    class Meta:
        verbose_name = 'Borç'
        verbose_name_plural = 'Borçlar'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.current_account.name} - {self.amount} TL ({self.get_status_display()})"
    
    def save(self, *args, **kwargs):
        if not self.id:  # Yeni borç kaydı
            self.remaining_amount = self.amount
        else:  # Güncelleme
            self.remaining_amount = self.amount - self.paid_amount

            # Durumu güncelle - sadece 2 durum: pending veya paid
            if self.remaining_amount <= 0:
                self.status = 'paid'
            else:
                self.status = 'pending'

        super().save(*args, **kwargs)

class DebtPayment(models.Model):
    debt = models.ForeignKey(Debt, on_delete=models.CASCADE, related_name='payments', verbose_name='Borç')
    amount = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Ödeme Tutarı')
    payment_date = models.DateField(verbose_name='Ödeme Tarihi')
    description = models.TextField(blank=True, null=True, verbose_name='Açıklama')
    payment_method = models.CharField(max_length=50, default='Nakit', verbose_name='Ödeme Yöntemi')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    
    class Meta:
        verbose_name = 'Borç Ödemesi'
        verbose_name_plural = 'Borç Ödemeleri'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.debt.current_account.name} - {self.amount} TL Ödeme"
    
    def save(self, *args, **kwargs):
        super().save(*args, **kwargs)
        # Borcun ödenen tutarını güncelle
        debt = self.debt
        debt.paid_amount += self.amount
        debt.save()
        
        # Cari hesap işlemini kaydet
        from cari_hesaplar.models import CurrentAccountTransaction
        
        transaction = CurrentAccountTransaction.objects.create(
            current_account=self.debt.current_account,
            transaction_type='payment',
            amount=self.amount,
            description=f"Borç Ödemesi: {self.description or 'Ödeme'}",
            reference_number=self.payment_method,
            created_by=self.created_by
        )
