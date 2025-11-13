// controllers/voucher_controller.dart
import 'dart:convert';
import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../Model/accountMaster_models.dart';
import '../Services/http_data_service.dart';

class VoucherController extends GetxController {
  final HttpDataServices httpService = Get.find<HttpDataServices>();

  // Observable lists for each voucher type
  final voucherPayments = [].obs;
  final voucherPaymentsByCheque = [].obs;
  final voucherReceipts = [].obs;
  final voucherReceiptsByCheque = [].obs;

  // Account master data
  final accountMasterList = <AccountMaster_Model>[].obs;
  final accountNameMap = <int, String>{}.obs;

  // Pagination variables
  final currentPage = 1.obs;
  final itemsPerPage = 10.obs;
  final isLoading = false.obs;
  final error = ''.obs;
  final isDataLoaded = false.obs;
  final isRefreshing = false.obs;
  final filteredDate = Rx<DateTime?>(null);
  final searchQuery = ''.obs;

  // Current active tab
  final activeTab = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _loadCachedData();
  }


// Getter for filtered data
  List<dynamic> get filteredData {
    List<dynamic> allData = getCurrentData();

    // Apply date filter
    if (filteredDate.value != null) {
      allData = allData.where((item) {
        final voucherDate = _getVoucherDateFromItem(item);
        if (voucherDate == null) return false;

        return _isSameDay(voucherDate, filteredDate.value!);
      }).toList();
    }

    // Apply search query filter
    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      allData = allData.where((item) {
        final voucherNo = _getVoucherNumberFromItem(item).toLowerCase();
        final manualNo = _getManualNumberFromItem(item).toLowerCase();

        return voucherNo.contains(query) || manualNo.contains(query);
      }).toList();
    }

    return allData;
  }

 DateTime? _getVoucherDateFromItem(dynamic item) {
  try {
    final dateString = _getRawVoucherDate(item).toString();
    if (dateString.isEmpty || dateString == 'null') return null;

    // Debug log to see what date string we're working with
    log('Raw date string: $dateString');

    // Try parsing as DateTime first (for ISO format)
    final parsedDateTime = DateTime.tryParse(dateString);
    if (parsedDateTime != null) {
      return parsedDateTime;
    }

    // Try various date formats commonly found in databases
    // Format: "Mon, 28 Ap" or similar
    if (dateString.contains(',')) {
      try {
        // Extract day, month from format like "Mon, 28 Ap"
        final parts = dateString.split(' ');
        if (parts.length >= 3) {
          final day = int.tryParse(parts[1].replaceAll(',', '')) ?? 1;
          final monthAbbrev = parts[2];
          final month = _getMonthNumberFromAbbreviation(monthAbbrev);
          
          if (month != null) {
            // Use current year as fallback
            return DateTime(DateTime.now().year, month, day);
          }
        }
      } catch (e) {
        log('Failed to parse custom date format: $e');
      }
    }

    // Try MM/DD/YYYY or DD/MM/YYYY format
    if (dateString.contains('/')) {
      final parts = dateString.split('/');
      if (parts.length >= 3) {
        // Try DD/MM/YYYY format first
        final day = int.tryParse(parts[0]);
        final month = int.tryParse(parts[1]);
        final year = int.tryParse(parts[2].length > 4 ? parts[2].substring(0, 4) : parts[2]);
        
        if (day != null && month != null && year != null) {
          return DateTime(year, month, day);
        }
        
        // Try MM/DD/YYYY format
        final monthAlt = int.tryParse(parts[0]);
        final dayAlt = int.tryParse(parts[1]);
        final yearAlt = int.tryParse(parts[2].length > 4 ? parts[2].substring(0, 4) : parts[2]);
        
        if (monthAlt != null && dayAlt != null && yearAlt != null) {
          return DateTime(yearAlt, monthAlt, dayAlt);
        }
      }
    }

    // Final fallback - try to extract any numbers that look like a date
    final dateRegex = RegExp(r'(\d{1,2})[/-](\d{1,2})[/-](\d{4})');
    final match = dateRegex.firstMatch(dateString);
    if (match != null) {
      final day = int.tryParse(match.group(1)!);
      final month = int.tryParse(match.group(2)!);
      final year = int.tryParse(match.group(3)!);
      
      if (day != null && month != null && year != null) {
        return DateTime(year, month, day);
      }
    }

    log('Could not parse date: $dateString');
    return null;
  } catch (e) {
    log('Error parsing date: $e');
    return null;
  }
}

