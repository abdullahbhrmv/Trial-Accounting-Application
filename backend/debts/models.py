from django.db import models
from muhasebe_kullanicilar.models import User
from cari_hesaplar.models import CurrentAccount


class Debt(models.Model):
    STATUS_CHOICES = [
        ('pending', 'Beklemede'),
        ('partial', 'Kısmi Ödenmiş'),
        ('paid', 'Ödenmiş'),
        ('cancelled', 'İptal Edilmiş'),
    ]

    current_account = models.ForeignKey(
        CurrentAccount,
        on_delete=models.CASCADE,
        related_name='debts',
        verbose_name='Cari Hesap'
    )
    amount = models.DecimalField(
        max_digits=15,
        decimal_places=2,
        verbose_name='Borç Tutarı'
    )
    paid_amount = models.DecimalField(
        max_digits=15,
        decimal_places=2,
        default=0,
        verbose_name='Ödenen Tutar'
    )
    remaining_amount = models.DecimalField(
        max_digits=15,
        decimal_places=2,
        verbose_name='Kalan Tutar'
    )
    description = models.TextField(verbose_name='Açıklama')
    reference_number = models.CharField(
        max_length=100,
        blank=True,
        null=True,
        verbose_name='Referans No'
    )
    due_date = models.DateField(verbose_name='Vade Tarihi')
    status = models.CharField(
        max_length=20,
        choices=STATUS_CHOICES,
        default='pending',
        verbose_name='Durum'
    )

    created_by = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        verbose_name='Oluşturan'
    )
    created_at = models.DateTimeField(
        auto_now_add=True,
        verbose_name='Oluşturulma Tarihi'
    )
    updated_at = models.DateTimeField(
        auto_now=True,
        verbose_name='Güncellenme Tarihi'
    )

    class Meta:
        verbose_name = 'Borç'
        verbose_name_plural = 'Borçlar'
        ordering = ['-created_at']

    def __str__(self):
        return f"{self.current_account.name} - {self.amount} TL"

    def save(self, *args, **kwargs):
        """Kalan tutarı otomatik hesapla"""
        self.remaining_amount = self.amount - self.paid_amount

        # Durumu otomatik güncelle
        if self.paid_amount >= self.amount:
            self.status = 'paid'
        elif self.paid_amount > 0:
            self.status = 'partial'

        super().save(*args, **kwargs)


class DebtPayment(models.Model):
    PAYMENT_METHODS = [
        ('Nakit', 'Nakit'),
        ('Banka Havale', 'Banka Havale'),
        ('Kredi Kartı', 'Kredi Kartı'),
        ('Çek', 'Çek'),
        ('Senet', 'Senet'),
        ('Diğer', 'Diğer'),
    ]

    debt = models.ForeignKey(
        Debt,
        on_delete=models.CASCADE,
        related_name='payments',
        verbose_name='Borç'
    )
    amount = models.DecimalField(
        max_digits=15,
        decimal_places=2,
        verbose_name='Ödeme Tutarı'
    )
    payment_date = models.DateField(verbose_name='Ödeme Tarihi')
    payment_method = models.CharField(
        max_length=20,
        choices=PAYMENT_METHODS,
        default='Nakit',
        verbose_name='Ödeme Yöntemi'
    )
    description = models.TextField(
        blank=True,
        null=True,
        verbose_name='Açıklama'
    )

    created_by = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        verbose_name='Oluşturan'
    )
    created_at = models.DateTimeField(
        auto_now_add=True,
        verbose_name='Oluşturulma Tarihi'
    )

    class Meta:
        verbose_name = 'Borç Ödemesi'
        verbose_name_plural = 'Borç Ödemeleri'
        ordering = ['-payment_date']

    def __str__(self):
        return f"{self.debt} - {self.amount} TL ödeme"

    def save(self, *args, **kwargs):
        """Borç tutarını güncelle"""
        super().save(*args, **kwargs)

        # İlgili borcun ödeme tutarını güncelle
        debt = self.debt
        total_paid = debt.payments.aggregate(
            models.Sum('amount')
        )['amount__sum'] or 0

        debt.paid_amount = total_paid
        debt.save()
