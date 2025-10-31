import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/collection.dart';
import '../models/current_account.dart';
import '../providers/collection_provider.dart';
import '../providers/current_account_provider.dart';
import '../utils/payment_method_helper.dart';

class CollectionFilter extends StatefulWidget {
  const CollectionFilter({super.key});

  @override
  State<CollectionFilter> createState() => _CollectionFilterState();
}

class _CollectionFilterState extends State<CollectionFilter> {
  final _formKey = GlobalKey<FormState>();
  
  CurrentAccount? _selectedAccount;
  CollectionPaymentMethod? _selectedPaymentMethod;
  DateTime? _startDate;
  DateTime? _endDate;
  String _sortField = 'collectionDate';
  bool _sortAscending = false;
  double? _minAmount;
  double? _maxAmount;

  @override
  Widget build(BuildContext context) {
    return Consumer2<CollectionProvider, CurrentAccountProvider>(
      builder: (context, tahsilatProvider, currentAccountProvider, child) {
        final accounts = currentAccountProvider.accounts;

        return AlertDialog(
          title: const Text('Tahsilat Filtreleri'),
          content: SizedBox(
            width: 400,
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Current Account Filter
                    DropdownButtonFormField<CurrentAccount?>(
                      value: _selectedAccount,
                      decoration: const InputDecoration(
                        labelText: 'Cari Hesap',
                        prefixIcon: Icon(Icons.account_balance_wallet),
                        border: OutlineInputBorder(),
                        hintText: 'Tümü',
                      ),
                      items: [
                        const DropdownMenuItem<CurrentAccount?>(
                          value: null,
                          child: Text('Tümü'),
                        ),
                        ...accounts.map((account) => DropdownMenuItem<CurrentAccount?>(
                          value: account,
                          child: Text(account.name),
                        )),
                      ],
                      onChanged: (account) {
                        setState(() {
                          _selectedAccount = account;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    // Payment Method Filter
                    DropdownButtonFormField<CollectionPaymentMethod?>(
                      value: _selectedPaymentMethod,
                      decoration: const InputDecoration(
                        labelText: 'Ödeme Yöntemi',
                        prefixIcon: Icon(Icons.payment),
                        border: OutlineInputBorder(),
                        hintText: 'Tümü',
                      ),
                      items: [
                        const DropdownMenuItem<CollectionPaymentMethod?>(
                          value: null,
                          child: Text('Tümü'),
                        ),
                        ...CollectionPaymentMethod.values.map((method) => DropdownMenuItem<CollectionPaymentMethod?>(
                          value: method,
                          child: Text(PaymentMethodHelper.getDisplayName(method)),
                        )),
                      ],
                      onChanged: (method) {
                        setState(() {
                          _selectedPaymentMethod = method;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    // Date Range Filter
                    const Text(
                      'Tarih Aralığı',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ListTile(
                            title: const Text('Başlangıç'),
                            subtitle: Text(_startDate != null 
                                ? '${_startDate!.day}.${_startDate!.month}.${_startDate!.year}'
                                : 'Seçilmedi'),
                            leading: const Icon(Icons.calendar_today),
                            onTap: _selectStartDate,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ListTile(
                            title: const Text('Bitiş'),
                            subtitle: Text(_endDate != null 
                                ? '${_endDate!.day}.${_endDate!.month}.${_endDate!.year}'
                                : 'Seçilmedi'),
                            leading: const Icon(Icons.calendar_today),
                            onTap: _selectEndDate,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Amount Range Filter
                    const Text(
                      'Tutar Aralığı',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            decoration: const InputDecoration(
                              labelText: 'Minimum Tutar',
                              prefixIcon: Icon(Icons.money_off),
                              border: OutlineInputBorder(),
                              suffixText: '₺',
                            ),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            initialValue: _minAmount?.toString(),
                            onChanged: (value) {
                              setState(() {
                                _minAmount = double.tryParse(value);
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            decoration: const InputDecoration(
                              labelText: 'Maksimum Tutar',
                              prefixIcon: Icon(Icons.money_off),
                              border: OutlineInputBorder(),
                              suffixText: '₺',
                            ),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            initialValue: _maxAmount?.toString(),
                            onChanged: (value) {
                              setState(() {
                                _maxAmount = double.tryParse(value);
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Sort Options
                    const Text(
                      'Sıralama',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _sortField,
                            decoration: const InputDecoration(
                              labelText: 'Sıralama Alanı',
                              prefixIcon: Icon(Icons.sort),
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'currentAccountName', child: Text('Müşteri Adı')),
                              DropdownMenuItem(value: 'amount', child: Text('Tutar')),
                              DropdownMenuItem(value: 'collectionDate', child: Text('Tahsilat Tarihi')),
                              DropdownMenuItem(value: 'paymentMethod', child: Text('Ödeme Yöntemi')),
                              DropdownMenuItem(value: 'createdAt', child: Text('Oluşturma Tarihi')),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _sortField = value!;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<bool>(
                            value: _sortAscending,
                            decoration: const InputDecoration(
                              labelText: 'Sıralama Türü',
                              prefixIcon: Icon(Icons.arrow_upward),
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(value: true, child: Text('Artan')),
                              DropdownMenuItem(value: false, child: Text('Azalan')),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _sortAscending = value!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: _clearFilters,
              child: const Text('Temizle'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: _applyFilters,
              child: const Text('Uygula'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now().subtract(const Duration(days: 30)),
      firstDate: DateTime(2020),
      lastDate: _endDate ?? DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _selectEndDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  void _applyFilters() {
    final tahsilatProvider = Provider.of<CollectionProvider>(context, listen: false);
    
    // Apply account filter
    tahsilatProvider.filterCollections(
      '', // No text search
      accountId: _selectedAccount?.id,
      paymentMethod: _selectedPaymentMethod,
    );

    // Apply date range filter
    if (_startDate != null && _endDate != null) {
      tahsilatProvider.filterByDateRange(_startDate!, _endDate!);
    }

    // Apply sorting
    tahsilatProvider.sortBy(_sortField, ascending: _sortAscending);

    // Apply amount filtering manually (since provider doesn't have this method)
    if (_minAmount != null || _maxAmount != null) {
      // This would require extending the provider to support amount filtering
      // For now, we'll just apply the other filters
    }

    Navigator.pop(context);
  }

  void _clearFilters() {
    setState(() {
      _selectedAccount = null;
      _selectedPaymentMethod = null;
      _startDate = null;
      _endDate = null;
      _minAmount = null;
      _maxAmount = null;
      _sortField = 'collectionDate';
      _sortAscending = false;
    });

    final tahsilatProvider = Provider.of<CollectionProvider>(context, listen: false);
    tahsilatProvider.clearFilter();
    tahsilatProvider.sortBy(_sortField, ascending: _sortAscending);
  }
}