// Helper method to convert month abbreviation to number
int? _getMonthNumberFromAbbreviation(String abbrev) {
  final monthMap = {
    'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
    'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
    'ap': 4, 'ju': 6, 'jl': 7, // Handle your specific abbreviations
  };
  
  final key = abbrev.toLowerCase().substring(0, abbrev.length >= 3 ? 3 : abbrev.length);
  return monthMap[key];
}
  dynamic _getRawVoucherDate(dynamic item) {
    if (activeTab.value <= 1) {
      return item['voucherpaymentdate'];
    } else {
      return item['voucherreceiptdate'];
    }
  }
  Future<void> _loadCachedData() async {
    try {
      // Check if we have cached data
      final hasCachedData = await _checkIfCachedDataExists();

      if (hasCachedData) {
        // Load from cache first
        await fetchAccountMaster(forceRefresh: false);
        await fetchVouchers(forceRefresh: false);
        isDataLoaded.value = true;
      }
    } catch (e) {
      log('Error loading cached data: $e');
    }
  }

  Future<bool> _checkIfCachedDataExists() async {
    return httpService.isCacheValid('accountMaster') &&
        httpService.isCacheValid('voucherPayment') &&
        httpService.isCacheValid('voucherPaymentByCheque') &&
        httpService.isCacheValid('voucherReceipt') &&
        httpService.isCacheValid('voucherReceiptByCheque');
  }

  Future<void> loadInitialData({bool forceRefresh = false}) async {
    if (!isDataLoaded.value || forceRefresh) {
      isLoading.value = true;
      error.value = '';

      try {
        await fetchAccountMaster(forceRefresh: forceRefresh);
        await fetchVouchers(forceRefresh: forceRefresh);
        isDataLoaded.value = true;
      } catch (e) {
        error.value = 'Failed to load data: $e';
      } finally {
        isLoading.value = false;
      }
    }
  }
  String _getVoucherNumberFromItem(dynamic item) {
    return formatVoucherNumber(activeTab.value <= 1
        ? item['voucherpaymentno']
        : item['voucherreceiptno']);
  }

  String _getManualNumberFromItem(dynamic item) {
    return item['manualno']?.toString() ?? '';
  }
  bool _isSameDay(DateTime? date1, DateTime date2) {
  if (date1 == null) return false;
  
  return date1.year == date2.year &&
      date1.month == date2.month &&
      date1.day == date2.day;
}
void debugDateParsing() {
  final sampleData = getCurrentData().take(5).toList();
  
  log('=== DATE PARSING DEBUG ===');
  for (int i = 0; i < sampleData.length; i++) {
    final item = sampleData[i];
    final rawDate = _getRawVoucherDate(item);
    final parsedDate = _getVoucherDateFromItem(item);
    
    log('Item $i:');
    log('  Raw date: $rawDate (${rawDate.runtimeType})');
    log('  Parsed date: $parsedDate');
    log('  Filter date: ${filteredDate.value}');
    log('  Is same day: ${_isSameDay(parsedDate, filteredDate.value!)}');
  }
  log('==========================');
}

// Filter methods
  void filterByDate(DateTime? date) {
  filteredDate.value = date;
  currentPage.value = 1;
  
  // Temporary debug
  if (date != null) {
    debugDateParsing();
  }
}

  void searchByVoucherNumber(String query) {
    searchQuery.value = query.trim();
    currentPage.value = 1; // Reset to first page when searching
  }

  void clearFilters() {
    filteredDate.value = null;
    searchQuery.value = '';
    currentPage.value = 1;
  }

// Update total items and pages to use filtered data
  int get totalItems => getCurrentData().length;

  int get totalPages {
    final total = filteredData.length;
    return total == 0 ? 1 : (total / itemsPerPage.value).ceil();
  }

