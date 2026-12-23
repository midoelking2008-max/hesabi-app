import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../services/pdf_service.dart';
import '../services/store.dart';
import '../theme.dart';

class InvoicesScreen extends StatefulWidget {
  final HesabiStore store;
  const InvoicesScreen({super.key, required this.store});

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  String _filter = 'الكل'; // الكل | مبيعات | مشتريات | آجلة

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final c = store.settings.currency;
    final list = store.invoices.where((inv) {
      if (_filter == 'مبيعات') return inv.type == InvoiceType.sale;
      if (_filter == 'مشتريات') return inv.type == InvoiceType.purchase;
      if (_filter == 'آجلة') return inv.remaining > 0;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('الفواتير')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateInvoice(context),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('فاتورة جديدة', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                for (final f in [
                  'الكل',
                  'مبيعات',
                  if (store.role.canCreatePurchase) 'مشتريات',
                  'آجلة',
                ])
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(f),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('لا توجد فواتير مطابقة'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final inv = list[i];
                      final isSale = inv.type == InvoiceType.sale;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _showInvoiceDetail(context, inv),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor:
                                        (isSale ? AppTheme.primary : AppTheme.accent)
                                            .withValues(alpha: 0.14),
                                    child: Icon(
                                      isSale
                                          ? Icons.trending_up_rounded
                                          : Icons.shopping_cart_rounded,
                                      color: isSale ? AppTheme.primary : AppTheme.accent,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${inv.number} • ${inv.partyName}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w700, fontSize: 14)),
                                        Text(
                                          '${isSale ? 'بيع' : 'شراء'} • ${fmtDate(inv.date)}${inv.taxEnabled ? ' • شامل ضريبة ${inv.taxRate.toStringAsFixed(0)}%' : ''}',
                                          style: const TextStyle(fontSize: 11.5),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(fmtMoney(inv.total, currency: c),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700, fontSize: 13.5)),
                                      const SizedBox(height: 2),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: (inv.remaining > 0
                                                  ? AppTheme.danger
                                                  : AppTheme.success)
                                              .withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          inv.remaining > 0
                                              ? 'متبقي ${fmtMoney(inv.remaining, currency: c)}'
                                              : 'مدفوعة',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: inv.remaining > 0
                                                ? AppTheme.danger
                                                : AppTheme.success,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showInvoiceDetail(BuildContext context, Invoice inv) {
    final c = widget.store.settings.currency;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${inv.type == InvoiceType.sale ? 'فاتورة بيع' : 'فاتورة شراء'} ${inv.number}',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  Text(fmtDate(inv.date), style: const TextStyle(fontSize: 12)),
                ],
              ),
              const SizedBox(height: 4),
              Text('${inv.type == InvoiceType.sale ? 'العميل' : 'المورد'}: ${inv.partyName}'),
              const Divider(height: 20),
              for (final item in inv.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text('${item.name} × ${item.quantity.toStringAsFixed(0)}')),
                      Text(fmtMoney(item.total, currency: c),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              const Divider(height: 20),
              _RowLine('المجموع الفرعي', fmtMoney(inv.subtotal, currency: c)),
              if (inv.discount > 0)
                _RowLine('الخصم', '- ${fmtMoney(inv.discount, currency: c)}'),
              if (inv.taxEnabled)
                _RowLine('الضريبة (${inv.taxRate.toStringAsFixed(0)}%)',
                    fmtMoney(inv.taxAmount, currency: c)),
              _RowLine('الإجمالي النهائي', fmtMoney(inv.total, currency: c), bold: true),
              _RowLine('المدفوع', fmtMoney(inv.paidAmount, currency: c)),
              _RowLine('المتبقي', fmtMoney(inv.remaining, currency: c),
                  bold: true, color: inv.remaining > 0 ? AppTheme.danger : AppTheme.success),
              if (widget.store.role.canViewProfits && inv.type == InvoiceType.sale)
                _RowLine('صافي ربح الفاتورة', fmtMoney(inv.profit, currency: c),
                    color: AppTheme.primary),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        await PdfService.printInvoice(inv, widget.store.settings);
                      },
                      icon: const Icon(Icons.print_rounded),
                      label: const Text('طباعة / PDF'),
                    ),
                  ),
                  if (widget.store.role.canDelete) ...[
                    const SizedBox(width: 8),
                    IconButton.outlined(
                      tooltip: 'حذف الفاتورة',
                      onPressed: () async {
                        await widget.store.deleteInvoice(inv.id);
                        if (context.mounted) Navigator.pop(context);
                      },
                      icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.danger),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openCreateInvoice(BuildContext context) async {
    final created = await Navigator.push<Invoice>(
      context,
      MaterialPageRoute(builder: (_) => _CreateInvoicePage(store: widget.store)),
    );
    if (created != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم حفظ الفاتورة ${created.number}'),
          action: SnackBarAction(
            label: 'طباعة PDF',
            onPressed: () => PdfService.printInvoice(created, widget.store.settings),
          ),
        ),
      );
    }
  }
}

class _RowLine extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;
  const _RowLine(this.label, this.value, {this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
          Text(value,
              style: TextStyle(
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                color: color,
              )),
        ],
      ),
    );
  }
}

class _CreateInvoicePage extends StatefulWidget {
  final HesabiStore store;
  const _CreateInvoicePage({required this.store});

  @override
  State<_CreateInvoicePage> createState() => _CreateInvoicePageState();
}

class _CreateInvoicePageState extends State<_CreateInvoicePage> {
  InvoiceType _type = InvoiceType.sale;
  String? _selectedPartyId;
  bool _taxEnabled = false;
  double _discount = 0;
  final _discountCtrl = TextEditingController(text: '0');
  final _paidCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final List<InvoiceItem> _items = [];

