// models/voucher_models.dart
class VoucherPayment {
  final String voucherPaymentNo;
  final DateTime voucherPaymentDate;
  final String drAccountCode;
  final String crAccountCode;
  final double amount;
  final String amountDetails;
  final String paymentType;
  final String bankName;
  final String chequeNo;
  final DateTime? chequeDate;
  final DateTime dateOfEntry;
  final String manualNo;

  VoucherPayment({
    required this.voucherPaymentNo,
    required this.voucherPaymentDate,
    required this.drAccountCode,
    required this.crAccountCode,
    required this.amount,
    required this.amountDetails,
    required this.paymentType,
    required this.bankName,
    required this.chequeNo,
    this.chequeDate,
    required this.dateOfEntry,
    required this.manualNo,
  });

  factory VoucherPayment.fromJson(Map<String, dynamic> json) {
    return VoucherPayment(
      voucherPaymentNo: json['voucherpaymentno']?.toString() ?? '',
      voucherPaymentDate: DateTime.parse(json['voucherpaymentdate']?.toString() ?? DateTime.now().toString()),
      drAccountCode: json['draccountcode']?.toString() ?? '',
      crAccountCode: json['craccountcode']?.toString() ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      amountDetails: json['amountdetails']?.toString() ?? '',
      paymentType: json['paymenttype']?.toString() ?? '',
      bankName: json['bankname']?.toString() ?? '',
      chequeNo: json['chequeno']?.toString() ?? '',
      chequeDate: json['chequedate'] != null ? DateTime.parse(json['chequedate']?.toString() ?? '') : null,
      dateOfEntry: DateTime.parse(json['dateofentry']?.toString() ?? DateTime.now().toString()),
      manualNo: json['manualno']?.toString() ?? '',
    );
  }
}

class VoucherPaymentByCheque extends VoucherPayment {
  final String chequeStatus;
  final DateTime? bankDate;

  VoucherPaymentByCheque({
    required String voucherPaymentNo,
    required DateTime voucherPaymentDate,
    required String drAccountCode,
    required String crAccountCode,
    required double amount,
    required String amountDetails,
    required String paymentType,
    required String bankName,
    required String chequeNo,
    DateTime? chequeDate,
    required DateTime dateOfEntry,
    required String manualNo,
    required this.chequeStatus,
    this.bankDate,
  }) : super(
    voucherPaymentNo: voucherPaymentNo,
    voucherPaymentDate: voucherPaymentDate,
    drAccountCode: drAccountCode,
    crAccountCode: crAccountCode,
    amount: amount,
    amountDetails: amountDetails,
    paymentType: paymentType,
    bankName: bankName,
    chequeNo: chequeNo,
    chequeDate: chequeDate,
    dateOfEntry: dateOfEntry,
    manualNo: manualNo,
  );

  factory VoucherPaymentByCheque.fromJson(Map<String, dynamic> json) {
    return VoucherPaymentByCheque(
      voucherPaymentNo: json['voucherpaymentno']?.toString() ?? '',
      voucherPaymentDate: DateTime.parse(json['voucherpaymentdate']?.toString() ?? DateTime.now().toString()),
      drAccountCode: json['draccountcode']?.toString() ?? '',
      crAccountCode: json['craccountcode']?.toString() ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      amountDetails: json['amountdetails']?.toString() ?? '',
      paymentType: json['paymenttype']?.toString() ?? '',
      bankName: json['bankname']?.toString() ?? '',
      chequeNo: json['chequeno']?.toString() ?? '',
      chequeDate: json['chequedate'] != null ? DateTime.parse(json['chequedate']?.toString() ?? '') : null,
      dateOfEntry: DateTime.parse(json['dateofentry']?.toString() ?? DateTime.now().toString()),
      manualNo: json['manualno']?.toString() ?? '',
      chequeStatus: json['chequestatus']?.toString() ?? '',
      bankDate: json['bankdate'] != null ? DateTime.parse(json['bankdate']?.toString() ?? '') : null,
    );
  }
}

