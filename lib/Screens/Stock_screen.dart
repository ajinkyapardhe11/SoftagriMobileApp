import 'dart:io';
import 'dart:ui' as pw;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';

import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../Controller/stock_report_controller.dart';
import '../Services/http_data_service.dart';
import '../widgets/animated_Dots_LoadingText.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custome_paginated_table.dart';
import '../widgets/rounded_search_field.dart';
import '../Controller/selfinformation_controller.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  final StockReportController stockReportController = Get.find();
  final CompanyController companyController = Get.find();
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  bool _initialLoadCompleted = false;

  @override
  void initState() {
    super.initState();
    _initializeData();
    searchController.addListener(() {
      stockReportController.searchQuery.value = searchController.text;
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _initializeData() async {
    try {
      await stockReportController.loadStockReport();
    } finally {
      if (mounted) {
        setState(() {
          _initialLoadCompleted = true;
        });
      }
    }
  }
  // Add these PDF generation methods
  // Replace the _generatePdf method with this enhanced version:

  // Replace the _generatePdf method in Stock_screen.dart with this corrected version:

  Future<pw.Document> _generatePdf() async {
    final doc = pw.Document();
    final companyName = companyController.companyName.value;
    final currentDate = DateFormat(
      'yyyy-MM-dd HH:mm:ss',
    ).format(DateTime.now());

    // Get the data from the controller's current state
    final List<Map<String, dynamic>> dataToExport;

    if (stockReportController.searchQuery.value.isNotEmpty) {
      // If there's a search query, use the filtered data
      dataToExport = stockReportController.filteredDataIndices
          .map(
            (index) => Map<String, dynamic>.from(
              stockReportController.allProcessedData[index],
            ),
          )
          .toList();
    } else {
      // Otherwise use all processed data
      dataToExport = List<Map<String, dynamic>>.from(
        stockReportController.allProcessedData,
      );
    }

    // Add serial numbers to the data
    final processedData = dataToExport.asMap().entries.map((entry) {
      final item = Map<String, dynamic>.from(entry.value);
      item['Sr.No.'] = entry.key + 1;
      return item;
    }).toList();

    if (processedData.isEmpty) {
      // Handle empty data case
      doc.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Center(
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Text(
                    companyName,
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Text(
                    'Stock Report',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Text(
                    'Generated on: $currentDate',
                    style: pw.TextStyle(fontSize: 10),
                  ),
                  pw.SizedBox(height: 30),
                  pw.Text(
                    'No stock data available',
                    style: pw.TextStyle(fontSize: 14),
                  ),
                ],
              ),
            );
          },
        ),
      );
      return doc;
    }

    // Split data into pages
    const itemsPerPage = 25;
    final totalPages = (processedData.length / itemsPerPage).ceil();

    for (var page = 0; page < totalPages; page++) {
      final startIndex = page * itemsPerPage;
      final endIndex = (page + 1) * itemsPerPage;
      final pageData = processedData.sublist(
        startIndex,
        endIndex > processedData.length ? processedData.length : endIndex,
      );

      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4.copyWith(
            marginTop: 1.0 * PdfPageFormat.cm,
            marginBottom: 1.0 * PdfPageFormat.cm,
            marginLeft: 1.0 * PdfPageFormat.cm,
            marginRight: 1.0 * PdfPageFormat.cm,
          ),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Center(
                  child: pw.Text(
                    companyName,
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Center(
                  child: pw.Text(
                    'Stock Report',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Center(
                  child: pw.Text(
                    'Generated on: $currentDate',
                    style: pw.TextStyle(fontSize: 9),
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Center(
                  child: pw.Text(
                    'Page ${page + 1} of $totalPages',
                    style: pw.TextStyle(fontSize: 9),
                  ),
                ),
                pw.SizedBox(height: 15),

                // Create table
                _buildPdfTable(pageData, startIndex),

                // Footer with total stock on last page
                if (page == totalPages - 1) ...[
                  pw.SizedBox(height: 15),
                  pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.Text(
                      'Total Stock: ${NumberFormat('#,##0.##').format(stockReportController.totalCurrentStock.value)}',
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      );
    }

    return doc;
  }

  // Helper method to build PDF table manually
  // Update the _buildPdfTable method in Stock_screen.dart
  pw.Widget _buildPdfTable(
    List<Map<String, dynamic>> pageData,
    int startIndex,
  ) {
    return pw.Table(
      border: pw.TableBorder.all(width: 0.5),
      columnWidths: {
        0: pw.FlexColumnWidth(0.5), // Sr. No.
        1: pw.FlexColumnWidth(1.2), // Item Code
        2: pw.FlexColumnWidth(2.0), // Item Name
        3: pw.FlexColumnWidth(1.0), // Batch No
        4: pw.FlexColumnWidth(1.0), // Package
        5: pw.FlexColumnWidth(1.0), // Current Stock
        6: pw.FlexColumnWidth(0.8), // Type
        7: pw.FlexColumnWidth(1.0), // Cash Trading Price
        8: pw.FlexColumnWidth(1.0), // Credit Trading Price
        9: pw.FlexColumnWidth(1.0), // Cash Wholesale Price
        10: pw.FlexColumnWidth(1.0), // Credit Wholesale Price
      },
      children: [
        // Table header
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            pw.Padding(
              padding: pw.EdgeInsets.all(4),
              child: pw.Text(
                'Sr.',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                ),
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(4),
              child: pw.Text(
                'Item Code',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                ),
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(4),
              child: pw.Text(
                'Item Name',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                ),
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(4),
              child: pw.Text(
                'Batch No',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                ),
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(4),
              child: pw.Text(
                'Package',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                ),
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(4),
              child: pw.Text(
                'Current Stock',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                ),
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(4),
              child: pw.Text(
                'Type',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                ),
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(4),
              child: pw.Text(
                'Cash Trading',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                ),
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(4),
              child: pw.Text(
                'Credit Trading',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                ),
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(4),
              child: pw.Text(
                'Cash Wholesale',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                ),
              ),
            ),
            pw.Padding(
              padding: pw.EdgeInsets.all(4),
              child: pw.Text(
                'Credit Wholesale',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                ),
              ),
            ),
          ],
        ),
        // Table rows
        ...pageData.map((item) {
          return pw.TableRow(
            children: [
              pw.Padding(
                padding: pw.EdgeInsets.all(4),
                child: pw.Text(
                  '${item['Sr.No.']}',
                  style: pw.TextStyle(fontSize: 8),
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.all(4),
                child: pw.Text(
                  item['Item Code']?.toString() ?? '',
                  style: pw.TextStyle(fontSize: 8),
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.all(4),
                child: pw.Text(
                  item['Item Name']?.toString() ?? '',
                  style: pw.TextStyle(fontSize: 8),
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.all(4),
                child: pw.Text(
                  item['Batch No']?.toString() ?? '',
                  style: pw.TextStyle(fontSize: 8),
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.all(4),
                child: pw.Text(
                  item['Package']?.toString() ?? '',
                  style: pw.TextStyle(fontSize: 8),
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.all(4),
                child: pw.Text(
                  NumberFormat('#,##0.##').format(item['Current Stock'] ?? 0.0),
                  style: pw.TextStyle(fontSize: 8),
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.all(4),
                child: pw.Text(
                  item['Type']?.toString() ?? '',
                  style: pw.TextStyle(fontSize: 8),
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.all(4),
                child: pw.Text(
                 NumberFormat('#,##0').format(item['Cash Trading Price'] ?? 0.0), 
                  style: pw.TextStyle(fontSize: 8),
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.all(4),
                child: pw.Text(
                 NumberFormat(
                    '#,##0',
                  ).format(item['Credit Trading Price'] ?? 0.0),
                  style: pw.TextStyle(fontSize: 8),
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.all(4),
                child: pw.Text(
                  NumberFormat(
                    '#,##0',
                  ).format(item['Cash Wholesale Price'] ?? 0.0),
                  style: pw.TextStyle(fontSize: 8),
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.all(4),
                child: pw.Text(
                  NumberFormat(
                    '#,##0',
                  ).format(item['Credit Wholesale Price'] ?? 0.0),
                  style: pw.TextStyle(fontSize: 8),
                ),
              ),
            ],
          );
        }).toList(),
      ],
    );
  }

  Future<void> _previewPdf() async {
    try {
      Get.dialog(
        Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final doc = await _generatePdf();
      Get.back(); // Close loading dialog

      await Printing.layoutPdf(onLayout: (format) => doc.save());
    } catch (e) {
      Get.back(); // Close loading dialog if still open
      Get.snackbar('Error', 'Failed to preview PDF: $e');
    }
  }

  Future<void> _sharePdf() async {
    try {
      final doc = await _generatePdf();
      final bytes = await doc.save();

      final tempDir = await getTemporaryDirectory();
      final file = File(
        '${tempDir.path}/stock_report_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      await file.writeAsBytes(bytes);

      await Share.shareXFiles([
        XFile(file.path),
      ], text: 'Stock Report from ${companyController.companyName.value}');
    } catch (e) {
      Get.snackbar('Error', 'Failed to share PDF: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color onSurfaceColor = Theme.of(context).colorScheme.onSurface;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: CustomAppBar(
          title: const Text('Stock Report'),
          actions: [
            // PDF Preview Button
            IconButton(
              icon: const Icon(Icons.preview, color: Colors.white),
              onPressed: stockReportController.allProcessedData.isEmpty
                  ? null
                  : () => _previewPdf(),
              tooltip: 'Preview PDF',
            ),

            // PDF Share Button
            IconButton(
              icon: const Icon(Icons.share, color: Colors.white),
              onPressed: () => _sharePdf(),
              tooltip: 'Share PDF',
            ),

            Obx(
              () => IconButton(
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: stockReportController.isLoading.value
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.refresh, color: Colors.white),
                ),
                onPressed: stockReportController.isLoading.value
                    ? null
                    : () async {
                        await stockReportController.refreshData();
                      },
              ),
            ),
          ],
        ),
        body: _buildBody(context, onSurfaceColor),
      ),
    );
  }

  Widget _buildBody(BuildContext context, Color onSurfaceColor) {
    return Obx(() {
      if (stockReportController.isRefreshing.value) {
        return Column(
          children: [
            const LinearProgressIndicator(),
            Expanded(
              child: _ContentBody(
                controller: stockReportController,
                searchController: searchController,
                searchFocusNode: searchFocusNode,
              ),
            ),
          ],
        );
      }

      return _initialLoadCompleted
          ? _ContentBody(
              controller: stockReportController,
              searchController: searchController,
              searchFocusNode: searchFocusNode,
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 20),
                  Text(
                    'Initializing stock data...',
                    style: TextStyle(color: onSurfaceColor),
                  ),
                ],
              ),
            );
    });
  }
}

class _ContentBody extends StatelessWidget {
  final StockReportController controller;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;

  const _ContentBody({
    required this.controller,
    required this.searchController,
    required this.searchFocusNode,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await controller.refreshData();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: RoundedSearchField(
                controller: searchController,
                focusNode: searchFocusNode,
                text: "Search By Item Code or Item Name...",
                onClear: () {
                  searchController.clear();
                  controller.searchQuery.value = '';
                  searchFocusNode.unfocus();
                },
                hintText: '',
              ),
            ),

            // Last updated indicator
            _buildLastUpdatedIndicator(context, controller),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 4.0,
              ),
              child: _buildSortOptions(context, controller),
            ),
            const SizedBox(height: 10),

            Obx(() {
              if (controller.isLoading.value) {
                return Center(
                  child: DotsWaveLoadingText(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                );
              }

              if (controller.errorMessage.value != null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 40,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Error: ${controller.errorMessage.value}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () async {
                            await controller.refreshData();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (controller.totalItems.value == 0) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 50,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No items with stock found or matching search.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              // In the build method of _ContentBody widget, update the CustomPaginatedTable:
              return Container(
                height: MediaQuery.of(context).size.height * 0.6,
                padding: const EdgeInsets.all(8.0),
                child: CustomPaginatedTable(
                  data: controller.currentPageData,
                  columnHeaders: const [
                    'Sr.',
                    'Item Code',
                    'Item Name',
                    'Batch No',
                    'Package',
                    'Current Stock',
                    'Type',
                    'Cash Trading',
                    'Credit Trading',
                    'Cash Wholesale',
                    'Credit Wholesale',
                  ],
                  columnKeys: const [
                    'Sr.No.',
                    'Item Code',
                    'Item Name',
                    'Batch No',
                    'Package',
                    'Current Stock',
                    'Type',
                    'Cash Trading Price',
                    'Credit Trading Price',
                    'Cash Wholesale Price',
                    'Credit Wholesale Price',
                  ],
                  currentPage: controller.currentpage.value,
                  totalPages: controller.totalPages.value,
                  totalItems: controller.totalItems.value,
                  itemsPerPage: controller.itemPerPage.value,
                  availableItemsPerPage: controller.availableItemsPerPage,
                  paginationInfo: controller.getPaginationInfo(),
                  hasNextPage: controller.hasNextpage,
                  hasPreviousPage: controller.hasPreviousPage,
                  isLoading: controller.isLoadingPage.value,
                  onNextPage: controller.nextPage,
                  onPreviousPage: controller.previousPage,
                  onGoToPage: controller.goToPage,
                  onItemsPerPageChanged: controller.setItemsPerPage,
                ),
              );
            }),

            Obx(
              () => Visibility(
                visible:
                    !controller.isLoading.value &&
                    controller.errorMessage.value == null &&
                    controller.totalItems.value > 0,
                child: _buildTotalStockCard(context, controller),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOptions(
    BuildContext context,
    StockReportController controller,
  ) {
    final theme = Theme.of(context);

    return Obx(
      () => Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          ChoiceChip(
            label: const Text('Item Name'),
            selected: controller.sortByColumn.value == 'Item Name',
            onSelected: (selected) => selected
                ? controller.setSortColumn('Item Name')
                : controller.toggleSortOrder(),
            selectedColor: theme.primaryColor,
            labelStyle: TextStyle(
              color: controller.sortByColumn.value == 'Item Name'
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurface,
            ),
            backgroundColor: theme.colorScheme.surfaceVariant,
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Current Stock'),
            selected: controller.sortByColumn.value == 'Current Stock',
            onSelected: (selected) => selected
                ? controller.setSortColumn('Current Stock')
                : controller.toggleSortOrder(),
            selectedColor: theme.primaryColor,
            labelStyle: TextStyle(
              color: controller.sortByColumn.value == 'Current Stock'
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurface,
            ),
            backgroundColor: theme.colorScheme.surfaceVariant,
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(
              controller.sortAscending.value
                  ? Icons.arrow_upward
                  : Icons.arrow_downward,
              color: theme.primaryColor,
            ),
            onPressed: () => controller.toggleSortOrder(),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalStockCard(
    BuildContext context,
    StockReportController controller,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Total Current Stock:',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
          Text(
            NumberFormat('#,##0.##').format(controller.totalCurrentStock.value),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLastUpdatedIndicator(
    BuildContext context,
    StockReportController controller,
  ) {
    return Obx(() {
      if (controller.lastUpdated.value == null) return const SizedBox();

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
        child: Text(
          'Last updated: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(controller.lastUpdated.value!)}',
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
      );
    });
  }
}
