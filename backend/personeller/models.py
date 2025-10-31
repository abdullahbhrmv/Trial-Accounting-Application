from django.db import models
from muhasebe_kullanicilar.models import User

class Staff(models.Model):
    STATUS_CHOICES = [
        ('active', 'Aktif'),
        ('passive', 'Pasif'),
        ('on_leave', 'İzinli'),
        ('resigned', 'Ayrılmış'),
    ]
    
    GENDER_CHOICES = [
        ('male', 'Erkek'),
        ('female', 'Kadın'),
        ('other', 'Diğer'),
    ]
    
    # Kişisel bilgiler
    first_name = models.CharField(max_length=100, verbose_name='Ad')
    last_name = models.CharField(max_length=100, verbose_name='Soyad')
    tc_kimlik = models.CharField(max_length=11, unique=True, verbose_name='TC Kimlik No')
    gender = models.CharField(max_length=10, choices=GENDER_CHOICES, verbose_name='Cinsiyet')
    birth_date = models.DateField(verbose_name='Doğum Tarihi')
    birth_place = models.CharField(max_length=100, verbose_name='Doğum Yeri')
    
    # İletişim bilgileri
    phone = models.CharField(max_length=20, verbose_name='Telefon')
    email = models.EmailField(unique=True, verbose_name='E-posta')
    address = models.TextField(verbose_name='Adres')
    
    # İş bilgileri
    employee_id = models.CharField(max_length=20, unique=True, verbose_name='Personel No')
    department = models.CharField(max_length=100, verbose_name='Departman')
    position = models.CharField(max_length=100, verbose_name='Pozisyon')
    hire_date = models.DateField(verbose_name='İşe Başlangıç Tarihi')
    termination_date = models.DateField(null=True, blank=True, verbose_name='İşten Ayrılma Tarihi')
    
    # Mali bilgiler
    salary = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Maaş')
    bank_name = models.CharField(max_length=100, blank=True, null=True, verbose_name='Banka Adı')
    iban = models.CharField(max_length=34, blank=True, null=True, verbose_name='IBAN')
    
    # Durum
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='active', verbose_name='Durum')
    
    # Sistem ilişkileri
    user_account = models.OneToOneField(User, on_delete=models.SET_NULL, null=True, blank=True, 
                                     related_name='staff_profile', verbose_name='Sistem Kullanıcısı')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, related_name='created_staff', verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    updated_at = models.DateTimeField(auto_now=True, verbose_name='Güncellenme Tarihi')
    
    class Meta:
        verbose_name = 'Personel'
        verbose_name_plural = 'Personeller'
        ordering = ['last_name', 'first_name']
    
    def __str__(self):
        return f"{self.first_name} {self.last_name} ({self.employee_id})"
    
    @property
    def full_name(self):
        return f"{self.first_name} {self.last_name}"

class StaffDocument(models.Model):
    DOCUMENT_TYPES = [
        ('cv', 'Özgeçmiş'),
        ('id_card', 'Kimlik Fotokopisi'),
        ('diploma', 'Diploma'),
        ('residence', 'İkametgah'),
        ('health_report', 'Sağlık Raporu'),
        ('criminal_record', 'Adli Sicil Kaydı'),
        ('contract', 'İş Sözleşmesi'),
        ('other', 'Diğer'),
    ]
    
    staff = models.ForeignKey(Staff, on_delete=models.CASCADE, related_name='documents', verbose_name='Personel')
    document_type = models.CharField(max_length=20, choices=DOCUMENT_TYPES, verbose_name='Belge Tipi')
    document_name = models.CharField(max_length=200, verbose_name='Belge Adı')
    
    # Dosya bilgileri
    file = models.FileField(upload_to='staff_documents/', verbose_name='Dosya')
    file_size = models.BigIntegerField(null=True, blank=True, verbose_name='Dosya Boyutu')
    
    # Tarih bilgileri
    issue_date = models.DateField(null=True, blank=True, verbose_name='Düzenleme Tarihi')
    expiry_date = models.DateField(null=True, blank=True, verbose_name='Geçerlilik Tarihi')
    
    description = models.TextField(blank=True, null=True, verbose_name='Açıklama')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Yükleyen')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Yükleme Tarihi')
    
    class Meta:
        verbose_name = 'Personel Belgesi'
        verbose_name_plural = 'Personel Belgeleri'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.staff.full_name} - {self.get_document_type_display()}"

