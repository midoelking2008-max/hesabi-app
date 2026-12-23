enum UserRole { admin, accountant, cashier }

extension UserRoleExt on UserRole {
  String get label {
    switch (this) {
      case UserRole.admin:
        return 'مدير';
      case UserRole.accountant:
        return 'محاسب';
      case UserRole.cashier:
        return 'كاشير';
    }
  }

  String get description {
    switch (this) {
      case UserRole.admin:
        return 'صلاحيات كاملة لكل الأقسام والإعدادات';
      case UserRole.accountant:
        return 'الفواتير، التقارير، العملاء، المديونيات والمصاريف';
      case UserRole.cashier:
        return 'إصدار فواتير البيع وتحصيل الدفعات فقط';
    }
  }

  bool get canManageUsers => this == UserRole.admin;
  bool get canManageSettings => this == UserRole.admin;
  bool get canDelete => this == UserRole.admin;
  bool get canViewProfits => this != UserRole.cashier;
  bool get canEditInventory => this != UserRole.cashier;
  bool get canManageEmployees => this == UserRole.admin || this == UserRole.accountant;
  bool get canManageDebts => this != UserRole.cashier;
  bool get canCreatePurchase => this != UserRole.cashier;
}

class AppUser {
  final String id;
  final String name;
  final String pin;
  final UserRole role;

  const AppUser({
    required this.id,
    required this.name,
    required this.pin,
    required this.role,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'pin': pin,
        'role': role.name,
      };

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as String,
        name: j['name'] as String,
        pin: j['pin'] as String,
        role: UserRole.values.firstWhere(
          (e) => e.name == j['role'],
          orElse: () => UserRole.cashier,
        ),
      );
}

class Product {
  final String id;
  final String name;
  final String category;
  final String sku;
  final double costPrice;
  final double sellPrice;
  final double quantity;
  final double minQuantity;
  final String unit;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    this.sku = '',
    required this.costPrice,
    required this.sellPrice,
    required this.quantity,
    this.minQuantity = 5,
    this.unit = 'قطعة',
  });

  bool get isLowStock => quantity <= minQuantity;

  Product copyWith({
    String? name,
    String? category,
    String? sku,
    double? costPrice,
    double? sellPrice,
    double? quantity,
    double? minQuantity,
    String? unit,
  }) =>
      Product(
        id: id,
        name: name ?? this.name,
        category: category ?? this.category,
        sku: sku ?? this.sku,
        costPrice: costPrice ?? this.costPrice,
        sellPrice: sellPrice ?? this.sellPrice,
        quantity: quantity ?? this.quantity,
        minQuantity: minQuantity ?? this.minQuantity,
        unit: unit ?? this.unit,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'sku': sku,
        'costPrice': costPrice,
        'sellPrice': sellPrice,
        'quantity': quantity,
        'minQuantity': minQuantity,
        'unit': unit,
      };

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'] as String,
        name: j['name'] as String,
        category: (j['category'] ?? 'عام') as String,
        sku: (j['sku'] ?? '') as String,
        costPrice: (j['costPrice'] as num).toDouble(),
        sellPrice: (j['sellPrice'] as num).toDouble(),
        quantity: (j['quantity'] as num).toDouble(),
        minQuantity: (j['minQuantity'] as num? ?? 5).toDouble(),
        unit: (j['unit'] ?? 'قطعة') as String,
      );
}

enum PartyType { customer, supplier }

class Party {
  final String id;
  final String name;
  final String phone;
  final PartyType type;
  final double openingBalance;
  final String notes;

  const Party({
    required this.id,
    required this.name,
    required this.phone,
    required this.type,
    this.openingBalance = 0,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'type': type.name,
        'openingBalance': openingBalance,
        'notes': notes,
      };

  factory Party.fromJson(Map<String, dynamic> j) => Party(
        id: j['id'] as String,
        name: j['name'] as String,
        phone: (j['phone'] ?? '') as String,
        type: PartyType.values.firstWhere(
          (e) => e.name == j['type'],
          orElse: () => PartyType.customer,
        ),
        openingBalance: (j['openingBalance'] as num? ?? 0).toDouble(),
        notes: (j['notes'] ?? '') as String,
      );
}

class InvoiceItem {
  final String productId;
  final String name;
  final double quantity;
  final double unitPrice;
  final double costPrice;

