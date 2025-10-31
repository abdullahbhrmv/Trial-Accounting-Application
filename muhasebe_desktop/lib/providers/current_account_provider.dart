import 'package:flutter/material.dart';
import '../models/current_account.dart';
import '../services/api_service.dart';

class CurrentAccountProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<CurrentAccount> _accounts = [];
  List<CurrentAccount> _filteredAccounts = [];
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _summary;

  List<CurrentAccount> get accounts => _accounts;
  List<CurrentAccount> get filteredAccounts => _filteredAccounts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic>? get summary => _summary;

  Future<void> loadAccounts() async {
    if (_isLoading) return; // Prevent multiple calls
    
    _setLoading(true);
    _error = null;

    try {
      final accounts = await _apiService.getCurrentAccounts();
      _accounts = accounts;
      _filteredAccounts = accounts;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners(); // Separate notify call
    }
  }

  Future<void> createAccount(CurrentAccount account) async {
    if (_isLoading) return;
    
    _setLoading(true);
    _error = null;

    try {
      final newAccount = await _apiService.createCurrentAccount(account);
      _accounts.add(newAccount);
      _applyFilter();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners(); // Separate notify call
    }
  }

  Future<void> updateAccount(CurrentAccount account) async {
    if (account.id == null || _isLoading) return;

    _setLoading(true);
    _error = null;

    try {
      final updatedAccount = await _apiService.updateCurrentAccount(account.id!, account);
      final index = _accounts.indexWhere((a) => a.id == account.id);
      if (index != -1) {
        _accounts[index] = updatedAccount;
        _applyFilter();
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners(); // Separate notify call
    }
  }

  Future<void> deleteAccount(int accountId) async {
    if (_isLoading) return;
    
    _setLoading(true);
    _error = null;

    try {
      await _apiService.deleteCurrentAccount(accountId);
      _accounts.removeWhere((a) => a.id == accountId);
      _applyFilter();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners(); // Separate notify call
    }
  }

  Future<Map<String, dynamic>> getAccountBalance(int accountId) async {
    try {
      return await _apiService.getCurrentAccountBalance(accountId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> loadSummary() async {
    try {
      _summary = await _apiService.getCurrentAccountsSummary();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void filterAccounts(String query, {AccountType? accountType, bool? isActive}) {
    _filteredAccounts = _accounts.where((account) {
      bool matchesQuery = true;
      bool matchesType = true;
      bool matchesStatus = true;

      if (query.isNotEmpty) {
        matchesQuery = account.name.toLowerCase().contains(query.toLowerCase()) ||
                      (account.taxNumber?.toLowerCase().contains(query.toLowerCase()) ?? false) ||
                      (account.email?.toLowerCase().contains(query.toLowerCase()) ?? false) ||
                      (account.phone?.toLowerCase().contains(query.toLowerCase()) ?? false);
      }

      if (accountType != null) {
        matchesType = account.accountType == accountType;
      }

      if (isActive != null) {
        matchesStatus = account.isActive == isActive;
      }

      return matchesQuery && matchesType && matchesStatus;
    }).toList();

    notifyListeners();
  }

  void clearFilter() {
    _filteredAccounts = List.from(_accounts);
    notifyListeners();
  }

  void sortBy(String field, {bool ascending = true}) {
    switch (field) {
      case 'name':
        _filteredAccounts.sort((a, b) => ascending 
            ? a.name.compareTo(b.name) 
            : b.name.compareTo(a.name));
        break;
      case 'balance':
        _filteredAccounts.sort((a, b) => ascending 
            ? a.balance.compareTo(b.balance) 
            : b.balance.compareTo(a.balance));
        break;
      case 'created_at':
        _filteredAccounts.sort((a, b) {
          if (a.createdAt == null && b.createdAt == null) return 0;
          if (a.createdAt == null) return 1;
          if (b.createdAt == null) return -1;
          return ascending 
              ? a.createdAt!.compareTo(b.createdAt!) 
              : b.createdAt!.compareTo(a.createdAt!);
        });
        break;
    }
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
  }

  void _applyFilter() {
    // Keep current filter applied after data changes
    final currentFilter = _filteredAccounts.length < _accounts.length ? 
        _filteredAccounts.map((a) => a.id).toSet() : null;
    
    if (currentFilter != null) {
      _filteredAccounts = _accounts.where((a) => currentFilter.contains(a.id)).toList();
    } else {
      _filteredAccounts = List.from(_accounts);
    }
  }

  CurrentAccount? getAccountById(int id) {
    try {
      return _accounts.firstWhere((account) => account.id == id);
    } catch (e) {
      return null;
    }
  }

  List<CurrentAccount> getAccountsByType(AccountType type) {
    return _accounts.where((account) => account.accountType == type).toList();
  }

  List<CurrentAccount> getActiveAccounts() {
    return _accounts.where((account) => account.isActive).toList();
  }

  List<CurrentAccount> getDebtAccounts() {
    return _accounts.where((account) => account.balance > 0).toList();
  }

  List<CurrentAccount> getCreditAccounts() {
    return _accounts.where((account) => account.balance < 0).toList();
  }
}