class VoucherReceipt {
  final String voucherReceiptNo;
  final DateTime voucherReceiptDate;
  final String drAccountCode;
  final String crAccountCode;
  final double amount;
  final String amountDetails;
  final String receiptType;
  final String bankName;
  final String chequeNo;
  final DateTime? chequeDate;
  final DateTime dateOfEntry;
  final String manualNo;

  VoucherReceipt({
    required this.voucherReceiptNo,
    required this.voucherReceiptDate,
    required this.drAccountCode,
    required this.crAccountCode,
    required this.amount,
    required this.amountDetails,
    required this.receiptType,
    required this.bankName,
    required this.chequeNo,
    this.chequeDate,
    required this.dateOfEntry,
    required this.manualNo,
  });

  factory VoucherReceipt.fromJson(Map<String, dynamic> json) {
    return VoucherReceipt(
      voucherReceiptNo: json['voucherreceiptno']?.toString() ?? '',
      voucherReceiptDate: DateTime.parse(json['voucherreceiptdate']?.toString() ?? DateTime.now().toString()),
      drAccountCode: json['draccountcode']?.toString() ?? '',
      crAccountCode: json['craccountcode']?.toString() ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      amountDetails: json['amountdetails']?.toString() ?? '',
      receiptType: json['ReceiptType']?.toString() ?? '',
      bankName: json['bankname']?.toString() ?? '',
      chequeNo: json['chequeno']?.toString() ?? '',
      chequeDate: json['chequedate'] != null ? DateTime.parse(json['chequedate']?.toString() ?? '') : null,
      dateOfEntry: DateTime.parse(json['dateofentry']?.toString() ?? DateTime.now().toString()),
      manualNo: json['manualno']?.toString() ?? '',
    );
  }
}

class VoucherReceiptByCheque extends VoucherReceipt {
  final String chequeStatus;
  final DateTime? bankDate;

  VoucherReceiptByCheque({
    required String voucherReceiptNo,
    required DateTime voucherReceiptDate,
    required String drAccountCode,
    required String crAccountCode,
    required double amount,
    required String amountDetails,
    required String receiptType,
    required String bankName,
    required String chequeNo,
    DateTime? chequeDate,
    required DateTime dateOfEntry,
    required String manualNo,
    required this.chequeStatus,
    this.bankDate,
  }) : super(
    voucherReceiptNo: voucherReceiptNo,
    voucherReceiptDate: voucherReceiptDate,
    drAccountCode: drAccountCode,
    crAccountCode: crAccountCode,
    amount: amount,
    amountDetails: amountDetails,
    receiptType: receiptType,
    bankName: bankName,
    chequeNo: chequeNo,
    chequeDate: chequeDate,
    dateOfEntry: dateOfEntry,
    manualNo: manualNo,
  );

  factory VoucherReceiptByCheque.fromJson(Map<String, dynamic> json) {
    return VoucherReceiptByCheque(
      voucherReceiptNo: json['voucherreceiptno']?.toString() ?? '',
      voucherReceiptDate: DateTime.parse(json['voucherreceiptdate']?.toString() ?? DateTime.now().toString()),
      drAccountCode: json['draccountcode']?.toString() ?? '',
      crAccountCode: json['craccountcode']?.toString() ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      amountDetails: json['amountdetails']?.toString() ?? '',
      receiptType: json['receipttype']?.toString() ?? '',
      bankName: json['bankname']?.toString() ?? '',
      chequeNo: json['chequeno']?.toString() ?? '',
      chequeDate: json['chequedate'] != null ? DateTime.parse(json['chequedate']?.toString() ?? '') : null,
      dateOfEntry: DateTime.parse(json['dateofentry']?.toString() ?? DateTime.now().toString()),
      manualNo: json['manualno']?.toString() ?? '',
      chequeStatus: json['chequestatus']?.toString() ?? '',
      bankDate: json['bankdate'] != null ? DateTime.parse(json['bankdate']?.toString() ?? '') : null,
    );
  }
}