  @override
  void initState() {
    super.initState();
    _taxEnabled = widget.store.settings.taxEnabledByDefault;
  }

  @override
  void dispose() {
    _discountCtrl.dispose();
    _paidCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  double get _subtotal => _items.fold(0, (s, i) => s + i.total);
  double get _afterDisc => (_subtotal - _discount).clamp(0, double.infinity);
  double get _tax => _taxEnabled ? _afterDisc * (widget.store.settings.defaultTaxRate / 100) : 0;
  double get _total => _afterDisc + _tax;

  void _addProductItem() {
    final products = widget.store.products;
    if (products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف أصنافاً في المخزون أولاً')),
      );
      return;
    }
    Product selected = products.first;
    final qtyCtrl = TextEditingController(text: '1');
    final priceCtrl = TextEditingController(
      text: (_type == InvoiceType.sale ? selected.sellPrice : selected.costPrice).toString(),
    );

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('إضافة صنف للفاتورة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Product>(
                initialValue: selected,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'الصنف'),
                items: products
                    .map((p) => DropdownMenuItem(
                          value: p,
                          child: Text('${p.name} (متاح: ${p.quantity.toStringAsFixed(0)})',
                              overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  setS(() {
                    selected = v;
                    priceCtrl.text =
                        (_type == InvoiceType.sale ? v.sellPrice : v.costPrice).toString();
                  });
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: qtyCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'الكمية'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: priceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'السعر'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () {
                final q = double.tryParse(qtyCtrl.text) ?? 1;
                final pr = double.tryParse(priceCtrl.text) ?? selected.sellPrice;
                if (q <= 0) return;
                setState(() {
                  _items.add(InvoiceItem(
                    productId: selected.id,
                    name: selected.name,
                    quantity: q,
                    unitPrice: pr,
                    costPrice: selected.costPrice,
                  ));
                  _paidCtrl.text = _total.toStringAsFixed(0);
                });
                Navigator.pop(ctx);
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveInvoice() async {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('برجاء إضافة صنف واحد على الأقل')),
      );
      return;
    }
    final parties = widget.store.parties.where((p) =>
        _type == InvoiceType.sale ? p.type == PartyType.customer : p.type == PartyType.supplier);
    final party = parties.where((p) => p.id == _selectedPartyId).firstOrNull;
    final paid = double.tryParse(_paidCtrl.text) ?? _total;

    final inv = await widget.store.addInvoice(
      type: _type,
      partyId: party?.id,
      partyName: party?.name ?? (_type == InvoiceType.sale ? 'عميل نقدي' : 'مورد نقدي'),
      items: _items,
      discount: _discount,
      taxEnabled: _taxEnabled,
      taxRate: widget.store.settings.defaultTaxRate,
      paidAmount: paid,
      notes: _notesCtrl.text.trim(),
    );
    if (mounted) Navigator.pop(context, inv);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.store.settings.currency;
    final relevantParties = widget.store.parties
        .where((p) =>
            _type == InvoiceType.sale ? p.type == PartyType.customer : p.type == PartyType.supplier)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('إنشاء فاتورة جديدة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.store.role.canCreatePurchase)
            SegmentedButton<InvoiceType>(
              segments: const [
                ButtonSegment(value: InvoiceType.sale, label: Text('فاتورة بيع')),
                ButtonSegment(value: InvoiceType.purchase, label: Text('فاتورة شراء')),
              ],
              selected: {_type},
              onSelectionChanged: (v) => setState(() {
                _type = v.first;
                _selectedPartyId = null;
              }),
            ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String?>(
            initialValue: _selectedPartyId,
            decoration: InputDecoration(
              labelText: _type == InvoiceType.sale ? 'العميل' : 'المورد',
            ),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(_type == InvoiceType.sale ? 'عميل نقدي' : 'مورد نقدي'),
              ),
              ...relevantParties.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))),
            ],
            onChanged: (v) => setState(() => _selectedPartyId = v),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('الأصناف', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              OutlinedButton.icon(
                onPressed: _addProductItem,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('إضافة صنف'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_items.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text('لم يتم إضافة أصناف بعد')),
              ),
            )
          else
            for (int i = 0; i < _items.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    title: Text(_items[i].name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      '${_items[i].quantity} × ${fmtMoney(_items[i].unitPrice, currency: c)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(fmtMoney(_items[i].total, currency: c),
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () => setState(() => _items.removeAt(i)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('تفعيل ضريبة القيمة المضافة (${widget.store.settings.defaultTaxRate.toStringAsFixed(0)}%)'),
                    value: _taxEnabled,
                    onChanged: (v) => setState(() {
                      _taxEnabled = v;
                      _paidCtrl.text = _total.toStringAsFixed(0);
                    }),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _discountCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'الخصم'),
                          onChanged: (val) => setState(() {
                            _discount = double.tryParse(val) ?? 0;
                          }),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _paidCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'المبلغ المدفوع'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _notesCtrl,
                    decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)'),
                  ),
                  const Divider(height: 22),
                  _RowLine('المجموع الفرعي', fmtMoney(_subtotal, currency: c)),
                  if (_taxEnabled)
                    _RowLine('الضريبة', fmtMoney(_tax, currency: c)),
                  _RowLine('الإجمالي النهائي', fmtMoney(_total, currency: c),
                      bold: true, color: AppTheme.primary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _saveInvoice,
            icon: const Icon(Icons.check_rounded),
            label: const Text('حفظ الفاتورة'),
          ),
        ],
      ),
    );
  }
}
