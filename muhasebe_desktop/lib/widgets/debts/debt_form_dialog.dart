import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_constants.dart';
import '../../models/debt.dart';
import '../../models/current_account.dart';
import '../../providers/current_account_provider.dart';
import '../../utils/number_formatters.dart';

class DebtFormDialog extends StatefulWidget {
  final Debt? debt;
  final bool isEditMode;
  final Function(Debt) onSave;
  final Function(String)? onError;

  const DebtFormDialog({
    super.key,
    this.debt,
    this.isEditMode = false,
    required this.onSave,
    this.onError,
  });

  @override
  State<DebtFormDialog> createState() => _DebtFormDialogState();
}

class _DebtFormDialogState extends State<DebtFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  final _referenceNumberController = TextEditingController();
  final _dueDateController = TextEditingController();
  
  int _currentAccountId = 0;
  bool _isLoading = false;
  List<CurrentAccount> _accounts = [];

  @override
  void initState() {
    super.initState();
    _loadAccounts();
    if (widget.isEditMode && widget.debt != null) {
      _descriptionController.text = widget.debt!.description;
      _amountController.text = formatAmountToString(widget.debt!.amount);
      _referenceNumberController.text = widget.debt!.referenceNumber ?? '';
      _dueDateController.text = widget.debt!.formattedDueDate;
      _currentAccountId = widget.debt!.currentAccountId;
    }
  }

  Future<void> _loadAccounts() async {
    try {
      final provider = context.read<CurrentAccountProvider>();
      await provider.loadAccounts();
      if (mounted) {
        setState(() {
          _accounts = provider.getActiveAccounts();
          if (_accounts.isNotEmpty && _currentAccountId == 0) {
            _currentAccountId = _accounts.first.id!;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hesaplar yüklenirken hata: ${e.toString()}'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _referenceNumberController.dispose();
    _dueDateController.dispose();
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
            _buildHeader(),
            const SizedBox(height: 24),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildBasicInfoSection(),
                      const SizedBox(height: 24),
                      _buildDateSection(),
                      const SizedBox(height: 24),
                      _buildAmountSection(),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(
          widget.isEditMode ? Icons.edit : Icons.add,
          color: AppConstants.primaryColor,
          size: 24,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            widget.isEditMode ? 'Borç Düzenle' : 'Yeni Borç Ekle',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppConstants.textPrimary,
            ),
          ),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
          tooltip: 'Kapat',
        ),
      ],
    );
  }

  Widget _buildBasicInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Temel Bilgiler'),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          value: _currentAccountId,
          decoration: InputDecoration(
            labelText: 'Cari Hesap',
            prefixIcon: const Icon(Icons.account_balance),
            border: const OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppConstants.errorColor.withValues(alpha: 0.5), width: 1.5),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppConstants.primaryColor, width: 2),
            ),
          ),
          items: _accounts.map((account) {
            return DropdownMenuItem<int>(
              value: account.id,
              child: Text('${account.name} (${account.accountTypeDisplayName})'),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _currentAccountId = value!;
            });
          },
          validator: (value) {
            if (value == null || value == 0) {
              return 'Cari hesap seçimi zorunludur';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _descriptionController,
          decoration: InputDecoration(
            labelText: 'Açıklama',
            prefixIcon: const Icon(Icons.description),
            border: const OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppConstants.errorColor.withValues(alpha: 0.5), width: 1.5),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppConstants.primaryColor, width: 2),
            ),
          ),
          maxLines: 3,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Açıklama zorunludur';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _referenceNumberController,
          decoration: const InputDecoration(
            labelText: 'Referans No',
            prefixIcon: Icon(Icons.receipt),
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildDateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Tarih Bilgileri'),
        const SizedBox(height: 16),
        TextFormField(
          controller: _dueDateController,
          decoration: InputDecoration(
            labelText: 'Vade Tarihi',
            prefixIcon: const Icon(Icons.calendar_today),
            border: const OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppConstants.errorColor.withValues(alpha: 0.5), width: 1.5),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppConstants.primaryColor, width: 2),
            ),
          ),
          readOnly: true,
          onTap: () => _selectDueDate(),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Vade tarihi zorunludur';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildAmountSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Tutar Bilgileri'),
        const SizedBox(height: 16),
        TextFormField(
          controller: _amountController,
          decoration: InputDecoration(
            labelText: 'Borç Tutarı',
            prefixIcon: const Icon(Icons.attach_money),
            border: const OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppConstants.errorColor.withValues(alpha: 0.5), width: 1.5),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppConstants.primaryColor, width: 2),
            ),
            prefixText: '₺ ',
            hintText: '0,00',
            helperText: 'Binlik ayırıcı otomatik eklenir',
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [CurrencyInputFormatter()],
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Borç tutarı zorunludur';
            }
            try {
              final amount = parseFormattedAmount(value);
              if (amount <= 0) {
                return 'Tutar 0\'dan büyük olmalıdır';
              }
              // Backend max_digits=15, decimal_places=2 destekliyor
              // Maksimum: 999.999.999.999.999,99 TL
              if (amount > 999999999999999.99) {
                return 'Tutar çok büyük (max: 999 trilyon)';
              }
              return null;
            } catch (e) {
              return 'Geçerli bir sayı girin';
            }
          },
        ),
      ],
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
          color: AppConstants.textPrimary,
        ),
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            foregroundColor: AppConstants.textSecondary,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: const Text('İptal'),
        ),
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveForm,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppConstants.primaryColor,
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
    );
  }

  Future<void> _selectDueDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: widget.debt?.dueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );

    if (picked != null) {
      setState(() {
        _dueDateController.text =
            '${picked.day.toString().padLeft(2, '0')}.${picked.month.toString().padLeft(2, '0')}.${picked.year}';
      });
    }
  }

  DateTime _parseDate(String dateStr) {
    final parts = dateStr.split('.');
    if (parts.length != 3) {
      throw FormatException('Invalid date format');
    }
    final day = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final year = int.parse(parts[2]);
    return DateTime(year, month, day);
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final amount = parseFormattedAmount(_amountController.text);

      final debt = Debt(
        id: widget.debt?.id,
        currentAccountId: _currentAccountId,
        currentAccountName: _accounts.firstWhere(
          (account) => account.id == _currentAccountId,
          orElse: () => CurrentAccount(
            id: _currentAccountId,
            name: 'Hesap $_currentAccountId',
            accountType: AccountType.other,
          ),
        ).name,
        amount: amount,
        paidAmount: widget.debt?.paidAmount ?? 0.0,
        remainingAmount: amount - (widget.debt?.paidAmount ?? 0.0),
        description: _descriptionController.text.trim(),
        referenceNumber: _referenceNumberController.text.trim().isEmpty
            ? null
            : _referenceNumberController.text.trim(),
        dueDate: _parseDate(_dueDateController.text),
        createdAt: widget.debt?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await widget.onSave(debt);
      
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      String errorMessage = 'Bilinmeyen bir hata oluştu';
      
      // Handle specific errors
      if (e.toString().contains('zorunludur')) {
        errorMessage = 'Lütfen tüm zorunlu alanları doldurun';
      } else if (e.toString().contains('current_account')) {
        errorMessage = 'Cari hesap seçimi zorunludur';
      } else if (e.toString().contains('amount')) {
        errorMessage = 'Geçerli bir tutar girin';
      } else if (e.toString().contains('description')) {
        errorMessage = 'Açıklama alanı zorunludur';
      } else if (e.toString().contains('due_date')) {
        errorMessage = 'Geçerli bir vade tarihi seçin';
      }
      
      if (widget.onError != null) {
        widget.onError!(errorMessage);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppConstants.errorColor,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }
}