class SalaryPayment(models.Model):
    PAYMENT_TYPES = [
        ('monthly', 'Aylık Maaş'),
        ('bonus', 'Bonus'),
        ('advance', 'Avans'),
        ('overtime', 'Fazla Mesai'),
        ('other', 'Diğer'),
    ]
    
    staff = models.ForeignKey(Staff, on_delete=models.CASCADE, related_name='salary_payments', verbose_name='Personel')
    payment_type = models.CharField(max_length=20, choices=PAYMENT_TYPES, verbose_name='Ödeme Tipi')
    
    # Finansal bilgiler
    gross_salary = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Brüt Ücret')
    tax_deduction = models.DecimalField(max_digits=15, decimal_places=2, default=0, verbose_name='Vergi Kesintisi')
    ssg_deduction = models.DecimalField(max_digits=15, decimal_places=2, default=0, verbose_name='SGK Kesintisi')
    other_deductions = models.DecimalField(max_digits=15, decimal_places=2, default=0, verbose_name='Diğer Kesintiler')
    net_salary = models.DecimalField(max_digits=15, decimal_places=2, verbose_name='Net Ücret')
    
    # Dönem bilgileri
    payment_date = models.DateField(verbose_name='Ödeme Tarihi')
    period_start = models.DateField(verbose_name='Dönem Başlangıcı')
    period_end = models.DateField(verbose_name='Dönem Bitişi')
    
    description = models.TextField(blank=True, null=True, verbose_name='Açıklama')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    
    class Meta:
        verbose_name = 'Maaş Ödemesi'
        verbose_name_plural = 'Maaş Ödemeleri'
        ordering = ['-payment_date']
    
    def __str__(self):
        return f"{self.staff.full_name} - {self.net_salary} TL ({self.payment_date})"

class StaffLeave(models.Model):
    LEAVE_TYPES = [
        ('annual', 'Yıllık İzin'),
        ('medical', 'Hastalık İzni'),
        ('maternity', 'Doğum İzni'),
        ('unpaid', 'Ücretsiz İzin'),
        ('other', 'Diğer'),
    ]
    
    STATUS_CHOICES = [
        ('pending', 'Beklemede'),
        ('approved', 'Onaylı'),
        ('rejected', 'Reddedildi'),
        ('cancelled', 'İptal Edildi'),
    ]
    
    staff = models.ForeignKey(Staff, on_delete=models.CASCADE, related_name='leaves', verbose_name='Personel')
    leave_type = models.CharField(max_length=20, choices=LEAVE_TYPES, verbose_name='İzin Tipi')
    
    # Tarih bilgileri
    start_date = models.DateField(verbose_name='Başlangıç Tarihi')
    end_date = models.DateField(verbose_name='Bitiş Tarihi')
    return_date = models.DateField(verbose_name='İşe Başlama Tarihi')
    
    # Süre bilgileri
    total_days = models.IntegerField(verbose_name='Toplam Gün Sayısı')
    used_annual_days = models.IntegerField(default=0, verbose_name='Kullanılan Yıllık İzin Günü')
    
    # Durum
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='pending', verbose_name='Durum')
    
    reason = models.TextField(verbose_name='İzin Sebebi')
    notes = models.TextField(blank=True, null=True, verbose_name='Notlar')
    
    # Onay bilgileri
    approved_by = models.ForeignKey(User, on_delete=models.SET_NULL, null=True, blank=True, 
                                  related_name='approved_leaves', verbose_name='Onaylayan')
    approved_at = models.DateTimeField(null=True, blank=True, verbose_name='Onay Tarihi')
    
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    
    class Meta:
        verbose_name = 'Personel İzni'
        verbose_name_plural = 'Personel İzinleri'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.staff.full_name} - {self.get_leave_type_display()} ({self.start_date} - {self.end_date})"