// Add a getter to show active filter status
  bool get hasActiveFilters {
    return filteredDate.value != null || searchQuery.value.isNotEmpty;
  }

  String get filterStatus {
    if (!hasActiveFilters) return 'No filters applied';

    final parts = <String>[];
    if (filteredDate.value != null) {
      parts.add('Date: ${_formatFilterDate(filteredDate.value!)}');
    }
    if (searchQuery.value.isNotEmpty) {
      parts.add('Search: "${searchQuery.value}"');
    }

    return parts.join(' • ');
  }

  String _formatFilterDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> testConnection() async {
    try {
      final serverAvailable = await httpService.checkServerAvailability();
      log('Server available: $serverAvailable');

      final subfolder = httpService.subfolder;
      log('Current subfolder: $subfolder');

      if (subfolder.isEmpty) {
        error.value = 'Subfolder not set. Please log in first.';
      }

    } catch (e) {
      log('Connection test failed: $e');
      error.value = 'Connection test failed: $e';
    }
  }

  // Add method to fetch account master
  Future<void> fetchAccountMaster({bool forceRefresh = false}) async {
    try {
      final accounts = await httpService.fetchAccountMaster(forceRefresh: forceRefresh);
      accountMasterList.assignAll(accounts);
      buildAccountNameMap(); // Build the lookup map
      log('Fetched ${accounts.length} account master records');
    } catch (e) {
      log('Error fetching account master: $e');
    }
  }

  // Build account name lookup map for faster access
  void buildAccountNameMap() {
    accountNameMap.clear();
    for (final account in accountMasterList) {
      accountNameMap[account.accountNumber] = account.accountName;
    }
    log('Built account name map with ${accountNameMap.length} entries');

    // Debug: log first few entries to verify
    if (accountNameMap.isNotEmpty) {
      log('Sample account mappings:');
      accountNameMap.entries.take(5).forEach((entry) {
        log('${entry.key}: ${entry.value}');
      });
    }
  }

  // Helper method to get account name by account code
  String getAccountName(dynamic accountCode) {
    if (accountCode == null) return 'N/A';

    // Handle both string and number types
    int accountNumber;

    if (accountCode is int) {
      accountNumber = accountCode;
    } else if (accountCode is double) {
      accountNumber = accountCode.toInt();
    } else if (accountCode is String) {
      // Try to parse string to int
      accountNumber = int.tryParse(accountCode) ?? -1;
    } else {
      return 'N/A';
    }

    if (accountNumber == -1) return 'N/A';

    return accountNameMap[accountNumber] ?? 'N/A';
  }

  // Helper method to determine From/To labels for different voucher types
  Map<String, String> getFromToLabels(dynamic item, int tabIndex) {
    String from = 'N/A';
    String to = 'N/A';

    switch (tabIndex) {
      case 0: // VoucherPayment - Money going OUT from DR account to CR account
      case 1: // VoucherPaymentByCheque - Money going OUT from DR account to CR account
        final drCode = item['draccountcode'];
        final crCode = item['craccountcode'];
        log('VoucherPayment - DR Code: $drCode (${drCode.runtimeType}), CR Code: $crCode (${crCode.runtimeType})');
        from = getAccountName(drCode); // From: Who is paying (DR account)
        to = getAccountName(crCode);   // To: Who is receiving (CR account)
        break;
      case 2: // VoucherReceipt - Money coming IN from DR account to CR account
      case 3: // VoucherReceiptByCheque - Money coming IN from DR account to CR account
        final drCode = item['draccountcode'];
        final crCode = item['craccountcode'];
        log('VoucherReceipt - DR Code: $drCode (${drCode.runtimeType}), CR Code: $crCode (${crCode.runtimeType})');
        from = getAccountName(drCode); // From: Who is paying/sending (DR account)
        to = getAccountName(crCode);   // To: Who is receiving (CR account)
        break;
    }

    log('From: $from, To: $to');
    return {'from': from, 'to': to};
  }

  // Method to show account name in snackbar
  void showAccountNameSnackbar(String title, String accountName) {
    if (accountName == 'N/A') return;

    Get.snackbar(
      title,
      accountName,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      borderRadius: 8,
      margin: const EdgeInsets.all(10),
    );
  }

  // Helper method to format voucher number from decimal to string
  String formatVoucherNumber(dynamic voucherNumber) {
    if (voucherNumber == null) return 'N/A';

    // Handle decimal numbers by converting to string and removing decimal part
    if (voucherNumber is double) {
      return voucherNumber.toInt().toString();
    } else if (voucherNumber is int) {
      return voucherNumber.toString();
    } else {
      return voucherNumber.toString();
    }
  }

  Future<void> fetchVouchers({bool forceRefresh = false}) async {
    isLoading(true);
    error.value = '';
    log('Starting to fetch vouchers...');

    try {
      // Check if subfolder is set
      if (httpService.subfolder.isEmpty) {
        error.value = 'Subfolder not set. Please log in first.';
        return;
      }

      // Test if tables exist first
      final tables = [
        'VoucherPayment',
        'VoucherPaymentByCheque',
        'VoucherReceipt',
        'VoucherReceiptByCheque'
      ];

      for (final table in tables) {
        final exists = await _checkTableExists(table);
        log('Table $table exists: $exists');

        if (exists) {
          await _fetchTableData(table, forceRefresh);
        }
      }

      log('Voucher data fetch completed');

    } catch (e, stackTrace) {
      error.value = 'Failed to fetch vouchers: ${e.toString()}';
      log('Error fetching vouchers: $e');
      log('Stack trace: $stackTrace');
    } finally {
      isLoading(false);
    }
  }

  Future<bool> _checkTableExists(String tableName) async {
    try {
      final testUrl = Uri.parse(
          '${httpService.baseUrl}/read_table?subfolder=${httpService.subfolder}&filename=softagri.mdb&table=$tableName&limit=1'
      );

      final response = await http.get(testUrl).timeout(const Duration(seconds: 10));
      return response.statusCode == 200;
    } catch (e) {
      log('Error checking table $tableName: $e');
      return false;
    }
  }

  Future<void> _fetchTableData(String tableName, bool forceRefresh) async {
    try {
      final data = await httpService.fetchWithCache(
        table: tableName,
        fromJson: (json) => json, // Return raw JSON for now
        cacheKey: 'voucher_$tableName',
        forceRefresh: forceRefresh,
      );

      // Store data in appropriate list
      switch (tableName) {
        case 'VoucherPayment':
          voucherPayments.value = data;
          break;
        case 'VoucherPaymentByCheque':
          voucherPaymentsByCheque.value = data;
          break;
        case 'VoucherReceipt':
          voucherReceipts.value = data;
          break;
        case 'VoucherReceiptByCheque':
          voucherReceiptsByCheque.value = data;
          break;
      }

      log('Fetched ${data.length} records from $tableName');

    } catch (e) {
      log('Error fetching $tableName: $e');
      // Don't set error here to allow other tables to load
    }
  }

