import 'package:flutter/material.dart';
import '../models/collection.dart';
import '../services/api_service.dart';

class CollectionProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Collection> _collections = [];
  List<Collection> _filteredCollections = [];
  bool _isLoading = false;
  String? _error;
  CollectionSummary? _summary;
  List<OutstandingDebt> _outstandingDebts = [];

  List<Collection> get collections => _collections;
  List<Collection> get filteredCollections => _filteredCollections;
  bool get isLoading => _isLoading;
  String? get error => _error;
  CollectionSummary? get summary => _summary;
  List<OutstandingDebt> get outstandingDebts => _outstandingDebts;

  Future<void> loadCollections() async {
    if (_isLoading) return; // Prevent multiple calls

    _setLoading(true);
    _error = null;

    try {
      final collections = await _apiService.getTahsilatlar();
      _collections = collections;
      _filteredCollections = collections;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createCollection(Collection collection) async {
    if (_isLoading) return;

    _setLoading(true);
    _error = null;

    try {
      final newCollection = await _apiService.createTahsilat(collection);
      _collections.add(newCollection);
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

  Future<void> updateCollection(Collection collection) async {
    if (collection.id == null || _isLoading) return;

    _setLoading(true);
    _error = null;

    try {
      final updatedCollection = await _apiService.updateTahsilat(collection.id!, collection);
      final index = _collections.indexWhere((t) => t.id == collection.id);
      if (index != -1) {
        _collections[index] = updatedCollection;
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

  Future<void> deleteCollection(int collectionId) async {
    if (_isLoading) return;

    _setLoading(true);
    _error = null;

    try {
      await _apiService.deleteTahsilat(collectionId);
      _collections.removeWhere((t) => t.id == collectionId);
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

  Future<void> loadSummary() async {
    try {
      _summary = await _apiService.getTahsilatlarSummary();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadOutstandingDebts({int? accountId}) async {
    try {
      _outstandingDebts = await _apiService.getOutstandingDebts(accountId: accountId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void filterCollections(String query, {int? accountId, CollectionPaymentMethod? paymentMethod}) {
    _filteredCollections = _collections.where((collection) {
      bool matchesQuery = true;
      bool matchesAccount = true;
      bool matchesPaymentMethod = true;

      if (query.isNotEmpty) {
        matchesQuery = collection.currentAccountName.toLowerCase().contains(query.toLowerCase()) ||
                      collection.description.toLowerCase().contains(query.toLowerCase()) ||
                      (collection.collectedByName?.toLowerCase().contains(query.toLowerCase()) ?? false);
      }

      if (accountId != null) {
        matchesAccount = collection.currentAccountId == accountId;
      }

      if (paymentMethod != null) {
        matchesPaymentMethod = collection.paymentMethod == paymentMethod;
      }

      return matchesQuery && matchesAccount && matchesPaymentMethod;
    }).toList();

    notifyListeners();
  }

  void filterByDateRange(DateTime startDate, DateTime endDate) {
    _filteredCollections = _collections.where((collection) {
      return collection.collectionDate.isAfter(startDate.subtract(const Duration(days: 1))) &&
             collection.collectionDate.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();

    notifyListeners();
  }

  void clearFilter() {
    _filteredCollections = List.from(_collections);
    notifyListeners();
  }

  void sortBy(String field, {bool ascending = true}) {
    switch (field) {
      case 'currentAccountName':
        _filteredCollections.sort((a, b) => ascending
            ? a.currentAccountName.compareTo(b.currentAccountName)
            : b.currentAccountName.compareTo(a.currentAccountName));
        break;
      case 'amount':
        _filteredCollections.sort((a, b) => ascending
            ? a.amount.compareTo(b.amount)
            : b.amount.compareTo(a.amount));
        break;
      case 'collectionDate':
        _filteredCollections.sort((a, b) {
          if (ascending) {
            return a.collectionDate.compareTo(b.collectionDate);
          } else {
            return b.collectionDate.compareTo(a.collectionDate);
          }
        });
        break;
      case 'paymentMethod':
        _filteredCollections.sort((a, b) => ascending
            ? a.paymentMethod.name.compareTo(b.paymentMethod.name)
            : b.paymentMethod.name.compareTo(a.paymentMethod.name));
        break;
      case 'createdAt':
        _filteredCollections.sort((a, b) {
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
    final currentFilter = _filteredCollections.length < _collections.length ?
        _filteredCollections.map((t) => t.id).toSet() : null;

    if (currentFilter != null) {
      _filteredCollections = _collections.where((t) => currentFilter.contains(t.id)).toList();
    } else {
      _filteredCollections = List.from(_collections);
    }
  }

  Collection? getCollectionById(int id) {
    try {
      return _collections.firstWhere((collection) => collection.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Collection> getCollectionsByAccount(int accountId) {
    return _collections.where((t) => t.currentAccountId == accountId).toList();
  }

  List<Collection> getCollectionsByPaymentMethod(CollectionPaymentMethod method) {
    return _collections.where((t) => t.paymentMethod == method).toList();
  }

  double getTotalCollectedAmount() {
    return _collections.fold(0.0, (sum, collection) => sum + collection.amount);
  }

  double getTotalCollectedAmountToday() {
    final today = DateTime.now();
    final todayCollections = _collections.where((t) =>
      t.collectionDate.day == today.day &&
      t.collectionDate.month == today.month &&
      t.collectionDate.year == today.year
    ).toList();
    return todayCollections.fold(0.0, (sum, collection) => sum + collection.amount);
  }

  double getTotalCollectedAmountThisMonth() {
    final now = DateTime.now();
    final monthCollections = _collections.where((t) =>
      t.collectionDate.month == now.month &&
      t.collectionDate.year == now.year
    ).toList();
    return monthCollections.fold(0.0, (sum, collection) => sum + collection.amount);
  }

  List<Collection> getRecentCollections({int days = 7}) {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    return _collections
        .where((t) => t.collectionDate.isAfter(cutoffDate))
        .toList()
      ..sort((a, b) => b.collectionDate.compareTo(a.collectionDate));
  }
}
