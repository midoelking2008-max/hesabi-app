import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../services/pdf_service.dart';
import '../services/store.dart';
import '../theme.dart';

class DebtsScreen extends StatefulWidget {
  final HesabiStore store;
  const DebtsScreen({super.key, required this.store});

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> {
  String _filter = 'الكل'; // الكل | ليا | عليّا | متأخرة | مسددة

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final c = store.settings.currency;
    final list = store.debts.where((d) {
      if (_filter == 'ليا') return d.direction == DebtDirection.owedToMe && !d.isSettled;
      if (_filter == 'عليّا') return d.direction == DebtDirection.iOwe && !d.isSettled;
      if (_filter == 'متأخرة') return d.isOverdue;
      if (_filter == 'مسددة') return d.isSettled;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('المديونيات'),
        actions: [
          IconButton(
            tooltip: 'طباعة تقرير المديونيات',
            onPressed: () => PdfService.printDebtsReport(store.debts, store.settings),
            icon: const Icon(Icons.print_rounded),
          ),
        ],
      ),
      floatingActionButton: store.role.canManageDebts
          ? FloatingActionButton.extended(
              onPressed: () => _openAddDebt(context),
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('تسجيل دين', style: TextStyle(fontWeight: FontWeight.w700)),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: _DebtSummaryTile(
                    label: 'إجمالي اللي ليا',
                    value: fmtMoney(store.totalReceivables, currency: c),
                    color: AppTheme.success,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DebtSummaryTile(
                    label: 'إجمالي اللي عليّا',
                    value: fmtMoney(store.totalPayables, currency: c),
                    color: AppTheme.danger,
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                for (final f in ['الكل', 'ليا', 'عليّا', 'متأخرة', 'مسددة'])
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
                ? const Center(child: Text('لا توجد مديونيات في هذا القسم'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final d = list[i];
                      final isOwedToMe = d.direction == DebtDirection.owedToMe;
                      final col = d.isSettled
                          ? AppTheme.lightMuted
                          : (isOwedToMe ? AppTheme.success : AppTheme.danger);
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
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: col.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        d.isSettled
                                            ? 'مسددة بالكامل'
                                            : (isOwedToMe ? 'ليا عنده' : 'عليّا ليه'),
                                        style: TextStyle(
                                          color: col,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppTheme.info.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(d.scope,
                                          style: const TextStyle(
                                              color: AppTheme.info,
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600)),
                                    ),
                                    if (d.isOverdue) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: AppTheme.danger.withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Text('متأخرة',
                                            style: TextStyle(
                                                color: AppTheme.danger,
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700)),
                                      ),
                                    ],
                                    const Spacer(),
                                    if (store.role.canDelete)
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => store.deleteDebt(d.id),
                                        icon: const Icon(Icons.delete_outline_rounded,
                                            size: 18),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(d.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700, fontSize: 14.5)),
                                Text('${d.personName}${d.phone.isNotEmpty ? ' • ${d.phone}' : ''} • استحقاق: ${fmtDate(d.dueDate)}',
                                    style: const TextStyle(fontSize: 11.5)),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: d.progress,
                                    minHeight: 7,
                                    backgroundColor: col.withValues(alpha: 0.12),
                                    color: col,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'المتبقي: ${fmtMoney(d.remaining, currency: c)} من ${fmtMoney(d.originalAmount, currency: c)}',
                                      style: const TextStyle(
                                          fontSize: 12, fontWeight: FontWeight.w700),
                                    ),
                                    if (!d.isSettled && store.role.canManageDebts)
                                      FilledButton.tonal(
                                        style: FilledButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 4),
                                          minimumSize: Size.zero,
                                        ),
                                        onPressed: () => _openPayDebt(context, d),
                                        child: const Text('تسجيل دفعة',
                                            style: TextStyle(fontSize: 12)),
                                      ),
                                  ],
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

  void _openAddDebt(BuildContext context) {
    final titleCtrl = TextEditingController();
    final personCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    DebtDirection dir = DebtDirection.owedToMe;
    String scope = 'شخصي';
    DateTime due = DateTime.now().add(const Duration(days: 14));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('تسجيل مديونية جديدة'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<DebtDirection>(
                  segments: const [
                    ButtonSegment(value: DebtDirection.owedToMe, label: Text('ليا عنده')),
                    ButtonSegment(value: DebtDirection.iOwe, label: Text('عليّا ليه')),
                  ],
                  selected: {dir},
                  onSelectionChanged: (v) => setS(() => dir = v.first),
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'شخصي', label: Text('شخصي')),
                    ButtonSegment(value: 'مشروع', label: Text('مشروع')),
                  ],
                  selected: {scope},
                  onSelectionChanged: (v) => setS(() => scope = v.first),
                ),
                const SizedBox(height: 10),
                TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'سبب / بيان الدين')),
                const SizedBox(height: 8),
                TextField(
                    controller: personCtrl,
                    decoration: const InputDecoration(labelText: 'اسم الشخص / الجهة')),
                const SizedBox(height: 8),
                TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'رقم الهاتف (اختياري)')),
                const SizedBox(height: 8),
                TextField(
                    controller: amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'المبلغ')),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('تاريخ الاستحقاق'),
                  subtitle: Text(fmtDate(due)),
                  trailing: const Icon(Icons.calendar_today_rounded),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: due,
                      firstDate: DateTime(2024),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) setS(() => due = picked);
                  },
                ),
                TextField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () async {
                final amount = double.tryParse(amountCtrl.text) ?? 0;
                if (titleCtrl.text.trim().isEmpty ||
                    personCtrl.text.trim().isEmpty ||
                    amount <= 0) {
                  return;
                }
                await widget.store.addDebt(
                  title: titleCtrl.text.trim(),
                  personName: personCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  direction: dir,
                  amount: amount,
                  dueDate: due,
                  scope: scope,
                  notes: notesCtrl.text.trim(),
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

  void _openPayDebt(BuildContext context, DebtRecord debt) {
    final amtCtrl = TextEditingController(text: debt.remaining.toStringAsFixed(0));
    final noteCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('سداد جزء من: ${debt.personName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('المتبقي حالياً: ${fmtMoney(debt.remaining, currency: widget.store.settings.currency)}'),
            const SizedBox(height: 10),
            TextField(
              controller: amtCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'مبلغ الدفعة'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(labelText: 'ملاحظة (إنستاباي / كاش / إلخ)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () async {
              final amt = double.tryParse(amtCtrl.text) ?? 0;
              if (amt <= 0) return;
              await widget.store.addDebtPayment(debt.id, amt, notes: noteCtrl.text.trim());
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('تسجيل الدفعة'),
          ),
        ],
      ),
    );
  }
}

class _DebtSummaryTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _DebtSummaryTile({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11.5)),
            const SizedBox(height: 2),
            Text(value,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
      ),
    );
  }
}