// Modify the refreshData method to use the refreshing state
  Future<void> refreshData() async {
    isRefreshing.value = true;
    try {
      await loadInitialData(forceRefresh: true);
    } finally {
      isRefreshing.value = false;
    }
  }

  // Get paginated data for current tab
  List<dynamic> get paginatedData {
    final allData = filteredData;
    final startIndex = (currentPage.value - 1) * itemsPerPage.value;
    final endIndex = startIndex + itemsPerPage.value;

    if (allData.isEmpty) return [];

    return allData.sublist(
      startIndex.clamp(0, allData.length),
      endIndex.clamp(0, allData.length),
    );
  }

  // Change this method from private to public by removing the underscore
  List<dynamic> getCurrentData() {
    switch (activeTab.value) {
      case 0:
        return voucherPayments;
      case 1:
        return voucherPaymentsByCheque;
      case 2:
        return voucherReceipts;
      case 3:
        return voucherReceiptsByCheque;
      default:
        return [];
    }
  }



  void nextPage() {
    if (currentPage.value < totalPages) {
      currentPage.value++;
    }
  }

  void previousPage() {
    if (currentPage.value > 1) {
      currentPage.value--;
    }
  }

  void goToPage(int page) {
    if (page >= 1 && page <= totalPages) {
      currentPage.value = page;
    }
  }

  void changeTab(int index) {
    activeTab.value = index;
    currentPage.value = 1;
  }

  void clearError() {
    error.value = '';
  }
}