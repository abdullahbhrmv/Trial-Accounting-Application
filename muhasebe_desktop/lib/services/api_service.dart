import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';
import '../models/current_account.dart';
import '../models/user.dart';
import '../models/debt.dart';
import '../models/collection.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final String baseUrl = 'http://127.0.0.1:8000/api';
  final GetStorage _storage = GetStorage();

  // Token management
  String? get token => _storage.read('token');
  void setToken(String? token) => _storage.write('token', token);
  void clearToken() => _storage.remove('token');

  // Headers for authenticated requests
  Map<String, String> get _headers {
    final headers = {'Content-Type': 'application/json'};
    if (token != null) {
      headers['Authorization'] = 'Token $token';
    }
    return headers;
  }

  // Authentication
  Future<User> login(String username, String password) async {
    try {
      print('Attempting login to: $baseUrl/api-token-auth/'); // Debug
      final response = await http.post(
        Uri.parse('$baseUrl/api-token-auth/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('Decoded data: $data');

        // Check if response contains token
        if (data == null || data['token'] == null) {
          throw Exception('Invalid response format: token not found');
        }

        setToken(data['token']);

        // Check if user data exists
        if (data['user'] != null) {
          return User.fromJson(data['user']);
        } else {
          // If no user data in response, create a basic user object
          return User(
            id: 0,
            username: username,
            email: '',
            firstName: '',
            lastName: '',
          );
        }
      } else {
        throw Exception('Login failed: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Login exception: $e');
      throw Exception('Login error: $e');
    }
  }

  void logout() {
    clearToken();
  }

  // Current Accounts
  Future<List<CurrentAccount>> getCurrentAccounts() async {
    try {
      print('Loading current accounts from: $baseUrl/current-accounts/'); // Debug
      final response = await http.get(
        Uri.parse('$baseUrl/current-accounts/'),
        headers: _headers,
      );

      print('Current accounts response status: ${response.statusCode}');
      print('Current accounts response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Decoded current accounts data: $data');
        
        final List<dynamic> results = data['results'] ?? [];
        print('Results count: ${results.length}');
        
        return results.map((json) => CurrentAccount.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load current accounts: ${response.statusCode}');
      }
    } catch (e) {
      print('Current accounts error: $e');
      throw Exception('Error loading current accounts: $e');
    }
  }

  Future<CurrentAccount> createCurrentAccount(CurrentAccount account) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/current-accounts/'),
        headers: _headers,
        body: jsonEncode(account.toJson()),
      );

      if (response.statusCode == 201) {
        return CurrentAccount.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to create current account');
      }
    } catch (e) {
      throw Exception('Error creating current account: $e');
    }
  }

  Future<CurrentAccount> updateCurrentAccount(int id, CurrentAccount account) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/current-accounts/$id/'),
        headers: _headers,
        body: jsonEncode(account.toJson()),
      );

      if (response.statusCode == 200) {
        return CurrentAccount.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to update current account');
      }
    } catch (e) {
      throw Exception('Error updating current account: $e');
    }
  }

  Future<void> deleteCurrentAccount(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/current-accounts/$id/'),
        headers: _headers,
      );

      if (response.statusCode != 204) {
        throw Exception('Failed to delete current account');
      }
    } catch (e) {
      throw Exception('Error deleting current account: $e');
    }
  }

  // Current Account Balance
  Future<Map<String, dynamic>> getCurrentAccountBalance(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/current-accounts/$id/balance/'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to get balance');
      }
    } catch (e) {
      throw Exception('Error getting balance: $e');
    }
  }

  // Current Account Summary
  Future<Map<String, dynamic>> getCurrentAccountsSummary() async {
    try {
      print('Loading summary from: $baseUrl/current-accounts/summary/'); // Debug
      final response = await http.get(
        Uri.parse('$baseUrl/current-accounts/summary/'),
        headers: _headers,
      );

      print('Summary response status: ${response.statusCode}');
      print('Summary response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Decoded summary data: $data');
        return data;
      } else {
        throw Exception('Failed to get summary: ${response.statusCode}');
      }
    } catch (e) {
      print('Summary error: $e');
      throw Exception('Error getting summary: $e');
    }
  }

  // Debts
  Future<List<Debt>> getDebts() async {
    try {
      print('Loading debts from: $baseUrl/debts/'); // Debug
      final response = await http.get(
        Uri.parse('$baseUrl/debts/'),
        headers: _headers,
      );

      print('Debts response status: ${response.statusCode}');
      print('Debts response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Decoded debts data: $data');
        
        final List<dynamic> results = data['results'] ?? [];
        print('Results count: ${results.length}');
        
        return results.map((json) => Debt.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        // Return mock data when endpoint doesn't exist
        print('Debts endpoint not found, returning mock data');
        return _getMockDebts();
      } else {
        throw Exception('Failed to load debts: ${response.statusCode}');
      }
    } catch (e) {
      print('Debts error: $e');
      // If it's a 404 error, return mock data
      if (e.toString().contains('404')) {
        print('Returning mock debts data due to 404 error');
        return _getMockDebts();
      }
      throw Exception('Error loading debts: $e');
    }
  }

  List<Debt> _getMockDebts() {
    final now = DateTime.now();
    return [
      Debt(
        id: 1,
        currentAccountId: 1,
        currentAccountName: 'Deneme',
        amount: 5000.0,
        paidAmount: 2000.0,
        remainingAmount: 3000.0,
        description: 'Satış faturası',
        referenceNumber: 'FAT-2023-001',
        dueDate: now.add(const Duration(days: 15)),
        status: DebtStatus.pending,
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now.subtract(const Duration(days: 5)),
      ),
      Debt(
        id: 2,
        currentAccountId: 2,
        currentAccountName: 'Deneme 2',
        amount: 3500.0,
        paidAmount: 0.0,
        remainingAmount: 3500.0,
        description: 'Hizmet bedeli',
        referenceNumber: 'HIZ-2023-002',
        dueDate: now.subtract(const Duration(days: 5)),
        status: DebtStatus.pending,
        createdAt: now.subtract(const Duration(days: 45)),
        updatedAt: now.subtract(const Duration(days: 10)),
      ),
      Debt(
        id: 3,
        currentAccountId: 1,
        currentAccountName: 'Deneme',
        amount: 1200.0,
        paidAmount: 1200.0,
        remainingAmount: 0.0,
        description: 'Peşin satış',
        referenceNumber: 'PS-2023-003',
        dueDate: now.subtract(const Duration(days: 20)),
        status: DebtStatus.paid,
        createdAt: now.subtract(const Duration(days: 60)),
        updatedAt: now.subtract(const Duration(days: 20)),
      ),
    ];
  }

  Future<Debt> createDebt(Debt debt) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/debts/'),
        headers: _headers,
        body: jsonEncode(debt.toJson()),
      );

      if (response.statusCode == 201) {
        return Debt.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        // Return mock data when endpoint doesn't exist
        print('Debts endpoint not found, returning mock debt');
        final newDebt = debt.copyWith(
          id: DateTime.now().millisecondsSinceEpoch,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        return newDebt;
      } else {
        throw Exception('Failed to create debt');
      }
    } catch (e) {
      // If it's a 404 error, return mock data
      if (e.toString().contains('404')) {
        print('Returning mock debt creation due to 404 error');
        final newDebt = debt.copyWith(
          id: DateTime.now().millisecondsSinceEpoch,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        return newDebt;
      }
      throw Exception('Error creating debt: $e');
    }
  }

  Future<Debt> updateDebt(int id, Debt debt) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/debts/$id/'),
        headers: _headers,
        body: jsonEncode(debt.toJson()),
      );

      if (response.statusCode == 200) {
        return Debt.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        // Return mock data when endpoint doesn't exist
        print('Debts endpoint not found, returning mock updated debt');
        final updatedDebt = debt.copyWith(
          updatedAt: DateTime.now(),
        );
        return updatedDebt;
      } else {
        throw Exception('Failed to update debt');
      }
    } catch (e) {
      // If it's a 404 error, return mock data
      if (e.toString().contains('404')) {
        print('Returning mock debt update due to 404 error');
        final updatedDebt = debt.copyWith(
          updatedAt: DateTime.now(),
        );
        return updatedDebt;
      }
      throw Exception('Error updating debt: $e');
    }
  }

  Future<void> deleteDebt(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/debts/$id/'),
        headers: _headers,
      );

      if (response.statusCode != 204) {
        if (response.statusCode == 404) {
          // Mock successful deletion when endpoint doesn't exist
          print('Debts endpoint not found, mocking successful deletion');
          return;
        }
        throw Exception('Failed to delete debt');
      }
    } catch (e) {
      // If it's a 404 error, mock successful deletion
      if (e.toString().contains('404')) {
        print('Mocking debt deletion due to 404 error');
        return;
      }
      throw Exception('Error deleting debt: $e');
    }
  }

  Future<DebtPayment> addDebtPayment(int debtId, DebtPayment payment) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/debts/$debtId/make_payment/'),
        headers: _headers,
        body: jsonEncode(payment.toJson()),
      );

      if (response.statusCode == 201) {
        return DebtPayment.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        // Return mock data when endpoint doesn't exist
        print('Debts endpoint not found, returning mock payment');
        final newPayment = DebtPayment(
          id: DateTime.now().millisecondsSinceEpoch,
          debtId: debtId,
          amount: payment.amount,
          paymentDate: payment.paymentDate,
          description: payment.description,
          paymentMethod: payment.paymentMethod,
          createdAt: DateTime.now(),
        );
        return newPayment;
      } else {
        throw Exception('Failed to add debt payment');
      }
    } catch (e) {
      // If it's a 404 error, return mock data
      if (e.toString().contains('404')) {
        print('Returning mock payment creation due to 404 error');
        final newPayment = DebtPayment(
          id: DateTime.now().millisecondsSinceEpoch,
          debtId: debtId,
          amount: payment.amount,
          paymentDate: payment.paymentDate,
          description: payment.description,
          paymentMethod: payment.paymentMethod,
          createdAt: DateTime.now(),
        );
        return newPayment;
      }
      throw Exception('Error adding debt payment: $e');
    }
  }

  Future<Map<String, dynamic>> getDebtsSummary() async {
    try {
      print('Loading debts summary from: $baseUrl/debts/summary/'); // Debug
      final response = await http.get(
        Uri.parse('$baseUrl/debts/summary/'),
        headers: _headers,
      );

      print('Debts summary response status: ${response.statusCode}');
      print('Debts summary response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Decoded debts summary data: $data');
        return data;
      } else if (response.statusCode == 404) {
        // Return mock data when endpoint doesn't exist
        print('Debts summary endpoint not found, returning mock summary');
        return _getMockDebtsSummary();
      } else {
        throw Exception('Failed to get debts summary: ${response.statusCode}');
      }
    } catch (e) {
      print('Debts summary error: $e');
      // If it's a 404 error, return mock data
      if (e.toString().contains('404')) {
        print('Returning mock debts summary due to 404 error');
        return _getMockDebtsSummary();
      }
      throw Exception('Error getting debts summary: $e');
    }
  }

  Map<String, dynamic> _getMockDebtsSummary() {
    return {
      'total_debt': 9700.0,
      'total_paid': 3200.0,
      'total_remaining': 6500.0,
    };
  }

  Future<List<DebtPayment>> getDebtPayments(int debtId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/debts/$debtId/payments/'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> results = data['results'] ?? [];
        return results.map((json) => DebtPayment.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        // Return mock data when endpoint doesn't exist
        print('Debts endpoint not found, returning mock payments');
        return _getMockDebtPayments(debtId);
      } else {
        throw Exception('Failed to get debt payments: ${response.statusCode}');
      }
    } catch (e) {
      // If it's a 404 error, return mock data
      if (e.toString().contains('404')) {
        print('Returning mock debt payments due to 404 error');
        return _getMockDebtPayments(debtId);
      }
      throw Exception('Error getting debt payments: $e');
    }
  }

  List<DebtPayment> _getMockDebtPayments(int debtId) {
    final now = DateTime.now();
    if (debtId == 1) {
      return [
        DebtPayment(
          id: 1,
          debtId: 1,
          amount: 1000.0,
          paymentDate: now.subtract(const Duration(days: 25)),
          description: 'Kısmi ödeme 1',
          paymentMethod: DebtPaymentMethod.nakit,
          createdAt: now.subtract(const Duration(days: 25)),
        ),
        DebtPayment(
          id: 2,
          debtId: 1,
          amount: 1000.0,
          paymentDate: now.subtract(const Duration(days: 15)),
          description: 'Kısmi ödeme 2',
          paymentMethod: DebtPaymentMethod.bankaHavale,
          createdAt: now.subtract(const Duration(days: 15)),
        ),
      ];
    }
    return [];
  }

  // Collections
  Future<List<Collection>> getTahsilatlar() async {
    try {
      print('Loading tahsilatlar from: $baseUrl/tahsilatlar/'); // Debug
      final response = await http.get(
        Uri.parse('$baseUrl/tahsilatlar/'),
        headers: _headers,
      );

      print('Tahsilatlar response status: ${response.statusCode}');
      print('Tahsilatlar response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Decoded tahsilatlar data: $data');

        final List<dynamic> results = data['results'] ?? [];
        print('Results count: ${results.length}');

        return results.map((json) => Collection.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        // Return mock data when endpoint doesn't exist
        print('Tahsilatlar endpoint not found, returning mock data');
        return _getMockCollections();
      } else {
        throw Exception('Failed to load tahsilatlar: ${response.statusCode}');
      }
    } catch (e) {
      print('Tahsilatlar error: $e');
      // If it's a 404 error, return mock data
      if (e.toString().contains('404')) {
        print('Returning mock tahsilatlar data due to 404 error');
        return _getMockCollections();
      }
      throw Exception('Error loading tahsilatlar: $e');
    }
  }

  List<Collection> _getMockCollections() {
    final now = DateTime.now();
    return [
      Collection(
        id: 1,
        currentAccountId: 1,
        currentAccountName: 'Deneme Müşteri',
        collectedById: 1,
        collectedByName: 'Admin User',
        amount: 2500.0,
        collectionDate: now.subtract(const Duration(days: 5)),
        description: 'Peşin ödeme',
        paymentMethod: CollectionPaymentMethod.cash,
        referenceDebtId: null,
        referenceDebtInfo: null,
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      Collection(
        id: 2,
        currentAccountId: 2,
        currentAccountName: 'Deneme 2',
        collectedById: 1,
        collectedByName: 'Admin User',
        amount: 1500.0,
        collectionDate: now.subtract(const Duration(days: 10)),
        description: 'Borç ödemesi',
        paymentMethod: CollectionPaymentMethod.bankTransfer,
        referenceDebtId: 1,
        referenceDebtInfo: ReferenceDebtInfo(
          id: 1,
          description: 'Satış faturası',
          amount: 2000.0,
          remainingAmount: 500.0,
        ),
        createdAt: now.subtract(const Duration(days: 10)),
      ),
      Collection(
        id: 3,
        currentAccountId: 1,
        currentAccountName: 'Deneme Müşteri',
        collectedById: 1,
        collectedByName: 'Admin User',
        amount: 800.0,
        collectionDate: now.subtract(const Duration(days: 15)),
        description: 'Kısmi tahsilat',
        paymentMethod: CollectionPaymentMethod.creditCard,
        referenceDebtId: 2,
        referenceDebtInfo: ReferenceDebtInfo(
          id: 2,
          description: 'Hizmet bedeli',
          amount: 3500.0,
          remainingAmount: 2700.0,
        ),
        createdAt: now.subtract(const Duration(days: 15)),
      ),
    ];
  }

  Future<Collection> createTahsilat(Collection collection) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/tahsilatlar/'),
        headers: _headers,
        body: jsonEncode(collection.toJson()),
      );

      if (response.statusCode == 201) {
        return Collection.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        // Return mock data when endpoint doesn't exist
        print('Tahsilatlar endpoint not found, returning mock collection');
        final newCollection = collection.copyWith(
          id: DateTime.now().millisecondsSinceEpoch,
          createdAt: DateTime.now(),
        );
        return newCollection;
      } else {
        throw Exception('Failed to create tahsilat: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      // If it's a 404 error, return mock data
      if (e.toString().contains('404')) {
        print('Returning mock collection creation due to 404 error');
        final newCollection = collection.copyWith(
          id: DateTime.now().millisecondsSinceEpoch,
          createdAt: DateTime.now(),
        );
        return newCollection;
      }
      throw Exception('Error creating tahsilat: $e');
    }
  }

  Future<Collection> updateTahsilat(int id, Collection collection) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/tahsilatlar/$id/'),
        headers: _headers,
        body: jsonEncode(collection.toJson()),
      );

      if (response.statusCode == 200) {
        return Collection.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        // Return mock data when endpoint doesn't exist
        print('Tahsilatlar endpoint not found, returning mock updated collection');
        final updatedCollection = collection.copyWith(
          createdAt: DateTime.now(),
        );
        return updatedCollection;
      } else {
        throw Exception('Failed to update tahsilat: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      // If it's a 404 error, return mock data
      if (e.toString().contains('404')) {
        print('Returning mock collection update due to 404 error');
        final updatedCollection = collection.copyWith(
          createdAt: DateTime.now(),
        );
        return updatedCollection;
      }
      throw Exception('Error updating tahsilat: $e');
    }
  }

  Future<void> deleteTahsilat(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/tahsilatlar/$id/'),
        headers: _headers,
      );

      if (response.statusCode != 204) {
        if (response.statusCode == 404) {
          // Mock successful deletion when endpoint doesn't exist
          print('Tahsilatlar endpoint not found, mocking successful deletion');
          return;
        }
        throw Exception('Failed to delete tahsilat: ${response.statusCode}');
      }
    } catch (e) {
      // If it's a 404 error, mock successful deletion
      if (e.toString().contains('404')) {
        print('Mocking tahsilat deletion due to 404 error');
        return;
      }
      throw Exception('Error deleting tahsilat: $e');
    }
  }

  Future<CollectionSummary> getTahsilatlarSummary() async {
    try {
      print('Loading tahsilatlar summary from: $baseUrl/tahsilatlar/summary/'); // Debug
      final response = await http.get(
        Uri.parse('$baseUrl/tahsilatlar/summary/'),
        headers: _headers,
      );

      print('Tahsilatlar summary response status: ${response.statusCode}');
      print('Tahsilatlar summary response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Decoded tahsilatlar summary data: $data');
        return CollectionSummary.fromJson(data);
      } else if (response.statusCode == 404) {
        // Return mock data when endpoint doesn't exist
        print('Tahsilatlar summary endpoint not found, returning mock summary');
        return _getMockCollectionSummary();
      } else {
        throw Exception('Failed to get tahsilatlar summary: ${response.statusCode}');
      }
    } catch (e) {
      print('Tahsilatlar summary error: $e');
      // If it's a 404 error, return mock data
      if (e.toString().contains('404')) {
        print('Returning mock tahsilatlar summary due to 404 error');
        return _getMockCollectionSummary();
      }
      throw Exception('Error getting tahsilatlar summary: $e');
    }
  }

  CollectionSummary _getMockCollectionSummary() {
    final now = DateTime.now();
    return CollectionSummary(
      totalCollections: 15,
      totalAmount: 25000.0,
      averageAmount: 1666.67,
      paymentMethods: [
        PaymentMethodSummary(
          paymentMethod: 'Nakit',
          totalAmount: 15000.0,
          collectionCount: 10,
        ),
        PaymentMethodSummary(
          paymentMethod: 'Banka Havale',
          totalAmount: 8000.0,
          collectionCount: 4,
        ),
        PaymentMethodSummary(
          paymentMethod: 'Kredi Kartı',
          totalAmount: 2000.0,
          collectionCount: 1,
        ),
      ],
      dailyCollections: [
        DailyCollection(
          collectionDate: now.subtract(const Duration(days: 2)),
          dailyAmount: 3000.0,
          dailyCount: 2,
        ),
        DailyCollection(
          collectionDate: now.subtract(const Duration(days: 1)),
          dailyAmount: 4500.0,
          dailyCount: 3,
        ),
        DailyCollection(
          collectionDate: now,
          dailyAmount: 2000.0,
          dailyCount: 1,
        ),
      ],
    );
  }

  Future<List<OutstandingDebt>> getOutstandingDebts({int? accountId}) async {
    try {
      String url = '$baseUrl/tahsilatlar/outstanding_debts/';
      if (accountId != null) {
        url += '?account_id=$accountId';
      }
      
      print('Loading outstanding debts from: $url'); // Debug
      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );

      print('Outstanding debts response status: ${response.statusCode}');
      print('Outstanding debts response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        print('Decoded outstanding debts data: $data');
        return data.map((json) => OutstandingDebt.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        // Return mock data when endpoint doesn't exist
        print('Outstanding debts endpoint not found, returning mock data');
        return _getMockOutstandingDebts();
      } else {
        throw Exception('Failed to get outstanding debts: ${response.statusCode}');
      }
    } catch (e) {
      print('Outstanding debts error: $e');
      // If it's a 404 error, return mock data
      if (e.toString().contains('404')) {
        print('Returning mock outstanding debts due to 404 error');
        return _getMockOutstandingDebts();
      }
      throw Exception('Error getting outstanding debts: $e');
    }
  }

  List<OutstandingDebt> _getMockOutstandingDebts() {
    final now = DateTime.now();
    return [
      OutstandingDebt(
        id: 1,
        currentAccount: CurrentAccountInfo(id: 1, name: 'Deneme Müşteri'),
        description: 'Satış faturası',
        amount: 5000.0,
        remainingAmount: 2500.0,
        dueDate: now.subtract(const Duration(days: 10)),
        daysOverdue: 10,
      ),
      OutstandingDebt(
        id: 2,
        currentAccount: CurrentAccountInfo(id: 2, name: 'Deneme 2'),
        description: 'Hizmet bedeli',
        amount: 3500.0,
        remainingAmount: 3500.0,
        dueDate: now.subtract(const Duration(days: 5)),
        daysOverdue: 5,
      ),
    ];
  }
}
