from django.contrib.auth.models import AbstractUser
from django.db import models

class User(AbstractUser):
    USER_TYPES = [
        ('admin', 'Yönetici'),
        ('staff', 'Personel'),
        ('sub_user', 'Alt Kullanıcı'),
    ]
    
    user_type = models.CharField(max_length=20, choices=USER_TYPES, default='staff')
    parent_user = models.ForeignKey('self', on_delete=models.SET_NULL, null=True, blank=True, 
                                   related_name='sub_users', verbose_name='Üst Kullanıcı')
    phone = models.CharField(max_length=20, blank=True, null=True, verbose_name='Telefon')
    address = models.TextField(blank=True, null=True, verbose_name='Adres')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    updated_at = models.DateTimeField(auto_now=True, verbose_name='Güncellenme Tarihi')
    
    class Meta:
        verbose_name = 'Kullanıcı'
        verbose_name_plural = 'Kullanıcılar'
    
    def __str__(self):
        return f"{self.get_full_name()} ({self.get_user_type_display()})"

class Group(models.Model):
    name = models.CharField(max_length=100, unique=True, verbose_name='Grup Adı')
    description = models.TextField(blank=True, null=True, verbose_name='Açıklama')
    created_by = models.ForeignKey(User, on_delete=models.CASCADE, verbose_name='Oluşturan')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    
    class Meta:
        verbose_name = 'Grup'
        verbose_name_plural = 'Gruplar'
    
    def __str__(self):
        return self.name

class GroupMember(models.Model):
    group = models.ForeignKey(Group, on_delete=models.CASCADE, related_name='members', verbose_name='Grup')
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='group_memberships', verbose_name='Kullanıcı')
    joined_at = models.DateTimeField(auto_now_add=True, verbose_name='Katılım Tarihi')
    
    class Meta:
        verbose_name = 'Grup Üyesi'
        verbose_name_plural = 'Grup Üyeleri'
        unique_together = ['group', 'user']
    
    def __str__(self):
        return f"{self.user.username} - {self.group.name}"