  const InvoiceItem({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.costPrice,
  });

  double get total => quantity * unitPrice;
  double get profit => (unitPrice - costPrice) * quantity;

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'name': name,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'costPrice': costPrice,
      };

  factory InvoiceItem.fromJson(Map<String, dynamic> j) => InvoiceItem(
        productId: j['productId'] as String,
        name: j['name'] as String,
        quantity: (j['quantity'] as num).toDouble(),
        unitPrice: (j['unitPrice'] as num).toDouble(),
        costPrice: (j['costPrice'] as num? ?? 0).toDouble(),
      );
}

enum InvoiceType { sale, purchase }

class Invoice {
  final String id;
  final String number;
  final InvoiceType type;
  final String? partyId;
  final String partyName;
  final List<InvoiceItem> items;
  final double discount;
  final bool taxEnabled;
  final double taxRate;
  final double paidAmount;
  final DateTime date;
  final String notes;
  final String createdBy;

  const Invoice({
    required this.id,
    required this.number,
    required this.type,
    this.partyId,
    required this.partyName,
    required this.items,
    this.discount = 0,
    this.taxEnabled = false,
    this.taxRate = 14,
    required this.paidAmount,
    required this.date,
    this.notes = '',
    this.createdBy = 'المدير',
  });

  double get subtotal => items.fold(0, (s, i) => s + i.total);
  double get afterDiscount => (subtotal - discount).clamp(0, double.infinity);
  double get taxAmount => taxEnabled ? afterDiscount * (taxRate / 100) : 0;
  double get total => afterDiscount + taxAmount;
  double get remaining => (total - paidAmount).clamp(0, double.infinity);
  double get profit =>
      type == InvoiceType.sale ? items.fold(0.0, (s, i) => s + i.profit) - discount : 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'type': type.name,
        'partyId': partyId,
        'partyName': partyName,
        'items': items.map((e) => e.toJson()).toList(),
        'discount': discount,
        'taxEnabled': taxEnabled,
        'taxRate': taxRate,
        'paidAmount': paidAmount,
        'date': date.toIso8601String(),
        'notes': notes,
        'createdBy': createdBy,
      };

  factory Invoice.fromJson(Map<String, dynamic> j) => Invoice(
        id: j['id'] as String,
        number: j['number'] as String,
        type: InvoiceType.values.firstWhere(
          (e) => e.name == j['type'],
          orElse: () => InvoiceType.sale,
        ),
        partyId: j['partyId'] as String?,
        partyName: (j['partyName'] ?? 'عميل نقدي') as String,
        items: (j['items'] as List)
            .map((e) => InvoiceItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        discount: (j['discount'] as num? ?? 0).toDouble(),
        taxEnabled: (j['taxEnabled'] as bool? ?? false),
        taxRate: (j['taxRate'] as num? ?? 14).toDouble(),
        paidAmount: (j['paidAmount'] as num? ?? 0).toDouble(),
        date: DateTime.parse(j['date'] as String),
        notes: (j['notes'] ?? '') as String,
        createdBy: (j['createdBy'] ?? 'المدير') as String,
      );
}

class PaymentRecord {
  final String id;
  final String partyId;
  final String partyName;
  final bool isIncoming; // true: قبض من عميل, false: صرف لمورد
  final double amount;
  final DateTime date;
  final String method;
  final String notes;

  const PaymentRecord({
    required this.id,
    required this.partyId,
    required this.partyName,
    required this.isIncoming,
    required this.amount,
    required this.date,
    this.method = 'كاش',
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'partyId': partyId,
        'partyName': partyName,
        'isIncoming': isIncoming,
        'amount': amount,
        'date': date.toIso8601String(),
        'method': method,
        'notes': notes,
      };

  factory PaymentRecord.fromJson(Map<String, dynamic> j) => PaymentRecord(
        id: j['id'] as String,
        partyId: j['partyId'] as String,
        partyName: j['partyName'] as String,
        isIncoming: j['isIncoming'] as bool,
        amount: (j['amount'] as num).toDouble(),
        date: DateTime.parse(j['date'] as String),
        method: (j['method'] ?? 'كاش') as String,
        notes: (j['notes'] ?? '') as String,
      );
}

enum DebtDirection { owedToMe, iOwe } // ليا عنده / عليّا ليه

class DebtPayment {
  final String id;
  final double amount;
  final DateTime date;
  final String notes;

