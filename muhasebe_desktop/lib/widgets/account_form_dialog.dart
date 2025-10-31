import 'package:flutter/material.dart';
import '../models/current_account.dart';

class AccountFormDialog extends StatefulWidget {
  final CurrentAccount? account;
  final Function(CurrentAccount) onSave;

  const AccountFormDialog({
    super.key,
    this.account,
    required this.onSave,
  });

  @override
  State<AccountFormDialog> createState() => _AccountFormDialogState();
}

class _AccountFormDialogState extends State<AccountFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _taxNumberController;
  late TextEditingController _taxOfficeController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _countryController;
  late TextEditingController _postalCodeController;
  late TextEditingController _websiteController;
  late TextEditingController _notesController;
  late AccountType _selectedAccountType;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    _nameController = TextEditingController(text: widget.account?.name ?? '');
    _taxNumberController = TextEditingController(text: widget.account?.taxNumber ?? '');
    _taxOfficeController = TextEditingController(text: widget.account?.taxOffice ?? '');
    _phoneController = TextEditingController(text: widget.account?.phone ?? '');
    _emailController = TextEditingController(text: widget.account?.email ?? '');
    _addressController = TextEditingController(text: widget.account?.address ?? '');
    _cityController = TextEditingController(text: widget.account?.city ?? '');
    _countryController = TextEditingController(text: widget.account?.country ?? '');
    _postalCodeController = TextEditingController(text: widget.account?.postalCode ?? '');
    _websiteController = TextEditingController(text: widget.account?.website ?? '');
    _notesController = TextEditingController(text: widget.account?.notes ?? '');
    _selectedAccountType = widget.account?.accountType ?? AccountType.customer;
    _isActive = widget.account?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _taxNumberController.dispose();
    _taxOfficeController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    _postalCodeController.dispose();
    _websiteController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final account = CurrentAccount(
      id: widget.account?.id,
      name: _nameController.text.trim(),
      accountType: _selectedAccountType,
      taxNumber: _taxNumberController.text.trim().isEmpty ? null : _taxNumberController.text.trim(),
      taxOffice: _taxOfficeController.text.trim().isEmpty ? null : _taxOfficeController.text.trim(),
      phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
      email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
      address: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
      city: _cityController.text.trim().isEmpty ? null : _cityController.text.trim(),
      country: _countryController.text.trim().isEmpty ? null : _countryController.text.trim(),
      postalCode: _postalCodeController.text.trim().isEmpty ? null : _postalCodeController.text.trim(),
      website: _websiteController.text.trim().isEmpty ? null : _websiteController.text.trim(),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      isActive: _isActive,
      totalDebt: widget.account?.totalDebt ?? 0.0,
      totalPaid: widget.account?.totalPaid ?? 0.0,
      balance: widget.account?.balance ?? 0.0,
      createdAt: widget.account?.createdAt,
      updatedAt: widget.account?.updatedAt,
    );

    widget.onSave(account);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.9,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Başlık
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.account == null ? 'Yeni Cari Hesap' : 'Cari Hesap Düzenle',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Form
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Temel Bilgiler
                      _buildSectionTitle('Temel Bilgiler'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                labelText: 'Hesap Adı *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Hesap adı gereklidir';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: DropdownButtonFormField<AccountType>(
                              value: _selectedAccountType,
                              decoration: const InputDecoration(
                                labelText: 'Hesap Türü *',
                                border: OutlineInputBorder(),
                              ),
                              items: AccountType.values.map((type) {
                                return DropdownMenuItem(
                                  value: type,
                                  child: Text(_getAccountTypeName(type)),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _selectedAccountType = value;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Vergi Bilgileri
                      _buildSectionTitle('Vergi Bilgileri'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _taxNumberController,
                              decoration: const InputDecoration(
                                labelText: 'Vergi Numarası',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _taxOfficeController,
                              decoration: const InputDecoration(
                                labelText: 'Vergi Dairesi',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // İletişim Bilgileri
                      _buildSectionTitle('İletişim Bilgileri'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _phoneController,
                              decoration: const InputDecoration(
                                labelText: 'Telefon',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.phone,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                labelText: 'E-posta',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                                  if (!emailRegex.hasMatch(value)) {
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

                      // Adres Bilgileri
                      _buildSectionTitle('Adres Bilgileri'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _addressController,
                        decoration: const InputDecoration(
                          labelText: 'Adres',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _cityController,
                              decoration: const InputDecoration(
                                labelText: 'Şehir',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _postalCodeController,
                              decoration: const InputDecoration(
                                labelText: 'Posta Kodu',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _countryController,
                        decoration: const InputDecoration(
                          labelText: 'Ülke',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Diğer Bilgiler
                      _buildSectionTitle('Diğer Bilgiler'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _websiteController,
                        decoration: const InputDecoration(
                          labelText: 'Web Sitesi',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.url,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notlar',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),

                      // Durum
                      Row(
                        children: [
                          Checkbox(
                            value: _isActive,
                            onChanged: (value) {
                              setState(() {
                                _isActive = value ?? false;
                              });
                            },
                          ),
                          const Text('Aktif'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Butonlar
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('İptal'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _save,
                  child: const Text('Kaydet'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _getAccountTypeName(AccountType type) {
    switch (type) {
      case AccountType.customer:
        return 'Müşteri';
      case AccountType.supplier:
        return 'Tedarikçi';
      case AccountType.other:
        return 'Diğer';
    }
  }
}
