import 'dart:developer';

class ItemDetail {
  final String itemcode;
  final String batchno;
  final String packing;
  final String cmbunit;
  final double currentstock;
  final double purchasePrice;
  final double cashTradingPrice;        // Changed from int to double
  final double creditTradingPrice;      // Changed from int to double
  final double cashWholesalePrice;      // Changed from int to double
  final double creditWholesalePrice;    // Changed from int to double

  ItemDetail({
    required this.itemcode,
    required this.batchno,
    required this.cmbunit,
    required this.currentstock,
    required this.packing,
    required this.purchasePrice,
    required this.cashTradingPrice,     // Changed from int to double
    required this.creditTradingPrice,   // Changed from int to double
    required this.cashWholesalePrice,   // Changed from int to double
    required this.creditWholesalePrice, // Changed from int to double
  });

  factory ItemDetail.fromJson(Map<String, dynamic> json) {
    String unit = json['cmb_unit']?.toString().trim() ?? json['unit']?.toString().trim() ?? '';

    if (unit.isEmpty) {
      unit = json['itemunit']?.toString().trim() ?? '';
    }

    if (unit.isEmpty) {
      unit = json['cmbunit']?.toString().trim() ?? '';
    }

    // Enhanced price field extraction with multiple possible field names
    dynamic extractPriceValue(List<String> possibleKeys) {
      for (String key in possibleKeys) {
        final value = json[key];
        if (value != null) {
          // Debug logging for specific items
          if (json['itemcode']?.toString() == '2512' || 
              json['itemcode']?.toString() == '2513' || 
              json['itemcode']?.toString() == '2501') {
            log('DEBUG Price extraction - Key: $key, Value: $value (type: ${value.runtimeType})');
          }
          return value;
        }
      }
      return 0.0; // Default value if no field found
    }

    // Try multiple possible field names for each price type
    final cashTradingPriceValue = extractPriceValue([
      'cashtradindprice', 
      'cashtradingprice',
      'cash_trading_price',
      'cashTradingPrice'
    ]);

    final creditTradingPriceValue = extractPriceValue([
      'credittradindprice',
      'credittradingprice', 
      'credit_trading_price',
      'creditTradingPrice'
    ]);

    final cashWholesalePriceValue = extractPriceValue([
      'cashwholesaleprice',
      'cash_wholesale_price',
      'cashWholesalePrice'
    ]);

    final creditWholesalePriceValue = extractPriceValue([
      'creditwholesaleprice',
      'credit_wholesale_price', 
      'creditWholesalePrice'
    ]);

    return ItemDetail(
      itemcode: json['itemcode']?.toString().trim() ?? '',
      batchno: json["batchno"]?.toString().trim() ?? '',
      packing: json['txt_pkg']?.toString().trim() ?? json['packing']?.toString().trim() ?? '',
      cmbunit: unit,
      currentstock: double.tryParse(json['currentstock']?.toString() ?? '0') ?? 0.0,
      purchasePrice: double.tryParse(json['purchaseprice']?.toString() ?? '0') ?? 0.0,
      cashTradingPrice: double.tryParse(cashTradingPriceValue?.toString() ?? '0') ?? 0.0,      // Changed to double
      creditTradingPrice: double.tryParse(creditTradingPriceValue?.toString() ?? '0') ?? 0.0,  // Changed to double
      cashWholesalePrice: double.tryParse(cashWholesalePriceValue?.toString() ?? '0') ?? 0.0,  // Changed to double
      creditWholesalePrice: double.tryParse(creditWholesalePriceValue?.toString() ?? '0') ?? 0.0, // Changed to double
    );
  }

  Map<String, dynamic> toJson() => {
    'itemcode': itemcode,
    'batchno': batchno,
    'packing': packing,
    'cmbunit': cmbunit,
    'currentstock': currentstock,
    'purchaseprice': purchasePrice,
    'cashtradindprice': cashTradingPrice,
    'credittradindprice': creditTradingPrice,
    'cashwholesaleprice': cashWholesalePrice,
    'creditwholesaleprice': creditWholesalePrice,
  };
}