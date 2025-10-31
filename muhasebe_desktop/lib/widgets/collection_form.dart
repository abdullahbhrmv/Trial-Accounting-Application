import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/collection.dart';
import '../models/current_account.dart';
import '../providers/collection_provider.dart';
import '../providers/current_account_provider.dart';
import '../utils/payment_method_helper.dart';

class CollectionForm extends StatefulWidget {
  final Collection? collection;

  const CollectionForm({super.key, this.collection});

  @override
  State<CollectionForm> createState() => _CollectionFormState();
}

class _CollectionFormState extends State<CollectionForm> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  CurrentAccount? _selectedAccount;
  CollectionPaymentMethod _selectedPaymentMethod = CollectionPaymentMethod.cash;
  DateTime _selectedDate = DateTime.now();
  OutstandingDebt? _selectedDebt;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.collection != null) {
      _initializeWithCollection(widget.collection!);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _initializeWithCollection(Collection tahsilat) {
    _amountController.text = tahsilat.amount.toString();
    _descriptionController.text = tahsilat.description;
    _selectedPaymentMethod = tahsilat.paymentMethod;
    _selectedDate = tahsilat.collectionDate;
    
    // Find the current account
    final currentAccountProvider = Provider.of<CurrentAccountProvider>(context, listen: false);
    final accounts = currentAccountProvider.accounts;
    _selectedAccount = accounts.isNotEmpty 
        ? accounts.firstWhere(
            (account) => account.id == tahsilat.currentAccountId,
            orElse: () => accounts.first,
          )
        : null;
  }

  Future<void> _saveCollection() async {
    if (!_formKey.currentState!.validate() || _selectedAccount == null) return;

    setState(() => _isLoading = true);

    try {
      final tahsilatProvider = Provider.of<CollectionProvider>(context, listen: false);
      
      final tahsilat = Collection(
        id: widget.collection?.id,
        currentAccountId: _selectedAccount!.id!,
        currentAccountName: _selectedAccount!.name,
        amount: double.parse(_amountController.text),
        collectionDate: _selectedDate,
        description: _descriptionController.text.trim(),
        paymentMethod: _selectedPaymentMethod,
        referenceDebtId: _selectedDebt?.id,
        referenceDebtInfo: _selectedDebt != null ? ReferenceDebtInfo(
          id: _selectedDebt!.id,
          description: _selectedDebt!.description,
          amount: _selectedDebt!.amount,
          remainingAmount: _selectedDebt!.remainingAmount,
        ) : null,
        createdAt: widget.collection?.createdAt ?? DateTime.now(),
      );

      if (widget.collection == null) {
        await tahsilatProvider.createCollection(tahsilat);
      } else {
        await tahsilatProvider.updateCollection(tahsilat);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.collection == null 
                ? 'Tahsilat başarıyla eklendi' 
                : 'Tahsilat başarıyla güncellendi'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<CollectionProvider, CurrentAccountProvider>(
      builder: (context, tahsilatProvider, currentAccountProvider, child) {
        final accounts = currentAccountProvider.accounts;
        final outstandingDebts = tahsilatProvider.outstandingDebts;

        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              // Modern Header with gradient
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade600, Colors.blue.shade800],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.collection == null ? 'Yeni Tahsilat' : 'Tahsilatı Düzenle',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            widget.collection == null
                                ? 'Yeni tahsilat kaydı oluştur'
                                : 'Mevcut tahsilat kaydını düzenle',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      tooltip: 'Kapat',
                    ),
                  ],
                ),
              ),
              // Form
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(24.0),
                        children: [
                          // Current Account Selection
                          DropdownButtonFormField<CurrentAccount>(
                            value: _selectedAccount,
                            decoration: const InputDecoration(
                              labelText: 'Cari Hesap',
                              prefixIcon: Icon(Icons.account_balance_wallet),
                              border: OutlineInputBorder(),
                            ),
                            items: accounts.map((account) {
                              return DropdownMenuItem(
                                value: account,
                                child: Text(account.name),
                              );
                            }).toList(),
                            onChanged: (account) {
                              setState(() {
                                _selectedAccount = account;
                                _selectedDebt = null; // Reset selected debt when account changes
                              });
                            },
                            validator: (value) {
                              if (value == null) {
                                return 'Lütfen bir cari hesap seçin';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          // Outstanding Debt Selection
                          if (_selectedAccount != null)
                            DropdownButtonFormField<OutstandingDebt>(
                              value: _selectedDebt,
                              decoration: const InputDecoration(
                                labelText: 'İlişkilendirilecek Borç (İsteğe Bağlı)',
                                prefixIcon: Icon(Icons.receipt_long),
                                border: OutlineInputBorder(),
                                helperText: 'Varsa bu tahsilatı bir borca ilişkilendirebilirsiniz',
                              ),
                              items: outstandingDebts
                                  .where((debt) => debt.currentAccount.id == _selectedAccount!.id)
                                  .map((debt) {
                                return DropdownMenuItem(
                                  value: debt,
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          debt.description,
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Kalan: ${debt.formattedRemainingAmount}',
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (debt) {
                                setState(() {
                                  _selectedDebt = debt;
                                  if (debt != null) {
                                    _amountController.text = debt.remainingAmount.toString();
                                  }
                                });
                              },
                            ),
                          const SizedBox(height: 16),
                          // Amount
                          TextFormField(
                            controller: _amountController,
                            decoration: const InputDecoration(
                              labelText: 'Collection Tutarı',
                              prefixIcon: Icon(Icons.attach_money),
                              border: OutlineInputBorder(),
                              suffixText: '₺',
                            ),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                            ],
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Lütfen tutar girin';
                              }
                              final amount = double.tryParse(value);
                              if (amount == null || amount <= 0) {
                                return 'Geçerli bir tutar girin';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          // Description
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
                                return 'Lütfen açıklama girin';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          // Payment Method
                          DropdownButtonFormField<CollectionPaymentMethod>(
                            value: _selectedPaymentMethod,
                            decoration: const InputDecoration(
                              labelText: 'Ödeme Yöntemi',
                              prefixIcon: Icon(Icons.payment),
                              border: OutlineInputBorder(),
                            ),
                            items: PaymentMethodHelper.getDropdownItems(),
                            onChanged: (method) {
                              setState(() {
                                _selectedPaymentMethod = method!;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          // Collection Date
                          ListTile(
                            title: const Text('Tahsilat Tarihi'),
                            subtitle: Text(
                              '${_selectedDate.day.toString().padLeft(2, '0')}.'
                              '${_selectedDate.month.toString().padLeft(2, '0')}.'
                              '${_selectedDate.year}',
                            ),
                            leading: const Icon(Icons.calendar_today),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: _selectDate,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 32),
                          // Save Button
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _saveCollection,
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : Text(widget.collection == null 
                                      ? 'Tahsilat Ekle' 
                                      : 'Güncelle'),
                            ),
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
      },
    );
  }
}
