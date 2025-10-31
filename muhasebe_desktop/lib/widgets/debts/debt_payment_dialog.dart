import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../models/debt.dart';

class DebtPaymentDialog extends StatefulWidget {
  final Debt debt;
  final Function(DebtPayment) onSave;

  const DebtPaymentDialog({
    super.key,
    required this.debt,
    required this.onSave,
  });

  @override
  State<DebtPaymentDialog> createState() => _DebtPaymentDialogState();
}

class _DebtPaymentDialogState extends State<DebtPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _paymentDateController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  DebtPaymentMethod _paymentMethod = DebtPaymentMethod.nakit;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _paymentDateController.text = _formatDate(DateTime.now());
  }

  @override
  void dispose() {
    _amountController.dispose();
    _paymentDateController.dispose();
    _descriptionController.dispose();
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
            _buildDebtInfo(),
            const SizedBox(height: 24),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildPaymentInfoSection(),
                      const SizedBox(height: 24),
                      _buildPaymentMethodSection(),
                      const SizedBox(height: 24),
                      _buildDescriptionSection(),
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
          Icons.payment,
          color: AppConstants.primaryColor,
          size: 24,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Ödeme Ekle',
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

  Widget _buildDebtInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Borç Bilgileri',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppConstants.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text('Cari Hesap:'),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  widget.debt.currentAccountName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: AppConstants.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text('Toplam Borç:'),
              ),
              Expanded(
                child: Text(
                  widget.debt.formattedAmount,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppConstants.errorColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text('Ödenen:'),
              ),
              Expanded(
                child: Text(
                  widget.debt.formattedPaidAmount,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppConstants.successColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text('Kalan:'),
              ),
              Expanded(
                child: Text(
                  widget.debt.formattedRemainingAmount,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppConstants.warningColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Ödeme Bilgileri'),
        const SizedBox(height: 16),
        TextFormField(
          controller: _amountController,
          decoration: const InputDecoration(
            labelText: 'Ödeme Tutarı *',
            prefixIcon: Icon(Icons.attach_money),
            border: OutlineInputBorder(),
            prefixText: '₺',
          ),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Ödeme tutarı zorunludur';
            }
            try {
              final amount = double.parse(value);
              if (amount <= 0) {
                return 'Tutar 0\'dan büyük olmalıdır';
              }
              if (amount > widget.debt.remainingAmount) {
                return 'Ödeme tutarı kalan borçtan büyük olamaz';
              }
              return null;
            } catch (e) {
              return 'Geçerli bir sayı girin';
            }
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _paymentDateController,
          decoration: const InputDecoration(
            labelText: 'Ödeme Tarihi *',
            prefixIcon: Icon(Icons.calendar_today),
            border: OutlineInputBorder(),
          ),
          readOnly: true,
          onTap: () => _selectPaymentDate(),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Ödeme tarihi zorunludur';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildPaymentMethodSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Ödeme Yöntemi'),
        const SizedBox(height: 16),
        DropdownButtonFormField<DebtPaymentMethod>(
          value: _paymentMethod,
          decoration: const InputDecoration(
            labelText: 'Ödeme Yöntemi *',
            prefixIcon: Icon(Icons.payment),
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(
              value: DebtPaymentMethod.nakit,
              child: Text('Nakit'),
            ),
            DropdownMenuItem(
              value: DebtPaymentMethod.bankaHavale,
              child: Text('Banka Havale'),
            ),
            DropdownMenuItem(
              value: DebtPaymentMethod.krediKarti,
              child: Text('Kredi Kartı'),
            ),
            DropdownMenuItem(
              value: DebtPaymentMethod.cek,
              child: Text('Çek'),
            ),
            DropdownMenuItem(
              value: DebtPaymentMethod.senet,
              child: Text('Senet'),
            ),
            DropdownMenuItem(
              value: DebtPaymentMethod.diger,
              child: Text('Diğer'),
            ),
          ],
          onChanged: (value) {
            setState(() {
              _paymentMethod = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildDescriptionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Açıklama'),
        const SizedBox(height: 16),
        TextFormField(
          controller: _descriptionController,
          decoration: const InputDecoration(
            labelText: 'Açıklama',
            prefixIcon: Icon(Icons.description),
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Açıklama zorunludur';
            }
            return null;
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
          onPressed: _isLoading ? null : _savePayment,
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
              : const Text('Ödeme Yap'),
        ),
      ],
    );
  }

  Future<void> _selectPaymentDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        _paymentDateController.text = _formatDate(picked);
      });
    }
  }

  Future<void> _savePayment() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final payment = DebtPayment(
        debtId: widget.debt.id!,
        amount: double.parse(_amountController.text),
        paymentDate: _parseDate(_paymentDateController.text),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        paymentMethod: _paymentMethod,
        createdAt: DateTime.now(),
      );

      await widget.onSave(payment);
      
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: ${e.toString()}'),
            backgroundColor: AppConstants.errorColor,
            duration: const Duration(seconds: 5),
          ),
        );
      }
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

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}