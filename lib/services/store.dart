import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class HesabiStore extends ChangeNotifier {
  static const _storageKey = 'hesabi_db_v1';

  bool _loaded = false;
  bool get loaded => _loaded;

  AppSettings settings = const AppSettings();
  List<AppUser> users = [];
  AppUser? currentUser;

  List<Product> products = [];
  List<Party> parties = [];
  List<Invoice> invoices = [];
  List<PaymentRecord> payments = [];
  List<DebtRecord> debts = [];
  List<Expense> expenses = [];
  List<Employee> employees = [];
  List<EmployeeTxn> employeeTxns = [];

  int _seq = 100;
  String _nextId(String prefix) {
    _seq++;
    return '${prefix}_${DateTime.now().millisecondsSinceEpoch}_$_seq';
  }

  String nextInvoiceNumber(InvoiceType type) {
    final prefix = type == InvoiceType.sale ? 'INV' : 'PUR';
    final count = invoices.where((i) => i.type == type).length + 1;
    return '$prefix-${count.toString().padLeft(4, '0')}';
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        _loadFromMap(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        _seedDemoData();
      }
    } else {
      _seedDemoData();
      await _save();
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, exportJson());
  }

  String exportJson() {
    return jsonEncode({
      'settings': settings.toJson(),
      'users': users.map((e) => e.toJson()).toList(),
      'products': products.map((e) => e.toJson()).toList(),
      'parties': parties.map((e) => e.toJson()).toList(),
      'invoices': invoices.map((e) => e.toJson()).toList(),
      'payments': payments.map((e) => e.toJson()).toList(),
      'debts': debts.map((e) => e.toJson()).toList(),
      'expenses': expenses.map((e) => e.toJson()).toList(),
      'employees': employees.map((e) => e.toJson()).toList(),
      'employeeTxns': employeeTxns.map((e) => e.toJson()).toList(),
    });
  }

  Future<bool> importJson(String raw) async {
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      _loadFromMap(map);
      await _save();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  void _loadFromMap(Map<String, dynamic> m) {
    settings = m['settings'] != null
        ? AppSettings.fromJson(m['settings'] as Map<String, dynamic>)
        : const AppSettings();
    users = (m['users'] as List? ?? [])
        .map((e) => AppUser.fromJson(e as Map<String, dynamic>))
        .toList();
    if (users.isEmpty) {
      users = _defaultUsers();
    }
    products = (m['products'] as List? ?? [])
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
    parties = (m['parties'] as List? ?? [])
        .map((e) => Party.fromJson(e as Map<String, dynamic>))
        .toList();
    invoices = (m['invoices'] as List? ?? [])
        .map((e) => Invoice.fromJson(e as Map<String, dynamic>))
        .toList();
    payments = (m['payments'] as List? ?? [])
        .map((e) => PaymentRecord.fromJson(e as Map<String, dynamic>))
        .toList();
    debts = (m['debts'] as List? ?? [])
        .map((e) => DebtRecord.fromJson(e as Map<String, dynamic>))
        .toList();
    expenses = (m['expenses'] as List? ?? [])
        .map((e) => Expense.fromJson(e as Map<String, dynamic>))
        .toList();
    employees = (m['employees'] as List? ?? [])
        .map((e) => Employee.fromJson(e as Map<String, dynamic>))
        .toList();
    employeeTxns = (m['employeeTxns'] as List? ?? [])
        .map((e) => EmployeeTxn.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  List<AppUser> _defaultUsers() => const [
        AppUser(id: 'u_admin', name: 'أحمد (المدير)', pin: '1234', role: UserRole.admin),
        AppUser(id: 'u_acc', name: 'سارة (المحاسب)', pin: '2222', role: UserRole.accountant),
        AppUser(id: 'u_cash', name: 'محمد (الكاشير)', pin: '3333', role: UserRole.cashier),
      ];

  void _seedDemoData() {
    final now = DateTime.now();
    settings = const AppSettings();
    users = _defaultUsers();

    products = [
      const Product(id: 'p1', name: 'بن عربي فاخر 250جم', category: 'مشروبات', sku: 'COF-01', costPrice: 95, sellPrice: 145, quantity: 24, minQuantity: 8, unit: 'عبوة'),
      const Product(id: 'p2', name: 'عسل نحل طبيعي 500جم', category: 'أغذية', sku: 'HNY-02', costPrice: 160, sellPrice: 240, quantity: 3, minQuantity: 6, unit: 'برطمان'),
      const Product(id: 'p3', name: 'زيت زيتون بكر ممتاز', category: 'أغذية', sku: 'OIL-03', costPrice: 220, sellPrice: 310, quantity: 14, minQuantity: 5, unit: 'زجاجة'),
      const Product(id: 'p4', name: 'شاي أخضر بالنعناع', category: 'مشروبات', sku: 'TEA-04', costPrice: 42, sellPrice: 70, quantity: 2, minQuantity: 10, unit: 'علبة'),
      const Product(id: 'p5', name: 'تمر سيوي فاخر 1كجم', category: 'أغذية', sku: 'DAT-05', costPrice: 80, sellPrice: 125, quantity: 18, minQuantity: 6, unit: 'كجم'),
      const Product(id: 'p6', name: 'أكياس تغليف كرافت', category: 'تغليف', sku: 'PKG-06', costPrice: 35, sellPrice: 55, quantity: 4, minQuantity: 10, unit: 'حزمة'),
    ];

    parties = [
      const Party(id: 'c1', name: 'محمود السيد', phone: '01011122334', type: PartyType.customer, openingBalance: 0, notes: 'عميل دائم'),
      const Party(id: 'c2', name: 'كافيه النيل', phone: '01223344556', type: PartyType.customer, openingBalance: 500, notes: 'طلبية أسبوعية'),
      const Party(id: 'c3', name: 'منى عبد الرحمن', phone: '01144556677', type: PartyType.customer, openingBalance: 0),
      const Party(id: 's1', name: 'شركة الخير للتوريدات', phone: '01099887766', type: PartyType.supplier, openingBalance: 0),
      const Party(id: 's2', name: 'مناحل الوادي', phone: '01555667788', type: PartyType.supplier, openingBalance: -1200),
    ];

    invoices = [
      Invoice(
        id: 'inv1',
        number: 'INV-0001',
        type: InvoiceType.sale,
        partyId: 'c2',
        partyName: 'كافيه النيل',
        items: const [
          InvoiceItem(productId: 'p1', name: 'بن عربي فاخر 250جم', quantity: 10, unitPrice: 145, costPrice: 95),
          InvoiceItem(productId: 'p4', name: 'شاي أخضر بالنعناع', quantity: 8, unitPrice: 70, costPrice: 42),
        ],
        discount: 60,
        taxEnabled: false,
        taxRate: 14,
        paidAmount: 1400,
        date: now.subtract(const Duration(days: 2)),
        notes: 'توصيل للمحل',
      ),
      Invoice(
        id: 'inv2',
        number: 'INV-0002',
        type: InvoiceType.sale,
        partyId: 'c1',
        partyName: 'محمود السيد',
        items: const [
          InvoiceItem(productId: 'p2', name: 'عسل نحل طبيعي 500جم', quantity: 3, unitPrice: 240, costPrice: 160),
          InvoiceItem(productId: 'p3', name: 'زيت زيتون بكر ممتاز', quantity: 2, unitPrice: 310, costPrice: 220),
        ],
        paidAmount: 1340,
        date: now.subtract(const Duration(days: 5)),
      ),
      Invoice(
        id: 'inv3',
        number: 'INV-0003',
        type: InvoiceType.sale,
        partyId: 'c3',
        partyName: 'منى عبد الرحمن',
        items: const [
          InvoiceItem(productId: 'p5', name: 'تمر سيوي فاخر 1كجم', quantity: 6, unitPrice: 125, costPrice: 80),
          InvoiceItem(productId: 'p1', name: 'بن عربي فاخر 250جم', quantity: 4, unitPrice: 145, costPrice: 95),
        ],
        taxEnabled: true,
        taxRate: 14,
        paidAmount: 1000,
        date: now.subtract(const Duration(days: 32)),
      ),
      Invoice(
        id: 'inv4',
        number: 'INV-0004',
        type: InvoiceType.sale,
        partyId: null,
        partyName: 'عميل نقدي',
        items: const [
          InvoiceItem(productId: 'p3', name: 'زيت زيتون بكر ممتاز', quantity: 4, unitPrice: 310, costPrice: 220),
        ],
        paidAmount: 1240,
        date: now.subtract(const Duration(days: 63)),
      ),
      Invoice(
        id: 'inv5',
        number: 'PUR-0001',
        type: InvoiceType.purchase,
        partyId: 's1',
        partyName: 'شركة الخير للتوريدات',
        items: const [
          InvoiceItem(productId: 'p1', name: 'بن عربي فاخر 250جم', quantity: 20, unitPrice: 95, costPrice: 95),
        ],
        paidAmount: 1200,
        date: now.subtract(const Duration(days: 8)),
      ),
    ];

    payments = [
      PaymentRecord(
        id: 'pay1',
        partyId: 'c2',
        partyName: 'كافيه النيل',
        isIncoming: true,
        amount: 300,
        date: now.subtract(const Duration(days: 1)),
        method: 'إنستاباي',
        notes: 'دفعة من الحساب',
      ),
      PaymentRecord(
        id: 'pay2',
        partyId: 's2',
        partyName: 'مناحل الوادي',
        isIncoming: false,
        amount: 400,
        date: now.subtract(const Duration(days: 4)),
        method: 'فودافون كاش',
        notes: 'سداد جزء من الرصيد',
      ),
    ];

    debts = [
      DebtRecord(
        id: 'd1',
        title: 'سلفة شخصية لإيجار الشقة',
        personName: 'كريم حسن',
        phone: '01022334455',
        direction: DebtDirection.owedToMe,
        originalAmount: 3000,
        payments: [
          DebtPayment(id: 'dp1', amount: 1000, date: now.subtract(const Duration(days: 10)), notes: 'دفعة أولى'),
        ],
        createdDate: now.subtract(const Duration(days: 28)),
        dueDate: now.subtract(const Duration(days: 3)),
        scope: 'شخصي',
        notes: 'اتفقنا على السداد أول الشهر',
      ),
      DebtRecord(
        id: 'd2',
        title: 'تمويل بضاعة الموسم',
        personName: 'طارق فؤاد',
        phone: '01299001122',
        direction: DebtDirection.iOwe,
        originalAmount: 5000,
        payments: [
          DebtPayment(id: 'dp2', amount: 1500, date: now.subtract(const Duration(days: 6)), notes: 'تحويل بنكي'),
        ],
        createdDate: now.subtract(const Duration(days: 20)),
        dueDate: now.add(const Duration(days: 14)),
        scope: 'مشروع',
        notes: 'سداد الباقي على قسطين',
      ),
      DebtRecord(
        id: 'd3',
        title: 'قسط جهاز لابتوب',
        personName: 'متجر تك زون',
        phone: '01100998877',
        direction: DebtDirection.iOwe,
        originalAmount: 2400,
        createdDate: now.subtract(const Duration(days: 15)),
        dueDate: now.add(const Duration(days: 5)),
        scope: 'شخصي',
      ),
      DebtRecord(
        id: 'd4',
        title: 'حساب تغليف آجل',
        personName: 'وليد سالم',
        phone: '01055443322',
        direction: DebtDirection.owedToMe,
        originalAmount: 1850,
        createdDate: now.subtract(const Duration(days: 12)),
        dueDate: now.add(const Duration(days: 10)),
        scope: 'مشروع',
      ),
    ];

    expenses = [
      Expense(id: 'e1', title: 'إيجار المخزن الصغير', category: 'إيجار', amount: 1500, date: now.subtract(const Duration(days: 3)), scope: 'مشروع'),
      Expense(id: 'e2', title: 'شحن وتوصيل أوردرات', category: 'شحن', amount: 320, date: now.subtract(const Duration(days: 1)), scope: 'مشروع'),
      Expense(id: 'e3', title: 'فاتورة كهرباء وإنترنت', category: 'فواتير', amount: 480, date: now.subtract(const Duration(days: 7)), scope: 'شخصي'),
      Expense(id: 'e4', title: 'مصاريف بيت ومشتريات', category: 'معيشة', amount: 950, date: now.subtract(const Duration(days: 4)), scope: 'شخصي'),
      Expense(id: 'e5', title: 'إعلان فيسبوك ممول', category: 'تسويق', amount: 600, date: now.subtract(const Duration(days: 35)), scope: 'مشروع'),
      Expense(id: 'e6', title: 'صيانة ومستلزمات', category: 'صيانة', amount: 270, date: now.subtract(const Duration(days: 65)), scope: 'مشروع'),
    ];

    employees = [
      const Employee(id: 'emp1', name: 'علي مصطفى', jobTitle: 'مندوب توصيل', phone: '01066778899', baseSalary: 4500),
      const Employee(id: 'emp2', name: 'هبة إبراهيم', jobTitle: 'مسؤولة مبيعات', phone: '01233221100', baseSalary: 5200),
    ];

    employeeTxns = [
      EmployeeTxn(id: 'et1', employeeId: 'emp1', type: EmployeeTxnType.custody, amount: 1000, date: now.subtract(const Duration(days: 6)), notes: 'عُهدة بنزين وتحصيل'),
      EmployeeTxn(id: 'et2', employeeId: 'emp1', type: EmployeeTxnType.custodyReturn, amount: 350, date: now.subtract(const Duration(days: 2)), notes: 'تسوية جزء من العُهدة'),
      EmployeeTxn(id: 'et3', employeeId: 'emp1', type: EmployeeTxnType.advance, amount: 500, date: now.subtract(const Duration(days: 4)), notes: 'سلفة منتصف الشهر'),
      EmployeeTxn(id: 'et4', employeeId: 'emp2', type: EmployeeTxnType.salary, amount: 5200, date: now.subtract(const Duration(days: 5)), notes: 'مرتب الشهر الماضي'),
    ];
  }

  // ===== Auth =====
  bool loginWithPin(String pin) {
    final found = users.where((u) => u.pin == pin).toList();
    if (found.isEmpty) return false;
    currentUser = found.first;
    notifyListeners();
    return true;
  }

  void loginAs(AppUser user) {
    currentUser = user;
    notifyListeners();
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  UserRole get role => currentUser?.role ?? UserRole.admin;

  // ===== Users =====
  Future<void> addUser(String name, String pin, UserRole role) async {
    users.add(AppUser(id: _nextId('u'), name: name, pin: pin, role: role));
    await _save();
    notifyListeners();
  }

  Future<void> deleteUser(String id) async {
    if (users.length <= 1) return;
    users.removeWhere((u) => u.id == id);
    await _save();
    notifyListeners();
  }

  // ===== Settings =====
  Future<void> updateSettings(AppSettings updated) async {
    settings = updated;
    await _save();
    notifyListeners();
  }

  Future<void> resetAllData({bool withDemo = false}) async {
    if (withDemo) {
      _seedDemoData();
    } else {
      products = [];
      parties = [];
      invoices = [];
      payments = [];
      debts = [];
      expenses = [];
      employees = [];
      employeeTxns = [];
    }
    await _save();
    notifyListeners();
  }

  // ===== Products / Inventory =====
  List<Product> get lowStockProducts => products.where((p) => p.isLowStock).toList();

  Future<void> upsertProduct(Product p) async {
    final idx = products.indexWhere((x) => x.id == p.id);
    if (idx >= 0) {
      products[idx] = p;
    } else {
      products.add(p);
    }
    await _save();
    notifyListeners();
  }

  Product newProduct({
    required String name,
    required String category,
    String sku = '',
    required double costPrice,
    required double sellPrice,
    required double quantity,
    double minQuantity = 5,
    String unit = 'قطعة',
  }) =>
      Product(
        id: _nextId('p'),
        name: name,
        category: category,
        sku: sku,
        costPrice: costPrice,
        sellPrice: sellPrice,
        quantity: quantity,
        minQuantity: minQuantity,
        unit: unit,
      );

  Future<void> adjustStock(String productId, double delta) async {
    final idx = products.indexWhere((p) => p.id == productId);
    if (idx < 0) return;
    final nextQty = (products[idx].quantity + delta).clamp(0.0, 999999.0);
    products[idx] = products[idx].copyWith(quantity: nextQty);
    await _save();
    notifyListeners();
  }

  Future<void> deleteProduct(String id) async {
    products.removeWhere((p) => p.id == id);
    await _save();
    notifyListeners();
  }

  // ===== Parties =====
  Future<void> addParty({
    required String name,
    required String phone,
    required PartyType type,
    double openingBalance = 0,
    String notes = '',
  }) async {
    parties.add(Party(
      id: _nextId(type == PartyType.customer ? 'c' : 's'),
      name: name,
      phone: phone,
      type: type,
      openingBalance: openingBalance,
      notes: notes,
    ));
    await _save();
    notifyListeners();
  }

  Future<void> deleteParty(String id) async {
    parties.removeWhere((p) => p.id == id);
    await _save();
    notifyListeners();
  }

  /// Positive = party owes US (عليه لنا). Negative = we owe party (له علينا).
  double partyBalance(String partyId) {
    final party = parties.firstWhere((p) => p.id == partyId);
    double bal = party.openingBalance;
    for (final inv in invoices.where((i) => i.partyId == partyId)) {
      if (inv.type == InvoiceType.sale) {
        bal += inv.total - inv.paidAmount;
      } else {
        bal -= inv.total - inv.paidAmount;
      }
    }
    for (final pay in payments.where((p) => p.partyId == partyId)) {
      bal += pay.isIncoming ? -pay.amount : pay.amount;
    }
    return bal;
  }

  List<StatementLine> partyStatement(String partyId) {
    final party = parties.firstWhere((p) => p.id == partyId);
    final entries = <Map<String, dynamic>>[];

    for (final inv in invoices.where((i) => i.partyId == partyId)) {
      if (inv.type == InvoiceType.sale) {
        entries.add({
          'date': inv.date,
          'desc': 'فاتورة بيع ${inv.number}',
          'debit': inv.total,
          'credit': inv.paidAmount,
        });
      } else {
        entries.add({
          'date': inv.date,
          'desc': 'فاتورة شراء ${inv.number}',
          'debit': inv.paidAmount,
          'credit': inv.total,
        });
      }
    }
    for (final pay in payments.where((p) => p.partyId == partyId)) {
      entries.add({
        'date': pay.date,
        'desc': '${pay.isIncoming ? 'سند قبض' : 'سند صرف'} (${pay.method})${pay.notes.isNotEmpty ? ' - ${pay.notes}' : ''}',
        'debit': pay.isIncoming ? 0.0 : pay.amount,
        'credit': pay.isIncoming ? pay.amount : 0.0,
      });
    }

    entries.sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));
    double running = party.openingBalance;
    final lines = <StatementLine>[];
    if (party.openingBalance != 0) {
      lines.add(StatementLine(
        date: DateTime(2025, 1, 1),
        description: 'رصيد افتتاحي',
        debit: party.openingBalance > 0 ? party.openingBalance : 0,
        credit: party.openingBalance < 0 ? -party.openingBalance : 0,
        balanceAfter: running,
      ));
    }
    for (final e in entries) {
      final debit = e['debit'] as double;
      final credit = e['credit'] as double;
      running += debit - credit;
      lines.add(StatementLine(
        date: e['date'] as DateTime,
        description: e['desc'] as String,
        debit: debit,
        credit: credit,
        balanceAfter: running,
      ));
    }
    return lines;
  }

  Future<void> addPayment({
    required String partyId,
    required bool isIncoming,
    required double amount,
    required String method,
    String notes = '',
  }) async {
    final party = parties.firstWhere((p) => p.id == partyId);
    payments.insert(
      0,
      PaymentRecord(
        id: _nextId('pay'),
        partyId: partyId,
        partyName: party.name,
        isIncoming: isIncoming,
        amount: amount,
        date: DateTime.now(),
        method: method,
        notes: notes,
      ),
    );
    await _save();
    notifyListeners();
  }

  // ===== Invoices =====
  Future<Invoice> addInvoice({
    required InvoiceType type,
    String? partyId,
    required String partyName,
    required List<InvoiceItem> items,
    double discount = 0,
    required bool taxEnabled,
    required double taxRate,
    required double paidAmount,
    String notes = '',
  }) async {
    final inv = Invoice(
      id: _nextId('inv'),
      number: nextInvoiceNumber(type),
      type: type,
      partyId: partyId,
      partyName: partyName,
      items: items,
      discount: discount,
      taxEnabled: taxEnabled,
      taxRate: taxRate,
      paidAmount: paidAmount,
      date: DateTime.now(),
      notes: notes,
      createdBy: currentUser?.name ?? 'المدير',
    );
    invoices.insert(0, inv);

    // Update inventory quantities automatically
    for (final item in items) {
      final idx = products.indexWhere((p) => p.id == item.productId);
      if (idx >= 0) {
        final cur = products[idx];
        final delta = type == InvoiceType.sale ? -item.quantity : item.quantity;
        final nextQty = (cur.quantity + delta).clamp(0.0, 999999.0);
        products[idx] = cur.copyWith(
          quantity: nextQty,
          costPrice: type == InvoiceType.purchase ? item.unitPrice : cur.costPrice,
        );
      }
    }
    await _save();
    notifyListeners();
    return inv;
  }

  Future<void> deleteInvoice(String id) async {
    invoices.removeWhere((i) => i.id == id);
    await _save();
    notifyListeners();
  }

  // ===== Debts =====
  double get totalReceivables => debts
      .where((d) => d.direction == DebtDirection.owedToMe && !d.isSettled)
      .fold(0, (s, d) => s + d.remaining);

  double get totalPayables => debts
      .where((d) => d.direction == DebtDirection.iOwe && !d.isSettled)
      .fold(0, (s, d) => s + d.remaining);

  List<DebtRecord> get overdueDebts => debts.where((d) => d.isOverdue).toList();

  Future<void> addDebt({
    required String title,
    required String personName,
    String phone = '',
    required DebtDirection direction,
    required double amount,
    required DateTime dueDate,
    String scope = 'شخصي',
    String notes = '',
  }) async {
    debts.insert(
      0,
      DebtRecord(
        id: _nextId('d'),
        title: title,
        personName: personName,
        phone: phone,
        direction: direction,
        originalAmount: amount,
        createdDate: DateTime.now(),
        dueDate: dueDate,
        scope: scope,
        notes: notes,
      ),
    );
    await _save();
    notifyListeners();
  }

  Future<void> addDebtPayment(String debtId, double amount, {String notes = ''}) async {
    final idx = debts.indexWhere((d) => d.id == debtId);
    if (idx < 0) return;
    final old = debts[idx];
    debts[idx] = DebtRecord(
      id: old.id,
      title: old.title,
      personName: old.personName,
      phone: old.phone,
      direction: old.direction,
      originalAmount: old.originalAmount,
      payments: [
        ...old.payments,
        DebtPayment(id: _nextId('dp'), amount: amount, date: DateTime.now(), notes: notes),
      ],
      createdDate: old.createdDate,
      dueDate: old.dueDate,
      scope: old.scope,
      notes: old.notes,
    );
    await _save();
    notifyListeners();
  }

  Future<void> deleteDebt(String id) async {
    debts.removeWhere((d) => d.id == id);
    await _save();
    notifyListeners();
  }

  // ===== Expenses =====
  Future<void> addExpense({
    required String title,
    required String category,
    required double amount,
    required String scope,
    String notes = '',
  }) async {
    expenses.insert(
      0,
      Expense(
        id: _nextId('e'),
        title: title,
        category: category,
        amount: amount,
        date: DateTime.now(),
        scope: scope,
        notes: notes,
      ),
    );
    await _save();
    notifyListeners();
  }

  Future<void> deleteExpense(String id) async {
    expenses.removeWhere((e) => e.id == id);
    await _save();
    notifyListeners();
  }

  // ===== Employees =====
  Future<void> addEmployee({
    required String name,
    required String jobTitle,
    required String phone,
    required double baseSalary,
  }) async {
    employees.add(Employee(
      id: _nextId('emp'),
      name: name,
      jobTitle: jobTitle,
      phone: phone,
      baseSalary: baseSalary,
    ));
    await _save();
    notifyListeners();
  }

  Future<void> addEmployeeTxn({
    required String employeeId,
    required EmployeeTxnType type,
    required double amount,
    String notes = '',
  }) async {
    employeeTxns.insert(
      0,
      EmployeeTxn(
        id: _nextId('et'),
        employeeId: employeeId,
        type: type,
        amount: amount,
        date: DateTime.now(),
        notes: notes,
      ),
    );
    await _save();
    notifyListeners();
  }

  double employeeCustodyBalance(String empId) {
    double bal = 0;
    for (final t in employeeTxns.where((x) => x.employeeId == empId)) {
      if (t.type == EmployeeTxnType.custody) bal += t.amount;
      if (t.type == EmployeeTxnType.custodyReturn) bal -= t.amount;
    }
    return bal;
  }

  double employeeAdvanceBalance(String empId) => employeeTxns
      .where((x) => x.employeeId == empId && x.type == EmployeeTxnType.advance)
      .fold(0, (s, t) => s + t.amount);

  double employeeSalariesPaid(String empId) => employeeTxns
      .where((x) => x.employeeId == empId && x.type == EmployeeTxnType.salary)
      .fold(0, (s, t) => s + t.amount);

  // ===== Financial Metrics & Reports =====
  double get totalSales => invoices
      .where((i) => i.type == InvoiceType.sale)
      .fold(0, (s, i) => s + i.total);

  double get totalPurchases => invoices
      .where((i) => i.type == InvoiceType.purchase)
      .fold(0, (s, i) => s + i.total);

  double get grossProfit => invoices
      .where((i) => i.type == InvoiceType.sale)
      .fold(0, (s, i) => s + i.profit);

  double totalExpenses({String? scope}) => expenses
      .where((e) => scope == null || e.scope == scope)
      .fold(0, (s, e) => s + e.amount);

  double get totalSalaries => employeeTxns
      .where((t) => t.type == EmployeeTxnType.salary)
      .fold(0, (s, t) => s + t.amount);

  double get netProfit => grossProfit - totalExpenses(scope: 'مشروع') - totalSalaries;

  double get cashInHand {
    final salesPaid = invoices
        .where((i) => i.type == InvoiceType.sale)
        .fold(0.0, (s, i) => s + i.paidAmount);
    final purPaid = invoices
        .where((i) => i.type == InvoiceType.purchase)
        .fold(0.0, (s, i) => s + i.paidAmount);
    final payIn = payments.where((p) => p.isIncoming).fold(0.0, (s, p) => s + p.amount);
    final payOut = payments.where((p) => !p.isIncoming).fold(0.0, (s, p) => s + p.amount);
    final exp = totalExpenses();
    final sal = employeeTxns.fold(0.0, (s, t) {
      if (t.type == EmployeeTxnType.custodyReturn) return s - t.amount;
      return s + t.amount;
    });
    return salesPaid + payIn - purPaid - payOut - exp - sal;
  }

  List<MonthlySummary> monthlyChartData({int months = 6}) {
    const monthNames = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    final now = DateTime.now();
    final result = <MonthlySummary>[];
    for (int offset = months - 1; offset >= 0; offset--) {
      final dt = DateTime(now.year, now.month - offset, 1);
      final sales = invoices
          .where((i) =>
              i.type == InvoiceType.sale &&
              i.date.year == dt.year &&
              i.date.month == dt.month)
          .fold(0.0, (s, i) => s + i.total);
      final gp = invoices
          .where((i) =>
              i.type == InvoiceType.sale &&
              i.date.year == dt.year &&
              i.date.month == dt.month)
          .fold(0.0, (s, i) => s + i.profit);
      final exp = expenses
          .where((e) => e.date.year == dt.year && e.date.month == dt.month)
          .fold(0.0, (s, e) => s + e.amount);
      result.add(MonthlySummary(
        label: monthNames[dt.month - 1],
        sales: sales,
        expenses: exp,
        profit: gp - exp,
      ));
    }
    return result;
  }

  Map<String, double> expenseBreakdown({String? scope}) {
    final map = <String, double>{};
    for (final e in expenses.where((e) => scope == null || e.scope == scope)) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return map;
  }
}
