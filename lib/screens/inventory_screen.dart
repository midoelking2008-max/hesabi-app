import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../services/store.dart';
import '../theme.dart';

class InventoryScreen extends StatefulWidget {
  final HesabiStore store;
  const InventoryScreen({super.key, required this.store});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _query = '';
  bool _onlyLow = false;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final c = store.settings.currency;
    final lowCount = store.lowStockProducts.length;
    final filtered = store.products.where((p) {
      if (_onlyLow && !p.isLowStock) return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        return p.name.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q) ||
            p.sku.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final stockValue = store.products.fold(0.0, (s, p) => s + p.costPrice * p.quantity);

    return Scaffold(
      appBar: AppBar(title: const Text('المخزون والأصناف')),
      floatingActionButton: store.role.canEditInventory
          ? FloatingActionButton.extended(
              onPressed: () => _openProductDialog(context),
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_box_rounded),
              label: const Text('صنف جديد', style: TextStyle(fontWeight: FontWeight.w700)),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'ابحث باسم الصنف أو التصنيف أو الكود...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: (v) => setState(() => _query = v.trim()),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    FilterChip(
                      label: Text('نواقص المخزون ($lowCount)'),
                      selected: _onlyLow,
                      avatar: Icon(Icons.warning_amber_rounded,
                          size: 16, color: lowCount > 0 ? AppTheme.accent : null),
                      onSelected: (v) => setState(() => _onlyLow = v),
                    ),
                    const Spacer(),
                    if (store.role.canViewProfits)
                      Text(
                        'قيمة المخزون: ${fmtMoney(stockValue, currency: c)}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('لا توجد أصناف'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final p = filtered[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(p.name,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w700, fontSize: 14.5)),
                                          Text(
                                            '${p.category}${p.sku.isNotEmpty ? ' • ${p.sku}' : ''}',
                                            style: const TextStyle(fontSize: 11.5),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding:
                                          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: (p.isLowStock ? AppTheme.danger : AppTheme.success)
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '${p.quantity.toStringAsFixed(0)} ${p.unit}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12.5,
                                          color: p.isLowStock ? AppTheme.danger : AppTheme.success,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    if (store.role.canViewProfits)
                                      Text('شراء: ${fmtMoney(p.costPrice, currency: c)}  •  ',
                                          style: const TextStyle(fontSize: 12)),
                                    Text('بيع: ${fmtMoney(p.sellPrice, currency: c)}',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.primary)),
                                    const Spacer(),
                                    if (store.role.canEditInventory) ...[
                                      IconButton(
                                        tooltip: 'تعديل الصنف',
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => _openProductDialog(context, existing: p),
                                        icon: const Icon(Icons.edit_outlined, size: 19),
                                      ),
                                      IconButton(
                                        tooltip: 'زيادة كمية',
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => store.adjustStock(p.id, 1),
                                        icon: const Icon(Icons.add_circle_outline,
                                            size: 20, color: AppTheme.success),
                                      ),
                                      IconButton(
                                        tooltip: 'إنقاص كمية',
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => store.adjustStock(p.id, -1),
                                        icon: const Icon(Icons.remove_circle_outline,
                                            size: 20, color: AppTheme.danger),
                                      ),
                                    ],
                                  ],
                                ),
                                if (p.isLowStock)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      'تنبيه: أقل من الحد الأدنى (${p.minQuantity.toStringAsFixed(0)} ${p.unit})',
                                      style: const TextStyle(
                                          fontSize: 11,
                                          color: AppTheme.danger,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                              ],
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

  void _openProductDialog(BuildContext context, {Product? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final catCtrl = TextEditingController(text: existing?.category ?? 'عام');
    final skuCtrl = TextEditingController(text: existing?.sku ?? '');
    final costCtrl = TextEditingController(text: existing?.costPrice.toString() ?? '');
    final sellCtrl = TextEditingController(text: existing?.sellPrice.toString() ?? '');
    final qtyCtrl = TextEditingController(text: existing?.quantity.toString() ?? '0');
    final minCtrl = TextEditingController(text: existing?.minQuantity.toString() ?? '5');
    final unitCtrl = TextEditingController(text: existing?.unit ?? 'قطعة');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'إضافة صنف جديد' : 'تعديل الصنف'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الصنف')),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                      child: TextField(
                          controller: catCtrl, decoration: const InputDecoration(labelText: 'التصنيف'))),
                  const SizedBox(width: 8),
                  Expanded(
                      child: TextField(
                          controller: unitCtrl, decoration: const InputDecoration(labelText: 'الوحدة'))),
                ],
              ),
              const SizedBox(height: 8),
              TextField(controller: skuCtrl, decoration: const InputDecoration(labelText: 'كود الصنف (اختياري)')),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                      child: TextField(
                          controller: costCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'سعر الشراء'))),
                  const SizedBox(width: 8),
                  Expanded(
                      child: TextField(
                          controller: sellCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'سعر البيع'))),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                      child: TextField(
                          controller: qtyCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'الكمية'))),
                  const SizedBox(width: 8),
                  Expanded(
                      child: TextField(
                          controller: minCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'حد التنبيه'))),
                ],
              ),
            ],
          ),
        ),
        actions: [
          if (existing != null && widget.store.role.canDelete)
            TextButton(
              onPressed: () async {
                await widget.store.deleteProduct(existing.id);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('حذف', style: TextStyle(color: AppTheme.danger)),
            ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              final p = existing == null
                  ? widget.store.newProduct(
                      name: name,
                      category: catCtrl.text.trim().isEmpty ? 'عام' : catCtrl.text.trim(),
                      sku: skuCtrl.text.trim(),
                      costPrice: double.tryParse(costCtrl.text) ?? 0,
                      sellPrice: double.tryParse(sellCtrl.text) ?? 0,
                      quantity: double.tryParse(qtyCtrl.text) ?? 0,
                      minQuantity: double.tryParse(minCtrl.text) ?? 5,
                      unit: unitCtrl.text.trim().isEmpty ? 'قطعة' : unitCtrl.text.trim(),
                    )
                  : existing.copyWith(
                      name: name,
                      category: catCtrl.text.trim(),
                      sku: skuCtrl.text.trim(),
                      costPrice: double.tryParse(costCtrl.text) ?? existing.costPrice,
                      sellPrice: double.tryParse(sellCtrl.text) ?? existing.sellPrice,
                      quantity: double.tryParse(qtyCtrl.text) ?? existing.quantity,
                      minQuantity: double.tryParse(minCtrl.text) ?? existing.minQuantity,
                      unit: unitCtrl.text.trim(),
                    );
              await widget.store.upsertProduct(p);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