  const DebtPayment({
    required this.id,
    required this.amount,
    required this.date,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  factory DebtPayment.fromJson(Map<String, dynamic> j) => DebtPayment(
        id: j['id'] as String,
        amount: (j['amount'] as num).toDouble(),
        date: DateTime.parse(j['date'] as String),
        notes: (j['notes'] ?? '') as String,
      );
}

class DebtRecord {
  final String id;
  final String title;
  final String personName;
  final String phone;
  final DebtDirection direction;
  final double originalAmount;
  final List<DebtPayment> payments;
  final DateTime createdDate;
  final DateTime dueDate;
  final String scope; // 'شخصي' or 'مشروع'
  final String notes;

  const DebtRecord({
    required this.id,
    required this.title,
    required this.personName,
    this.phone = '',
    required this.direction,
    required this.originalAmount,
    this.payments = const [],
    required this.createdDate,
    required this.dueDate,
    this.scope = 'شخصي',
    this.notes = '',
  });

  double get paidAmount => payments.fold(0, (s, p) => s + p.amount);
  double get remaining => (originalAmount - paidAmount).clamp(0, double.infinity);
  bool get isSettled => remaining <= 0.01;
  bool get isOverdue => !isSettled && dueDate.isBefore(DateTime.now());
  double get progress =>
      originalAmount <= 0 ? 1 : (paidAmount / originalAmount).clamp(0, 1);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'personName': personName,
        'phone': phone,
        'direction': direction.name,
        'originalAmount': originalAmount,
        'payments': payments.map((e) => e.toJson()).toList(),
        'createdDate': createdDate.toIso8601String(),
        'dueDate': dueDate.toIso8601String(),
        'scope': scope,
        'notes': notes,
      };

  factory DebtRecord.fromJson(Map<String, dynamic> j) => DebtRecord(
        id: j['id'] as String,
        title: j['title'] as String,
        personName: j['personName'] as String,
        phone: (j['phone'] ?? '') as String,
        direction: DebtDirection.values.firstWhere(
          (e) => e.name == j['direction'],
          orElse: () => DebtDirection.owedToMe,
        ),
        originalAmount: (j['originalAmount'] as num).toDouble(),
        payments: (j['payments'] as List? ?? [])
            .map((e) => DebtPayment.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdDate: DateTime.parse(j['createdDate'] as String),
        dueDate: DateTime.parse(j['dueDate'] as String),
        scope: (j['scope'] ?? 'شخصي') as String,
        notes: (j['notes'] ?? '') as String,
      );
}

class Expense {
  final String id;
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  final String scope; // 'شخصي' or 'مشروع'
  final String notes;

  const Expense({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.scope = 'مشروع',
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'amount': amount,
        'date': date.toIso8601String(),
        'scope': scope,
        'notes': notes,
      };

  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
        id: j['id'] as String,
        title: j['title'] as String,
        category: (j['category'] ?? 'عام') as String,
        amount: (j['amount'] as num).toDouble(),
        date: DateTime.parse(j['date'] as String),
        scope: (j['scope'] ?? 'مشروع') as String,
        notes: (j['notes'] ?? '') as String,
      );
}

class Employee {
  final String id;
  final String name;
  final String jobTitle;
  final String phone;
  final double baseSalary;
  final bool active;

  const Employee({
    required this.id,
    required this.name,
    required this.jobTitle,
    this.phone = '',
    required this.baseSalary,
    this.active = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'jobTitle': jobTitle,
        'phone': phone,
        'baseSalary': baseSalary,
        'active': active,
      };

  factory Employee.fromJson(Map<String, dynamic> j) => Employee(
        id: j['id'] as String,
        name: j['name'] as String,
        jobTitle: (j['jobTitle'] ?? '') as String,
        phone: (j['phone'] ?? '') as String,
        baseSalary: (j['baseSalary'] as num).toDouble(),
        active: (j['active'] as bool? ?? true),
      );
}

enum EmployeeTxnType { salary, advance, custody, custodyReturn }

extension EmployeeTxnTypeExt on EmployeeTxnType {
  String get label {
    switch (this) {
      case EmployeeTxnType.salary:
        return 'صرف مرتب';
      case EmployeeTxnType.advance:
        return 'سلفة';
      case EmployeeTxnType.custody:
        return 'صرف عُهدة';
      case EmployeeTxnType.custodyReturn:
        return 'تسوية عُهدة';
    }
  }
}

class EmployeeTxn {
  final String id;
  final String employeeId;
  final EmployeeTxnType type;
  final double amount;
  final DateTime date;
  final String notes;

  const EmployeeTxn({
    required this.id,
    required this.employeeId,
    required this.type,
    required this.amount,
    required this.date,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'employeeId': employeeId,
        'type': type.name,
        'amount': amount,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  factory EmployeeTxn.fromJson(Map<String, dynamic> j) => EmployeeTxn(
        id: j['id'] as String,
        employeeId: j['employeeId'] as String,
        type: EmployeeTxnType.values.firstWhere(
          (e) => e.name == j['type'],
          orElse: () => EmployeeTxnType.salary,
        ),
        amount: (j['amount'] as num).toDouble(),
        date: DateTime.parse(j['date'] as String),
        notes: (j['notes'] ?? '') as String,
      );
}

class AppSettings {
  final String businessName;
  final String businessPhone;
  final String businessAddress;
  final String currency;
  final double defaultTaxRate;
  final bool taxEnabledByDefault;
  final bool darkMode;

  const AppSettings({
    this.businessName = 'حساباتي - مشروعي الصغير',
    this.businessPhone = '01012345678',
    this.businessAddress = 'القاهرة، مصر',
    this.currency = 'ج.م',
    this.defaultTaxRate = 14.0,
    this.taxEnabledByDefault = false,
    this.darkMode = false,
  });

  AppSettings copyWith({
    String? businessName,
    String? businessPhone,
    String? businessAddress,
    String? currency,
    double? defaultTaxRate,
    bool? taxEnabledByDefault,
    bool? darkMode,
  }) =>
      AppSettings(
        businessName: businessName ?? this.businessName,
        businessPhone: businessPhone ?? this.businessPhone,
        businessAddress: businessAddress ?? this.businessAddress,
        currency: currency ?? this.currency,
        defaultTaxRate: defaultTaxRate ?? this.defaultTaxRate,
        taxEnabledByDefault: taxEnabledByDefault ?? this.taxEnabledByDefault,
        darkMode: darkMode ?? this.darkMode,
      );

  Map<String, dynamic> toJson() => {
        'businessName': businessName,
        'businessPhone': businessPhone,
        'businessAddress': businessAddress,
        'currency': currency,
        'defaultTaxRate': defaultTaxRate,
        'taxEnabledByDefault': taxEnabledByDefault,
        'darkMode': darkMode,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        businessName: (j['businessName'] ?? 'حساباتي - مشروعي الصغير') as String,
        businessPhone: (j['businessPhone'] ?? '') as String,
        businessAddress: (j['businessAddress'] ?? '') as String,
        currency: (j['currency'] ?? 'ج.م') as String,
        defaultTaxRate: (j['defaultTaxRate'] as num? ?? 14.0).toDouble(),
        taxEnabledByDefault: (j['taxEnabledByDefault'] as bool? ?? false),
        darkMode: (j['darkMode'] as bool? ?? false),
      );
}

class StatementLine {
  final DateTime date;
  final String description;
  final double debit; // عليه
  final double credit; // له
  final double balanceAfter;

  const StatementLine({
    required this.date,
    required this.description,
    required this.debit,
    required this.credit,
    required this.balanceAfter,
  });
}

class MonthlySummary {
  final String label;
  final double sales;
  final double expenses;
  final double profit;

  const MonthlySummary({
    required this.label,
    required this.sales,
    required this.expenses,
    required this.profit,
  });
}
