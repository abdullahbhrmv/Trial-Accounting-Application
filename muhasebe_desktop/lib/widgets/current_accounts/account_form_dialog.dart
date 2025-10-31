import 'package:flutter/material.dart';

import '../../models/current_account.dart';

class AccountFormDialog extends StatefulWidget {
  final CurrentAccount? account;
  final bool isEditMode;
  final Function(CurrentAccount) onSave;
  final Function(String)? onError;

  const AccountFormDialog({
    super.key,
    this.account,
    required this.isEditMode,
    required this.onSave,
    this.onError,
  });

  @override
  State<AccountFormDialog> createState() => _AccountFormDialogState();
}

class _AccountFormDialogState extends State<AccountFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _taxNumberController = TextEditingController();
  final _addressController = TextEditingController();
  final _balanceController = TextEditingController();
  final _notesController = TextEditingController();
  
  AccountType _accountType = AccountType.customer;
  bool _isActive = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode && widget.account != null) {
      _nameController.text = widget.account!.name;
      _emailController.text = widget.account!.email ?? '';
      _phoneController.text = widget.account!.phone ?? '';
      _taxNumberController.text = widget.account!.taxNumber ?? '';
      _addressController.text = widget.account!.address ?? '';
      _balanceController.text = widget.account!.balance.toString();
      _notesController.text = widget.account!.notes ?? '';
      _accountType = widget.account!.accountType;
      _isActive = widget.account!.isActive;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _taxNumberController.dispose();
    _addressController.dispose();
    _balanceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  widget.isEditMode ? Icons.edit : Icons.add,
                  color: const Color(0xFF3498DB),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.isEditMode ? 'Hesabı Düzenle' : 'Yeni Hesap Ekle',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  tooltip: 'Kapat',
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Form
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Basic Information Section
                      _buildSectionTitle('Temel Bilgiler'),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                labelText: 'Hesap Adı *',
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(),
                                errorStyle: TextStyle(color: Color(0xFFE74C3C)),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Hesap adı zorunludur';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<AccountType>(
                              value: _accountType,
                              decoration: const InputDecoration(
                                labelText: 'Hesap Türü *',
                                prefixIcon: Icon(Icons.category),
                                border: OutlineInputBorder(),
                                errorStyle: TextStyle(color: Color(0xFFE74C3C)),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: AccountType.customer,
                                  child: Text('Müşteri'),
                                ),
                                DropdownMenuItem(
                                  value: AccountType.supplier,
                                  child: Text('Tedarikçi'),
                                ),
                                DropdownMenuItem(
                                  value: AccountType.other,
                                  child: Text('Diğer'),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _accountType = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                labelText: 'E-posta',
                                prefixIcon: Icon(Icons.email),
                                border: OutlineInputBorder(),
                                errorStyle: TextStyle(color: Color(0xFFE74C3C)),
                              ),
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value != null && value.trim().isNotEmpty) {
                                  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                                  if (!emailRegex.hasMatch(value.trim())) {
                                    return 'Geçerli bir e-posta adresi girin';
                                  }
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _phoneController,
                              decoration: const InputDecoration(
                                labelText: 'Telefon',
                                prefixIcon: Icon(Icons.phone),
                                border: OutlineInputBorder(),
                                errorStyle: TextStyle(color: Color(0xFFE74C3C)),
                              ),
                              keyboardType: TextInputType.phone,
                              validator: (value) {
                                if (value != null && value.trim().isNotEmpty) {
                                  final phoneRegex = RegExp(r'^[\d\s\-\(\)]+$');
                                  if (!phoneRegex.hasMatch(value.trim())) {
                                    return 'Geçerli bir telefon numarası girin';
                                  }
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _taxNumberController,
                              decoration: const InputDecoration(
                                labelText: 'Vergi Numarası',
                                prefixIcon: Icon(Icons.receipt),
                                border: OutlineInputBorder(),
                                errorStyle: TextStyle(color: Color(0xFFE74C3C)),
                              ),
                              validator: (value) {
                                if (value != null && value.trim().isNotEmpty) {
                                  if (value.trim().length < 10) {
                                    return 'Vergi numarası en az 10 karakter olmalıdır';
                                  }
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _addressController,
                        decoration: const InputDecoration(
                          labelText: 'Adres',
                          prefixIcon: Icon(Icons.location_on),
                          border: OutlineInputBorder(),
                          errorStyle: TextStyle(color: Color(0xFFE74C3C)),
                        ),
                        maxLines: 2,
                        validator: (value) {
                          if (value != null && value.trim().isNotEmpty) {
                            if (value.trim().length < 10) {
                              return 'Adres en az 10 karakter olmalıdır';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      // Balance Section
                      _buildSectionTitle('Bakiye Bilgileri'),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _balanceController,
                        decoration: const InputDecoration(
                          labelText: 'Bakiye',
                          prefixIcon: Icon(Icons.account_balance_wallet),
                          border: OutlineInputBorder(),
                          prefixText: '₺',
                          errorStyle: TextStyle(color: Color(0xFFE74C3C)),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Bakiye zorunludur';
                          }
                          try {
                            final balance = double.parse(value);
                            if (balance < 0) {
                              return 'Bakiye negatif olamaz';
                            }
                            if (balance > 999999999) {
                              return 'Bakiye çok büyük';
                            }
                            return null;
                          } catch (e) {
                            return 'Geçerli bir sayı girin';
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notlar',
                          prefixIcon: Icon(Icons.note),
                          border: OutlineInputBorder(),
                          errorStyle: TextStyle(color: Color(0xFFE74C3C)),
                        ),
                        maxLines: 3,
                        validator: (value) {
                          if (value != null && value.trim().isNotEmpty) {
                            if (value.trim().length > 500) {
                              return 'Notlar en fazla 500 karakter olabilir';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      // Status Section
                      _buildSectionTitle('Durum'),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Hesap Durumu:',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF2C3E50),
                              ),
                            ),
                          ),
                          Switch(
                            value: _isActive,
                            onChanged: (value) {
                              setState(() {
                                _isActive = value;
                              });
                            },
                            activeColor: const Color(0xFF27AE60),
                            activeTrackColor: const Color(0xFF27AE60).withOpacity(0.3),
                            inactiveThumbColor: const Color(0xFFE74C3C),
                            inactiveTrackColor: const Color(0xFFE74C3C).withOpacity(0.3),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isLoading ? null : () => Navigator.pop(context),
                  child: const Text('İptal'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF7F8C8D),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3498DB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(widget.isEditMode ? 'Güncelle' : 'Kaydet'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Container(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2C3E50),
        ),
      ),
    );
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final account = CurrentAccount(
        id: widget.account?.id,
        name: _nameController.text.trim(),
        email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        taxNumber: _taxNumberController.text.trim().isEmpty ? null : _taxNumberController.text.trim(),
        address: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
        balance: double.tryParse(_balanceController.text) ?? 0.0,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        accountType: _accountType,
        isActive: _isActive,
        createdAt: widget.account?.createdAt,
        updatedAt: DateTime.now(),
      );

      await widget.onSave(account);
      
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      // Hata mesajını göster
      String errorMessage = 'Bilinmeyen bir hata oluştu';
      
      // Backend'den gelen özel hataları kontrol et
      if (e.toString().contains('Hesap adı zorunludur')) {
        errorMessage = 'Hesap adı alanı zorunludur';
      } else if (e.toString().contains('Hesap türü zorunludur')) {
        errorMessage = 'Hesap türü alanı zorunludur';
      } else if (e.toString().contains('name')) {
        errorMessage = 'Hesap adı hatalı: ${e.toString()}';
      } else if (e.toString().contains('account_type')) {
        errorMessage = 'Hesap türü hatalı: ${e.toString()}';
      } else if (e.toString().contains('created_by')) {
        errorMessage = 'Kullanıcı bilgileri alınamadı';
      } else if (e.toString().contains('400')) {
        errorMessage = 'Gönderilen verilerde hata var. Lütfen tüm alanları kontrol edin.';
      } else if (e.toString().contains('401')) {
        errorMessage = 'Yetkilendirme hatası. Lütfen tekrar giriş yapın.';
      } else if (e.toString().contains('403')) {
        errorMessage = 'Bu işlem için yetkiniz yok.';
      } else if (e.toString().contains('500')) {
        errorMessage = 'Sunucu hatası. Lütfen daha sonra tekrar deneyin.';
      } else if (e.toString().contains('timeout')) {
        errorMessage = 'İşlem zaman aşımına uğradı. İnternet bağlantınızı kontrol edin.';
      } else if (e.toString().contains('connection')) {
        errorMessage = 'Bağlantı hatası. İnternet bağlantınızı kontrol edin.';
      }
      
      if (widget.onError != null) {
        widget.onError!(errorMessage);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: const Color(0xFFE74C3C),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Detaylar',
              textColor: Colors.white,
              onPressed: () {
                // Detaylı hata dialog'u göster
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Hata Detayları'),
                    content: SingleChildScrollView(
                      child: Text(
                        'Hata Mesajı: $errorMessage\n\n'
                        'Orijinal Hata: ${e.toString()}\n\n'
                        'Lütfen form alanlarını kontrol edin ve tekrar deneyin.',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Tamam'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      }
    }
  }
}
