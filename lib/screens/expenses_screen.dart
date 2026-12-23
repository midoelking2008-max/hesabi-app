import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../services/store.dart';
import '../theme.dart';

class ExpensesScreen extends StatefulWidget {
  final HesabiStore store;
  const ExpensesScreen({super.key, required this.store});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String _scopeFilter = 'الكل'; // الكل | مشروع | شخصي

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final c = store.settings.currency;
    final list = store.expenses
        .where((e) => _scopeFilter == 'الكل' || e.scope == _scopeFilter)
        .toList();
    final total = list.fold(0.0, (s, e) => s + e.amount);

    return Scaffold(
      appBar: AppBar(title: const Text('المصروفات (شخصي ومشروع)')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddExpense(context),
        backgroundColor: AppTheme.accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('إضافة مصروف', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('إجمالي المصروفات المعروضة',
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                    Text(fmtMoney(total, currency: c),
                        style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.danger)),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'الكل', label: Text('الكل')),
                ButtonSegment(value: 'مشروع', label: Text('مشروع')),
                ButtonSegment(value: 'شخصي', label: Text('شخصي')),
              ],
              selected: {_scopeFilter},
              onSelectionChanged: (v) => setState(() => _scopeFilter = v.first),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('لا توجد مصروفات مسجلة'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final e = list[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: (e.scope == 'مشروع'
                                      ? AppTheme.accent
                                      : AppTheme.info)
                                  .withValues(alpha: 0.14),
                              child: Icon(
                                e.scope == 'مشروع'
                                    ? Icons.storefront_rounded
                                    : Icons.person_rounded,
                                color: e.scope == 'مشروع' ? AppTheme.accent : AppTheme.info,
                              ),
                            ),
                            title: Text(e.title,
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                            subtitle: Text('${e.category} • ${e.scope} • ${fmtDate(e.date)}',
                                style: const TextStyle(fontSize: 11.5)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(fmtMoney(e.amount, currency: c),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700, color: AppTheme.danger)),
                                if (store.role.canDelete)
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                                    onPressed: () => store.deleteExpense(e.id),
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

  void _openAddExpense(BuildContext context) {
    final titleCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String scope = 'مشروع';
    String cat = 'إيجار';
    const cats = ['إيجار', 'شحن', 'فواتير', 'معيشة', 'تسويق', 'صيانة', 'مواصلات', 'أخرى'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('تسجيل مصروف جديد'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'مشروع', label: Text('مشروع')),
                    ButtonSegment(value: 'شخصي', label: Text('شخصي')),
                  ],
                  selected: {scope},
                  onSelectionChanged: (v) => setS(() => scope = v.first),
                ),
                const SizedBox(height: 10),
                TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'وصف المصروف')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: cat,
                  decoration: const InputDecoration(labelText: 'البند / التصنيف'),
                  items: cats.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                  onChanged: (v) => setS(() => cat = v ?? 'أخرى'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: amtCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'المبلغ'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () async {
                final amt = double.tryParse(amtCtrl.text) ?? 0;
                if (titleCtrl.text.trim().isEmpty || amt <= 0) return;
                await widget.store.addExpense(
                  title: titleCtrl.text.trim(),
                  category: cat,
                  amount: amt,
                  scope: scope,
                  notes: noteCtrl.text.trim(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }
}
