import 'package:flutter/material.dart';
import '../models/debt.dart';
import '../services/api_service.dart';

class DebtProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Debt> _debts = [];
  List<Debt> _filteredDebts = [];
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _summary;

  List<Debt> get debts => _debts;
  List<Debt> get filteredDebts => _filteredDebts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic>? get summary => _summary;

  Future<void> loadDebts() async {
    if (_isLoading) return; // Prevent multiple calls
    
    _setLoading(true);
    _error = null;

    try {
      final debts = await _apiService.getDebts();
      _debts = debts;
      _filteredDebts = debts;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createDebt(Debt debt) async {
    if (_isLoading) return;
    
    _setLoading(true);
    _error = null;

    try {
      final newDebt = await _apiService.createDebt(debt);
      _debts.add(newDebt);
      _applyFilter();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateDebt(Debt debt) async {
    if (debt.id == null || _isLoading) return;

    _setLoading(true);
    _error = null;

    try {
      final updatedDebt = await _apiService.updateDebt(debt.id!, debt);
      final index = _debts.indexWhere((d) => d.id == debt.id);
      if (index != -1) {
        _debts[index] = updatedDebt;
        _applyFilter();
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteDebt(int debtId) async {
    if (_isLoading) return;
    
    _setLoading(true);
    _error = null;

    try {
      await _apiService.deleteDebt(debtId);
      _debts.removeWhere((d) => d.id == debtId);
      _applyFilter();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addDebtPayment(int debtId, DebtPayment payment) async {
    if (_isLoading) return;
    
    _setLoading(true);
    _error = null;

    try {
      await _apiService.addDebtPayment(debtId, payment);
      // Reload debts to get updated amounts
      await loadDebts();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSummary() async {
    try {
      _summary = await _apiService.getDebtsSummary();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void filterDebts(String query, {DebtStatus? status, int? currentAccountId}) {
    _filteredDebts = _debts.where((debt) {
      bool matchesQuery = true;
      bool matchesStatus = true;
      bool matchesAccount = true;

      if (query.isNotEmpty) {
        matchesQuery = debt.currentAccountName.toLowerCase().contains(query.toLowerCase()) ||
                      debt.description.toLowerCase().contains(query.toLowerCase()) ||
                      (debt.referenceNumber?.toLowerCase().contains(query.toLowerCase()) ?? false);
      }

      if (status != null) {
        matchesStatus = debt.status == status;
      }

      if (currentAccountId != null) {
        matchesAccount = debt.currentAccountId == currentAccountId;
      }

      return matchesQuery && matchesStatus && matchesAccount;
    }).toList();

    notifyListeners();
  }

  void clearFilter() {
    _filteredDebts = List.from(_debts);
    notifyListeners();
  }

  void sortBy(String field, {bool ascending = true}) {
    switch (field) {
      case 'currentAccountName':
        _filteredDebts.sort((a, b) => ascending 
            ? a.currentAccountName.compareTo(b.currentAccountName) 
            : b.currentAccountName.compareTo(a.currentAccountName));
        break;
      case 'amount':
        _filteredDebts.sort((a, b) => ascending 
            ? a.amount.compareTo(b.amount) 
            : b.amount.compareTo(a.amount));
        break;
      case 'remainingAmount':
        _filteredDebts.sort((a, b) => ascending 
            ? a.remainingAmount.compareTo(b.remainingAmount) 
            : b.remainingAmount.compareTo(a.remainingAmount));
        break;
      case 'dueDate':
        _filteredDebts.sort((a, b) {
          if (ascending) {
            return a.dueDate.compareTo(b.dueDate);
          } else {
            return b.dueDate.compareTo(a.dueDate);
          }
        });
        break;
      case 'status':
        _filteredDebts.sort((a, b) => ascending 
            ? a.status.name.compareTo(b.status.name) 
            : b.status.name.compareTo(a.status.name));
        break;
      case 'createdAt':
        _filteredDebts.sort((a, b) {
          if (ascending) {
            return a.createdAt.compareTo(b.createdAt);
          } else {
            return b.createdAt.compareTo(a.createdAt);
          }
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
    final currentFilter = _filteredDebts.length < _debts.length ? 
        _filteredDebts.map((d) => d.id).toSet() : null;
    
    if (currentFilter != null) {
      _filteredDebts = _debts.where((d) => currentFilter.contains(d.id)).toList();
    } else {
      _filteredDebts = List.from(_debts);
    }
  }

  Debt? getDebtById(int id) {
    try {
      return _debts.firstWhere((debt) => debt.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Debt> getDebtsByStatus(DebtStatus status) {
    return _debts.where((debt) => debt.status == status).toList();
  }

  List<Debt> getOverdueDebts() {
    return _debts.where((debt) => debt.isOverdue).toList();
  }

  List<Debt> getUpcomingDebts({int days = 7}) {
    final now = DateTime.now();
    final futureDate = now.add(Duration(days: days));
    
    return _debts.where((debt) {
      return debt.dueDate.isAfter(now) && 
             debt.dueDate.isBefore(futureDate) && 
             debt.status != DebtStatus.paid;
    }).toList();
  }

  double getTotalDebtAmount() {
    return _debts.fold(0.0, (sum, debt) => sum + debt.amount);
  }

  double getTotalPaidAmount() {
    return _debts.fold(0.0, (sum, debt) => sum + debt.paidAmount);
  }

  double getTotalRemainingAmount() {
    return _debts.fold(0.0, (sum, debt) => sum + debt.remainingAmount);
  }

  double getOverdueAmount() {
    return getOverdueDebts().fold(0.0, (sum, debt) => sum + debt.remainingAmount);
  }
}