import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../services/pdf_service.dart';
import '../services/store.dart';
import '../theme.dart';

class PartiesScreen extends StatefulWidget {
  final HesabiStore store;
  const PartiesScreen({super.key, required this.store});

  @override
  State<PartiesScreen> createState() => _PartiesScreenState();
}

class _PartiesScreenState extends State<PartiesScreen> {
  PartyType _tab = PartyType.customer;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final c = store.settings.currency;
    final list = store.parties.where((p) => p.type == _tab).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('العملاء والموردين')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddParty(context),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_rounded),
        label: Text(_tab == PartyType.customer ? 'عميل جديد' : 'مورد جديد',
            style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<PartyType>(
              segments: const [
                ButtonSegment(value: PartyType.customer, label: Text('العملاء')),
                ButtonSegment(value: PartyType.supplier, label: Text('الموردين')),
              ],
              selected: {_tab},
              onSelectionChanged: (v) => setState(() => _tab = v.first),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('لا توجد حسابات مسجلة'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final p = list[i];
                      final bal = store.partyBalance(p.id);
                      final col = bal > 0
                          ? AppTheme.success
                          : bal < 0
                              ? AppTheme.danger
                              : AppTheme.lightMuted;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            onTap: () => _openStatement(context, p),
                            leading: CircleAvatar(
                              backgroundColor: col.withValues(alpha: 0.14),
                              child: Icon(
                                p.type == PartyType.customer
                                    ? Icons.person_rounded
                                    : Icons.local_shipping_rounded,
                                color: col,
                              ),
                            ),
                            title: Text(p.name,
                                style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text(p.phone.isEmpty ? 'بدون هاتف' : p.phone,
                                style: const TextStyle(fontSize: 12)),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(fmtMoney(bal.abs(), currency: c),
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700, color: col, fontSize: 13.5)),
                                Text(
                                  bal > 0
                                      ? 'عليه لنا'
                                      : bal < 0
                                          ? 'له علينا'
                                          : 'خالص',
                                  style: TextStyle(fontSize: 10.5, color: col),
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

  void _openAddParty(BuildContext context) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final balCtrl = TextEditingController(text: '0');
    final notesCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_tab == PartyType.customer ? 'إضافة عميل جديد' : 'إضافة مورد جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'الاسم')),
            const SizedBox(height: 8),
            TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'رقم الهاتف')),
            const SizedBox(height: 8),
            TextField(
                controller: balCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                decoration: const InputDecoration(labelText: 'رصيد افتتاحي (+ عليه / - له)')),
            const SizedBox(height: 8),
            TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              await widget.store.addParty(
                name: nameCtrl.text.trim(),
                phone: phoneCtrl.text.trim(),
                type: _tab,
                openingBalance: double.tryParse(balCtrl.text) ?? 0,
                notes: notesCtrl.text.trim(),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _openStatement(BuildContext context, Party party) {
    final store = widget.store;
    final c = store.settings.currency;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final lines = store.partyStatement(party.id);
        final bal = store.partyBalance(party.id);
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          maxChildSize: 0.92,
          builder: (_, sc) => Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('كشف حساب: ${party.name}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        Text(
                          'الرصيد: ${fmtMoney(bal.abs(), currency: c)} (${bal > 0 ? 'عليه لنا' : bal < 0 ? 'له علينا' : 'خالص'})',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ],
                    ),
                    IconButton(
                      tooltip: 'طباعة كشف الحساب PDF',
                      onPressed: () =>
                          PdfService.printStatement(party, lines, bal, store.settings),
                      icon: const Icon(Icons.print_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _openPaymentDialog(context, party,
                              isIncoming: party.type == PartyType.customer);
                        },
                        icon: Icon(party.type == PartyType.customer
                            ? Icons.call_received_rounded
                            : Icons.call_made_rounded),
                        label: Text(party.type == PartyType.customer
                            ? 'تسجيل سند قبض'
                            : 'تسجيل سند صرف'),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 22),
                Expanded(
                  child: lines.isEmpty
                      ? const Center(child: Text('لا توجد حركات مسجلة'))
                      : ListView.separated(
                          controller: sc,
                          itemCount: lines.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (_, idx) {
                            final l = lines[idx];
                            return ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(l.description,
                                  style: const TextStyle(
                                      fontSize: 13, fontWeight: FontWeight.w600)),
                              subtitle: Text(fmtDate(l.date),
                                  style: const TextStyle(fontSize: 11)),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if (l.debit > 0)
                                    Text('عليه ${fmtMoney(l.debit, currency: c)}',
                                        style: const TextStyle(
                                            fontSize: 11, color: AppTheme.danger)),
                                  if (l.credit > 0)
                                    Text('له ${fmtMoney(l.credit, currency: c)}',
                                        style: const TextStyle(
                                            fontSize: 11, color: AppTheme.success)),
                                  Text('الرصيد: ${fmtMoney(l.balanceAfter, currency: c)}',
                                      style: const TextStyle(
                                          fontSize: 10.5, fontWeight: FontWeight.w700)),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openPaymentDialog(BuildContext context, Party party, {required bool isIncoming}) {
    final amtCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String method = 'كاش';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text('${isIncoming ? 'سند قبض من' : 'سند صرف إلى'}: ${party.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amtCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'المبلغ'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: method,
                decoration: const InputDecoration(labelText: 'طريقة الدفع'),
                items: const ['كاش', 'فودافون كاش', 'إنستاباي', 'تحويل بنكي']
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) => setS(() => method = v ?? 'كاش'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () async {
                final amt = double.tryParse(amtCtrl.text) ?? 0;
                if (amt <= 0) return;
                await widget.store.addPayment(
                  partyId: party.id,
                  isIncoming: isIncoming,
                  amount: amt,
                  method: method,
                  notes: noteCtrl.text.trim(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('تسجيل'),
            ),
          ],
        ),
      ),
    );
  }
}
