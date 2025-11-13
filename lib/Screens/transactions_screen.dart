import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../widgets/animated_Dots_LoadingText.dart'; // Add this import

import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:intl/intl.dart';

import '../Controller/selfinformation_controller.dart';
import '../Controller/voucher_controller.dart';
import '../widgets/custom_app_bar.dart';

class TransactionsScreen extends StatelessWidget {
  final VoucherController voucherController = Get.find<VoucherController>();
  final CompanyController companyController = Get.find<CompanyController>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: CustomAppBar(
        title: const Text('Voucher Transactions'),
        actions: [
          _buildCacheIndicator(),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              voucherController.refreshData();
            },
          ),
        ],
      ),
      body: Obx(() {

        if (voucherController.isLoading.value && !voucherController.isDataLoaded.value) {
          return _buildLoadingState(theme);
        }

        if (voucherController.error.value.isNotEmpty) {
          return _buildErrorState(theme);
        }

        if (!voucherController.isDataLoaded.value) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            voucherController.loadInitialData(forceRefresh: false);
          });
          return _buildLoadingState(theme);
        }

        return _buildContent(theme, isDarkMode);
      }),
    );
  }

  Widget _buildCacheIndicator() {
    return Obx(() {
      if (voucherController.isDataLoaded.value) {
        return Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: Icon(
            Icons.cloud_done,
            color: Colors.green,
            size: 20,
          ),
        );
      }
      return const SizedBox.shrink();
    });
  }

  Widget _buildLoadingState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          DotsWaveLoadingText(
            color: theme.primaryColor,
            text: 'Loading transaction data',
          ),


        ],
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
            const SizedBox(height: 20),
            Text(
              voucherController.error.value,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.error, fontSize: 16),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    voucherController.refreshData();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    foregroundColor: theme.colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: const Text('Retry'),
                ),
                const SizedBox(width: 16),
                OutlinedButton(
                  onPressed: () => voucherController.clearError(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.primaryColor,
                    side: BorderSide(color: theme.primaryColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: const Text('Continue Anyway'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(ThemeData theme, bool isDarkMode) {
    return Obx(() {
      return Stack(
        children: [
          SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                const SizedBox(height: 16),
                _buildFilterToolbar(theme, isDarkMode), // Add this line
                const SizedBox(height: 12),
                _buildTabButtons(theme, isDarkMode),
                const SizedBox(height: 20),
                _buildDataTable(theme, isDarkMode),
                const SizedBox(height: 20),
                _buildPaginationControls(theme),
                const SizedBox(height: 30),
              ],
            ),
          ),

          // Refresh indicator overlay
          if (voucherController.isRefreshing.value)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.3),
                child: Center(
                  child: Container(
                    width: 180,
                    height: 100,
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        DotsWaveLoadingText(
                          color: theme.primaryColor,
                          text: 'Refreshing data',
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Please wait...',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.hintColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }

  Widget _buildTabButtons(ThemeData theme, bool isDarkMode) {
    return Obx(() => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            _buildTabButton('Voucher Payment', 0, theme, isDarkMode),
            _buildTabButton('Payment By Cheque', 1, theme, isDarkMode),
            _buildTabButton('Voucher Receipt', 2, theme, isDarkMode),
            _buildTabButton('Receipt By Cheque', 3, theme, isDarkMode),
          ],
        ),
      ),
    ));
  }
  // Add this method to your TransactionsScreen class
  Widget _buildFilterToolbar(ThemeData theme, bool isDarkMode) {
    return Obx(() => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.dividerColor.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            // Filter header and clear button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.filter_alt, size: 18, color: theme.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      'Filters',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: theme.textTheme.bodyLarge?.color,
                      ),
                    ),
                  ],
                ),
                if (voucherController.hasActiveFilters)
                  TextButton(
                    onPressed: () => voucherController.clearFilters(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    ),
                    child: Text(
                      'Clear All',
                      style: TextStyle(
                        color: theme.colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 8),

            // Filter status
            if (voucherController.hasActiveFilters)
              Text(
                voucherController.filterStatus,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.hintColor,
                  fontStyle: FontStyle.italic,
                ),
              ),

            const SizedBox(height: 12),

            // Filter controls
            Row(
              children: [
                // Date filter
                Expanded(
                  child: _buildDateFilter(theme, isDarkMode),
                ),
                const SizedBox(width: 12),

                // Search filter
                Expanded(
                  child: _buildSearchFilter(theme, isDarkMode),
                ),
              ],
            ),
          ],
        ),
      ),
    ));
  }

  Widget _buildDateFilter(ThemeData theme, bool isDarkMode) {
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[700] : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor),
      ),
      child: InkWell(
        onTap: () => _showDatePicker(theme),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today,
                size: 18,
                color: voucherController.filteredDate.value != null
                    ? theme.primaryColor
                    : theme.hintColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  voucherController.filteredDate.value != null
                      ? '${voucherController.filteredDate.value!.day.toString().padLeft(2, '0')}/${voucherController.filteredDate.value!.month.toString().padLeft(2, '0')}/${voucherController.filteredDate.value!.year}'
                      : 'Select Date',
                  style: TextStyle(
                    color: voucherController.filteredDate.value != null
                        ? theme.textTheme.bodyLarge?.color
                        : theme.hintColor,
                    fontSize: 12,
                  ),
                ),
              ),
              if (voucherController.filteredDate.value != null)
                InkWell(
                  onTap: () => voucherController.filterByDate(null),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Icon(Icons.close, size: 16, color: theme.hintColor),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchFilter(ThemeData theme, bool isDarkMode) {
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[700] : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor),
      ),
      child: TextField(
        controller: TextEditingController(text: voucherController.searchQuery.value),
        onChanged: (value) => voucherController.searchByVoucherNumber(value),
        decoration: InputDecoration(
          hintText: 'Search by Voucher/Manual No.',
          hintStyle: TextStyle(fontSize: 12, color: theme.hintColor),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          prefixIcon: Icon(Icons.search, size: 18, color: theme.hintColor),
          suffixIcon: voucherController.searchQuery.value.isNotEmpty
              ? IconButton(
            icon: Icon(Icons.close, size: 16, color: theme.hintColor),
            onPressed: () => voucherController.searchByVoucherNumber(''),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          )
              : null,
          isDense: true,
        ),
        style: TextStyle(fontSize: 12, color: theme.textTheme.bodyLarge?.color),
      ),
    );
  }

  Future<void> _showDatePicker(ThemeData theme) async {
    final DateTime? picked = await showDatePicker(
      context: Get.context!,
      initialDate: voucherController.filteredDate.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: theme.primaryColor,
              onPrimary: theme.colorScheme.onPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      voucherController.filterByDate(picked);
    }
  }

  Widget _buildTabButton(String text, int index, ThemeData theme, bool isDarkMode) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: voucherController.activeTab.value == index
                ? theme.primaryColor
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => voucherController.changeTab(index),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: voucherController.activeTab.value == index
                        ? theme.colorScheme.onPrimary
                        : isDarkMode ? Colors.white70 : Colors.grey[700],
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDataTable(ThemeData theme, bool isDarkMode) {
    return Obx(() {
      final data = voucherController.paginatedData;

      if (data.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                    voucherController.hasActiveFilters ? Icons.filter_list_off : Icons.inbox,
                    size: 80,
                    color: theme.hintColor
                ),
                const SizedBox(height: 20),
                Text(
                  voucherController.hasActiveFilters ? 'No matching transactions' : 'No data available',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  voucherController.hasActiveFilters
                      ? 'Try adjusting your filters or search query'
                      : 'Try refreshing or check another tab',
                  style: TextStyle(
                    fontSize: 14,
                    color: theme.hintColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (voucherController.hasActiveFilters) ...[
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => voucherController.clearFilters(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      foregroundColor: theme.colorScheme.onPrimary,
                    ),
                    child: const Text('Clear Filters'),
                  ),
                ],
              ],
            ),
          ),
        );
      }

      // Fixed column widths similar to SalesScreen
      const double srNoWidth = 60;
      const double voucherNoWidth = 120;
      const double manualNoWidth = 150;
      const double dateWidth = 100;
      const double amountWidth = 120;
      const double typeWidth = 120;
      const double fromWidth = 180;
      const double toWidth = 180;
      const double actionsWidth = 100;
      const double rowHeight = 48;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
              headingRowHeight: rowHeight,
              dataRowMinHeight: rowHeight,
              dataRowMaxHeight: rowHeight,
              columnSpacing: 5, // Increased spacing between columns
              horizontalMargin: 20, // Increased margin
                columns: _getColumnsForCurrentTab(theme, isDarkMode,
                    srNoWidth, voucherNoWidth, manualNoWidth, dateWidth, amountWidth,
                    typeWidth, fromWidth, toWidth, actionsWidth),
              rows: List.generate(data.length, (index) {
                final item = data[index];
                return DataRow(
                  cells: _buildDataCells(item, index, theme, isDarkMode,
                      srNoWidth, voucherNoWidth, manualNoWidth, dateWidth, amountWidth,
                      typeWidth, fromWidth, toWidth, actionsWidth, rowHeight),
                );
              }),
            ),
            ),
          ),
        ),
      );
    });
  }


  List<DataColumn> _getColumnsForCurrentTab(
      ThemeData theme,
      bool isDarkMode,
      double srNoWidth,
      double voucherNoWidth,
      double manualNoWidth,
      double dateWidth,
      double amountWidth,
      double typeWidth,
      double fromWidth,
      double toWidth,
      double actionsWidth
      ) {
    final baseColumns = [
      DataColumn(
        label: SizedBox(
          width: srNoWidth,
          child: Center(
            child: const Text(
              'Sr.No',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
      DataColumn(
        label: SizedBox(
          width: voucherNoWidth,
          child: Center(
            child: const Text(
              'Voucher No',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
      // Add Manual No. column
      DataColumn(
        label: SizedBox(
          width: manualNoWidth,
          child: Center(
            child: const Text(
              'Manual No',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
      DataColumn(
        label: SizedBox(
          width: dateWidth,
          child: Center(
            child: const Text(
              'Date',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
      DataColumn(
        label: SizedBox(
          width: amountWidth,
          child: Center(
            child: const Text(
              'Amount',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        numeric: true,
      ),
      DataColumn(
        label: SizedBox(
          width: typeWidth,
          child: Center(
            child: const Text(
              'Type',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
      DataColumn(
        label: SizedBox(
          width: fromWidth,
          child: Center(
            child: const Text(
              'From',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
      DataColumn(
        label: SizedBox(
          width: toWidth,
          child: Center(
            child: const Text(
              'To',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
      DataColumn(
        label: SizedBox(
          width: actionsWidth,
          child: Center(
            child: const Text(
              'Actions',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    ];

    switch (voucherController.activeTab.value) {
      case 0: // VoucherPayment
      case 2: // VoucherReceipt
        return baseColumns;
      case 1: // VoucherPaymentByCheque
      case 3: // VoucherReceiptByCheque
        return [
          ...baseColumns.sublist(0, 8), // All columns except Actions (now 8 columns before Actions)
          DataColumn(
            label: SizedBox(
              width: 120,
              child: Center(
                child: const Text(
                  'Bank',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          DataColumn(
            label: SizedBox(
              width: 100,
              child: Center(
                child: const Text(
                  'Cheque No',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          DataColumn(
            label: SizedBox(
              width: dateWidth,
              child: Center(
                child: const Text(
                  'Cheque Date',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          DataColumn(
            label: SizedBox(
              width: 100,
              child: Center(
                child: const Text(
                  'Status',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          DataColumn(
            label: SizedBox(
              width: dateWidth,
              child: Center(
                child: const Text(
                  'Bank Date',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          baseColumns.last, // Actions column
        ];
      default:
        return baseColumns;
    }
  }

  Widget _buildColumnHeader(String text, ThemeData theme, bool isDarkMode, {double width = 100}) {
    return SizedBox(
      width: width,
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  List<DataCell> _buildDataCells(
      dynamic item,
      int index,
      ThemeData theme,
      bool isDarkMode,
      double srNoWidth,
      double voucherNoWidth,
      double manualNoWidth,
      double dateWidth,
      double amountWidth,
      double typeWidth,
      double fromWidth,
      double toWidth,
      double actionsWidth,
      double rowHeight
      ) {
    final globalIndex = (voucherController.currentPage.value - 1) *
        voucherController.itemsPerPage.value + index + 1;

    final fromToLabels = voucherController.getFromToLabels(
        item,
        voucherController.activeTab.value
    );

    // Get raw account codes for fallback display
    final rawFromCode = _getRawAccountCode(item, 'from', voucherController.activeTab.value);
    final rawToCode = _getRawAccountCode(item, 'to', voucherController.activeTab.value);

    // Base cells for all voucher types
    final List<DataCell> baseCells = [
      DataCell(
        SizedBox(
          width: srNoWidth,
          height: rowHeight,
          child: Align(
            alignment: Alignment.center,
            child: Text('$globalIndex'),
          ),
        ),
      ),
      DataCell(
        SizedBox(
          width: voucherNoWidth,
          height: rowHeight,
          child: Align(
            alignment: Alignment.center,
            child: Text(
              _getVoucherNumber(item),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
      // Add Manual No. cell
      DataCell(
        SizedBox(
          width: manualNoWidth,
          height: rowHeight,
          child: Align(
            alignment: Alignment.center,
            child: Text(
              _getManualNumber(item),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _getManualNumber(item) == '-' ? theme.hintColor : theme.textTheme.bodyLarge?.color,
                fontStyle: _getManualNumber(item) == '-' ? FontStyle.italic : FontStyle.normal,
              ),
            ),
          ),
        ),
      ),
      DataCell(
        SizedBox(
          width: dateWidth,
          height: rowHeight,
          child: Align(
            alignment: Alignment.center,
            child: Text(
              _formatDate(_getVoucherDate(item)),
            ),
          ),
        ),
      ),
      DataCell(
        SizedBox(
          width: amountWidth,
          height: rowHeight,
          child: Align(
            alignment: Alignment.center,
            child: Text(
              _formatAmount(item['amount']),
              style: const TextStyle(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
      DataCell(
        SizedBox(
          width: typeWidth,
          height: rowHeight,
          child: Align(
            alignment: Alignment.center,
            child: Text(
              _getPaymentType(item),
              style: TextStyle(
                color: _getPaymentType(item) == 'N/A' ? theme.colorScheme.error : theme.textTheme.bodyLarge?.color,
                fontWeight: _getPaymentType(item) == 'N/A' ? FontWeight.bold : FontWeight.normal,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
      _buildAccountNameCell('From', fromToLabels['from'] ?? 'N/A',
          rawAccountCode: rawFromCode, theme: theme, width: fromWidth, rowHeight: rowHeight),
      _buildAccountNameCell('To', fromToLabels['to'] ?? 'N/A',
          rawAccountCode: rawToCode, theme: theme, width: toWidth, rowHeight: rowHeight),
    ];

    // Add additional cells based on tab type
    List<DataCell> additionalCells = [];

    switch (voucherController.activeTab.value) {
      case 0: // VoucherPayment
      case 2: // VoucherReceipt
      // For regular vouchers, just add actions cell
        additionalCells.add(_buildPdfActionsCell(item, theme, actionsWidth, rowHeight));
        break;

      case 1: // VoucherPaymentByCheque
      case 3: // VoucherReceiptByCheque
      // For cheque vouchers, add cheque details first, then actions
        additionalCells.addAll([
          DataCell(
            SizedBox(
              width: 120,
              height: rowHeight,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  item['bankname']?.toString() ?? 'N/A',
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          DataCell(
            SizedBox(
              width: 100,
              height: rowHeight,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  item['chequeno']?.toString() ?? 'N/A',
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          DataCell(
            SizedBox(
              width: 100,
              height: rowHeight,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  _formatDate(item['chequedate']),
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          DataCell(
            SizedBox(
              width: 100,
              height: rowHeight,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  item['chequestatus']?.toString() ?? 'N/A',
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          DataCell(
            SizedBox(
              width: 100,
              height: rowHeight,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  _formatDate(item['bankdate']),
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          _buildPdfActionsCell(item, theme, actionsWidth, rowHeight),
        ]);
        break;
    }

    return [...baseCells, ...additionalCells];
  }
  String _getManualNumber(dynamic item) {
    final manualNo = item['manualno']?.toString();

    // Check if manualNo exists and is not empty/null
    if (manualNo == null || manualNo.isEmpty || manualNo == 'null' || manualNo == 'NULL') {
      return 'N/A';
    }

    // Trim any whitespace and return
    return manualNo.trim();
  }

  DataCell _buildPdfActionsCell(dynamic item, ThemeData theme, double width, double rowHeight) {
    return DataCell(
      SizedBox(
        width: width,
        height: rowHeight,
        child: Align(
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              IconButton(
                icon: Icon(Icons.preview, size: 20, color: theme.primaryColor),
                onPressed: () => _previewPdf(item),
                tooltip: 'Preview PDF',
              ),
              IconButton(
                icon: Icon(Icons.share, size: 20, color: theme.primaryColor),
                onPressed: () => _sharePdf(item),
                tooltip: 'Download/Share PDF',
              ),
            ],
          ),
        ),
      ),
    );
  }

  DataCell _buildCenteredCell(Widget child) {
    return DataCell(
      Center(
        child: child,
      ),
    );
  }

  String _getRawAccountCode(dynamic item, String type, int tabIndex) {
    switch (tabIndex) {
      case 0: // VoucherPayment
      case 1: // VoucherPaymentByCheque
        if (type == 'from') {
          return item['draccountcode']?.toString() ?? ''; // From = DR account
        } else {
          return item['craccountcode']?.toString() ?? ''; // To = CR account
        }
      case 2: // VoucherReceipt
      case 3: // VoucherReceiptByCheque
        if (type == 'from') {
          return item['draccountcode']?.toString() ?? ''; // From = DR account
        } else {
          return item['craccountcode']?.toString() ?? ''; // To = CR account
        }
      default:
        return '';
    }
  }

  List<DataCell> _getAdditionalCells(dynamic item, ThemeData theme, double rowHeight) {
    switch (voucherController.activeTab.value) {
      case 0: // VoucherPayment
      case 2: // VoucherReceipt
        return [];
      case 1: // VoucherPaymentByCheque
        return [
          DataCell(
            SizedBox(
              width: 120,
              height: rowHeight,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  item['bankname']?.toString() ?? 'N/A',
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                ),
              ),
            ),
          ),
          DataCell(
            SizedBox(
              width: 100,
              height: rowHeight,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  item['chequeno']?.toString() ?? 'N/A',
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                ),
              ),
            ),
          ),
          DataCell(
            SizedBox(
              width: 100,
              height: rowHeight,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  _formatDate(item['chequedate']),
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                ),
              ),
            ),
          ),
          DataCell(
            SizedBox(
              width: 100,
              height: rowHeight,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  item['chequestatus']?.toString() ?? 'N/A',
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                ),
              ),
            ),
          ),
          DataCell(
            SizedBox(
              width: 100,
              height: rowHeight,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  _formatDate(item['bankdate']),
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                ),
              ),
            ),
          ),
        ];
      case 3: // VoucherReceiptByCheque
        return [
          DataCell(
            SizedBox(
              width: 120,
              height: rowHeight,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  item['bankname']?.toString() ?? 'N/A',
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                ),
              ),
            ),
          ),
          DataCell(
            SizedBox(
              width: 100,
              height: rowHeight,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  item['chequeno']?.toString() ?? 'N/A',
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                ),
              ),
            ),
          ),
          DataCell(
            SizedBox(
              width: 100,
              height: rowHeight,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  _formatDate(item['chequedate']),
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                ),
              ),
            ),
          ),
          DataCell(
            SizedBox(
              width: 100,
              height: rowHeight,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  item['chequestatus']?.toString() ?? 'N/A',
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                ),
              ),
            ),
          ),
          DataCell(
            SizedBox(
              width: 100,
              height: rowHeight,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  _formatDate(item['bankdate']),
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                ),
              ),
            ),
          ),
        ];
      default:
        return [];
    }
  }

  DataCell _buildAccountNameCell(String title, String accountName,
      {String rawAccountCode = '', required ThemeData theme, double width = 120, double rowHeight = 48}) {
    // If account name is N/A, use the raw account code if available
    String displayText = accountName;
    if (accountName == 'N/A' && rawAccountCode.isNotEmpty) {
      displayText = 'Account No.$rawAccountCode';
    }

    return DataCell(
      SizedBox(
        width: width,
        height: rowHeight,
        child: Align(
          alignment: Alignment.center,
          child: GestureDetector(
            onTap: () {
              if (accountName != 'N/A') {
                voucherController.showAccountNameSnackbar(title, accountName);
              }
            },
            child: Tooltip(
              message: accountName != 'N/A' ? accountName : 'Account code: $rawAccountCode',
              child: Text(
                displayText,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(
                  color: accountName != 'N/A' ? theme.primaryColor : theme.hintColor,
                  fontWeight: accountName != 'N/A' ? FontWeight.w500 : FontWeight.normal,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _getPaymentType(dynamic item) {
    // List of possible field names for payment/receipt type
    final possibleFieldNames = [
      'paymenttype', 'receipttype', 'ReceiptType', 'PaymentType',
      'type', 'transactiontype', 'mode'
    ];

    // Try each field name until we find one with a value
    for (final fieldName in possibleFieldNames) {
      final value = item[fieldName]?.toString();
      if (value != null && value.isNotEmpty && value != 'null') {
        return value;
      }
    }

    // Fallback for receipt vouchers - check if it's a cheque transaction
    if (voucherController.activeTab.value >= 2) { // Receipt tabs
      final chequeNo = item['chequeno']?.toString();
      if (chequeNo != null && chequeNo.isNotEmpty && chequeNo != 'null') {
        return 'Cheque';
      }
      return 'Cash'; // Default for receipts without cheque
    }

    return 'N/A';
  }

  String _getVoucherNumber(dynamic item) {
    if (voucherController.activeTab.value <= 1) {
      return voucherController.formatVoucherNumber(item['voucherpaymentno']);
    } else {
      return voucherController.formatVoucherNumber(item['voucherreceiptno']);
    }
  }

  dynamic _getVoucherDate(dynamic item) {
    if (voucherController.activeTab.value <= 1) {
      return item['voucherpaymentdate'];
    } else {
      return item['voucherreceiptdate'];
    }
  }

  String _formatAmount(dynamic amount) {
    if (amount == null) return 'Rs. 0.00';
    try {
      final amt = double.tryParse(amount.toString()) ?? 0.0;
      return 'Rs. ${amt.toStringAsFixed(2)}';
    } catch (e) {
      return 'Rs. 0.00';
    }
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';

    final dateString = date.toString();

    // List of possible date formats to try
    final formatsToTry = [
      _tryStandardFormat,
      _tryCustomFormat,
      _tryIsoFormat,
      _tryTimestampFormat,
    ];

    for (final formatFunction in formatsToTry) {
      final result = formatFunction(dateString);
      if (result != null) {
        return result;
      }
    }

    // Final fallback
    return dateString.length > 10 ? dateString.substring(0, 10) : dateString;
  }

  String? _tryStandardFormat(String dateString) {
    try {
      final dateTime = DateTime.parse(dateString);
      return '${dateTime.day.toString().padLeft(2, '0')}/${_getFullMonthName(dateTime.month)}/${dateTime.year}';
    } catch (e) {
      return null;
    }
  }

  String? _tryCustomFormat(String dateString) {
    try {
      // Handle "Mon, 28 Ap" format
      final regex = RegExp(r'(\w{3}),\s*(\d{1,2})\s+(\w{2,3})');
      final match = regex.firstMatch(dateString);

      if (match != null) {
        final day = match.group(2)!.padLeft(2, '0');
        final monthAbbrev = match.group(3)!;
        final month = _getMonthFromAbbreviation(monthAbbrev);

        // Extract year if available
        final yearRegex = RegExp(r'(\d{4})');
        final yearMatch = yearRegex.firstMatch(dateString);
        final year = yearMatch?.group(1) ?? DateTime.now().year.toString();

        return '$day/$month/$year';
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  String? _tryIsoFormat(String dateString) {
    try {
      // Handle ISO format with timezone
      if (dateString.contains('GMT')) {
        final withoutTimezone = dateString.split(' GMT')[0];
        final dateTime = DateTime.parse(withoutTimezone);
        return '${dateTime.day.toString().padLeft(2, '0')}/${_getFullMonthName(dateTime.month)}/${dateTime.year}';
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  String? _tryTimestampFormat(String dateString) {
    try {
      // Handle timestamp format
      final timestamp = int.tryParse(dateString);
      if (timestamp != null) {
        final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
        return '${dateTime.day.toString().padLeft(2, '0')}/${_getFullMonthName(dateTime.month)}/${dateTime.year}';
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  String _getFullMonthName(int month) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  String _getMonthFromAbbreviation(String abbrev) {
    final monthMap = {
      'Jan': 'January',
      'Feb': 'February',
      'Mar': 'March',
      'Apr': 'April',
      'May': 'May',
      'Jun': 'June',
      'Jul': 'July',
      'Aug': 'August',
      'Sep': 'September',
      'Oct': 'October',
      'Nov': 'November',
      'Dec': 'December',
      'Ap': 'April', // Handle your specific case
      'Ju': 'June',  // Handle other possible abbreviations
      'Jl': 'July',
    };

    // Handle both 2-letter and 3-letter abbreviations
    final key = abbrev.length >= 3 ? abbrev.substring(0, 3) : abbrev;
    return monthMap[key] ?? abbrev; // Return original if not found
  }

  Widget _buildPaginationControls(ThemeData theme) {
    return Obx(() => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios, size: 20),
              onPressed: voucherController.currentPage.value > 1
                  ? voucherController.previousPage
                  : null,
              style: IconButton.styleFrom(
                backgroundColor: voucherController.currentPage.value > 1
                    ? theme.primaryColor
                    : theme.disabledColor,
                foregroundColor: theme.colorScheme.onPrimary,
              ),
            ),
            const SizedBox(width: 16),
            Text(
              'Page ${voucherController.currentPage.value} of ${voucherController.totalPages}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: theme.textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(width: 16),
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios, size: 20),
              onPressed: voucherController.currentPage.value < voucherController.totalPages
                  ? voucherController.nextPage
                  : null,
              style: IconButton.styleFrom(
                backgroundColor: voucherController.currentPage.value < voucherController.totalPages
                    ? theme.primaryColor
                    : theme.disabledColor,
                foregroundColor: theme.colorScheme.onPrimary,
              ),
            ),
          ],
        ),
      ),
    ));
  }

  // PDF Generation and Sharing Methods
  Future<void> _previewPdf(dynamic item) async {
    try {
      final pdf = await _generateVoucherPdf(item);
      await Printing.layoutPdf(
        onLayout: (format) => pdf.save(),
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to preview PDF: $e',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> _sharePdf(dynamic item) async {
    try {
      final pdf = await _generateVoucherPdf(item);
      final bytes = await pdf.save();

      // Create temporary file
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/voucher_${_getVoucherNumber(item)}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf');
      await file.writeAsBytes(bytes);

      // Share the file
      await Share.shareXFiles([XFile(file.path)],
          text: 'Voucher Document - ${_getVoucherNumber(item)}');
    } catch (e) {
      Get.snackbar('Error', 'Failed to share PDF: $e',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<pw.Document> _generateVoucherPdf(dynamic item) async {
    final pdf = pw.Document();
    final fromToLabels = voucherController.getFromToLabels(
        item, voucherController.activeTab.value);

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header with Company Name
              _buildPdfHeader(),
              pw.SizedBox(height: 20),

              // Voucher Type
              pw.Center(
                child: pw.Text(
                  _getVoucherTypeTitle(voucherController.activeTab.value),
                  style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.SizedBox(height: 20),

              // Voucher Details in a table format
              pw.Table(
                border: pw.TableBorder.all(),
                children: [
                  _buildPdfTableRow('Voucher Number', _getVoucherNumber(item)),
                  _buildPdfTableRow('Manual Number', _getManualNumber(item)), // Add this line
                  _buildPdfTableRow('Date', _formatDate(_getVoucherDate(item))),
                  _buildPdfTableRow('Amount', _formatAmount(item['amount'])),
                  _buildPdfTableRow('Transaction Type', _getPaymentType(item)),

                  // From Account with Account Code
                  _buildPdfTableRow(
                      'From Account',
                      '${fromToLabels['from'] ?? 'N/A'}\n(Code: ${_getAccountCode(item, 'from')})'
                  ),

                  // To Account with Account Code
                  _buildPdfTableRow(
                      'To Account',
                      '${fromToLabels['to'] ?? 'N/A'}\n(Code: ${_getAccountCode(item, 'to')})'
                  ),

                  // Amount Details (now includes amountdetails field)
                  _buildPdfTableRow('Amount Details', _getAmountDetails(item)),

                  // Additional fields based on transaction type
                  ..._getTransactionSpecificDetails(item),
                ],
              ),

              pw.SizedBox(height: 20),

              // Footer
              _buildPdfFooter(context),
            ],
          );
        },
      ),
    );

    return pdf;
  }
  String _getAccountCode(dynamic item, String type) {
    switch (voucherController.activeTab.value) {
      case 0: // VoucherPayment
      case 1: // VoucherPaymentByCheque
        if (type == 'from') {
          return item['draccountcode']?.toString() ?? 'N/A';
        } else {
          return item['craccountcode']?.toString() ?? 'N/A';
        }
      case 2: // VoucherReceipt
      case 3: // VoucherReceiptByCheque
        if (type == 'from') {
          return item['draccountcode']?.toString() ?? 'N/A';
        } else {
          return item['craccountcode']?.toString() ?? 'N/A';
        }
      default:
        return 'N/A';
    }
  }

// Helper method to get amount details
  String _getAmountDetails(dynamic item) {
    final amount = item['amount']?.toString() ?? '0.00';
    final amountInWords = _convertAmountToWords(double.tryParse(amount) ?? 0.0);
    final amountDetails = item['amountdetails']?.toString() ?? '';

    // If amountdetails is available, include it before the amount in words
    if (amountDetails.isNotEmpty && amountDetails != 'null') {
      return 'Rs. ${double.parse(amount).toStringAsFixed(2)}\n$amountDetails\n($amountInWords)';
    } else {
      return 'Rs. ${double.parse(amount).toStringAsFixed(2)}\n($amountInWords)';
    }
  }
// Helper method to convert amount to words
  String _convertAmountToWords(double amount) {
    // Simple implementation - you might want to use a more robust library
    final units = ['', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine'];
    final teens = ['Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen', 'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen'];
    final tens = ['', 'Ten', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety'];

    if (amount == 0) return 'Zero Rupees';

    final rupees = amount.floor();
    final paise = ((amount - rupees) * 100).round();

    String words = _convertNumberToWords(rupees) + ' Rupees';

    if (paise > 0) {
      words += ' and ' + _convertNumberToWords(paise) + ' Paise';
    }

    return words;
  }

  String _convertNumberToWords(int number) {
    if (number == 0) return 'Zero';

    final units = ['', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine'];
    final teens = ['Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen', 'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen'];
    final tens = ['', 'Ten', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety'];

    if (number < 10) return units[number];
    if (number < 20) return teens[number - 10];
    if (number < 100) return tens[number ~/ 10] + (number % 10 != 0 ? ' ' + units[number % 10] : '');
    if (number < 1000) return units[number ~/ 100] + ' Hundred' + (number % 100 != 0 ? ' ' + _convertNumberToWords(number % 100) : '');
    if (number < 100000) return _convertNumberToWords(number ~/ 1000) + ' Thousand' + (number % 1000 != 0 ? ' ' + _convertNumberToWords(number % 1000) : '');
    if (number < 10000000) return _convertNumberToWords(number ~/ 100000) + ' Lakh' + (number % 100000 != 0 ? ' ' + _convertNumberToWords(number % 100000) : '');

    return _convertNumberToWords(number ~/ 10000000) + ' Crore' + (number % 10000000 != 0 ? ' ' + _convertNumberToWords(number % 10000000) : '');
  }

// Helper method to get transaction-specific details
  List<pw.TableRow> _getTransactionSpecificDetails(dynamic item) {
    final rows = <pw.TableRow>[];
    final paymentType = _getPaymentType(item).toLowerCase();
    final amountDetails = item['amountdetails']?.toString() ?? '';

    // Add amount details if available (as a separate row)
    if (amountDetails.isNotEmpty && amountDetails != 'null') {
      rows.add(
        _buildPdfTableRow('Amount Description', amountDetails),
      );
    }

    // Add cheque details for bank transfers or cheque payments
    if (paymentType.contains('cheque') || paymentType.contains('bank')) {
      rows.addAll([
        _buildPdfTableRow('Cheque Number', item['chequeno']?.toString() ?? 'N/A'),
        _buildPdfTableRow('Cheque Date', _formatDate(item['chequedate'])),
      ]);

      // Add bank details if available
      if (item['bankname'] != null) {
        rows.add(_buildPdfTableRow('Bank Name', item['bankname']?.toString() ?? 'N/A'));
      }
      if (item['chequestatus'] != null) {
        rows.add(_buildPdfTableRow('Cheque Status', item['chequestatus']?.toString() ?? 'N/A'));
      }
      if (item['bankdate'] != null) {
        rows.add(_buildPdfTableRow('Bank Date', _formatDate(item['bankdate'])));
      }
    }

    // Add narration if available
    if (item['narration'] != null && item['narration'].toString().isNotEmpty) {
      rows.add(
        pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('Narration', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text(item['narration'].toString()),
            ),
          ],
        ),
      );
    }

    return rows;
  }


  pw.Widget _buildPdfHeader() {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              companyController.companyName.value,
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text(
              'Voucher Document',
              style: pw.TextStyle(
                fontSize: 12,
                color: PdfColors.grey600,
              ),
            ),
          ],
        ),
        pw.Text(
          DateFormat('dd-MMM-yyyy').format(DateTime.now()),
          style: pw.TextStyle(
            fontSize: 10,
            color: PdfColors.grey600,
          ),
        ),
      ],
    );
  }

  pw.Widget _buildPdfFooter(pw.Context context) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          'Generated on: ${DateFormat('yyyy-MM-dd HH:mm').format(
              DateTime.now())}',
          style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
        ),
        pw.Text(
          'Page ${context.pageNumber} of ${context.pagesCount}',
          style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
        ),
      ],
    );
  }

  String _getVoucherTypeTitle(int tabIndex) {
    switch (tabIndex) {
      case 0: return 'VOUCHER PAYMENT';
      case 1: return 'VOUCHER PAYMENT BY CHEQUE';
      case 2: return 'VOUCHER RECEIPT';
      case 3: return 'VOUCHER RECEIPT BY CHEQUE';
      default: return 'VOUCHER DOCUMENT';
    }
  }

  pw.TableRow _buildPdfTableRow(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(
            value,
            style: value == '-'
                ? pw.TextStyle(color: PdfColors.grey, fontStyle: pw.FontStyle.italic)
                : pw.TextStyle(),
          ),
        ),
      ],
    );
  }

  List<pw.TableRow> _getAdditionalPdfTableRows(dynamic item) {
    final rows = <pw.TableRow>[];

    switch (voucherController.activeTab.value) {
      case 1: // VoucherPaymentByCheque
      case 3: // VoucherReceiptByCheque
        rows.addAll([
          _buildPdfTableRow('Bank Name', item['bankname']?.toString() ?? 'N/A'),
          _buildPdfTableRow('Cheque Number', item['chequeno']?.toString() ?? 'N/A'),
          _buildPdfTableRow('Cheque Date', _formatDate(item['chequedate'])),
          _buildPdfTableRow('Cheque Status', item['chequestatus']?.toString() ?? 'N/A'),
          _buildPdfTableRow('Bank Date', _formatDate(item['bankdate'])),
        ]);
        break;
    }

    // Add narration if available
    if (item['narration'] != null && item['narration'].toString().isNotEmpty) {
      rows.add(
        pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text('Narration', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text(item['narration'].toString()),
            ),
          ],
        ),
      );
    }

    return rows;
  }

  List<List<String>> _getAllFieldsAsList(dynamic item) {
    final fields = <List<String>>[];

    // Convert all item properties to a list
    item.forEach((key, value) {
      if (value != null && value.toString().isNotEmpty && value.toString() != 'null') {
        fields.add([key.toString(), value.toString()]);
      }
    });

    // Sort fields alphabetically for better organization
    fields.sort((a, b) => a[0].compareTo(b[0]));

    return fields;
  }
}

