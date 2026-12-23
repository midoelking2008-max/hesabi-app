import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../services/store.dart';
import '../theme.dart';

class EmployeesScreen extends StatelessWidget {
  final HesabiStore store;
  const EmployeesScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final c = store.settings.currency;
    return Scaffold(
      appBar: AppBar(title: const Text('الموظفين والمرتبات والعُهد')),
      floatingActionButton: store.role.canManageEmployees
          ? FloatingActionButton.extended(
              onPressed: () => _openAddEmployee(context),
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('موظف جديد', style: TextStyle(fontWeight: FontWeight.w700)),
            )
          : null,
      body: store.employees.isEmpty
          ? const Center(child: Text('لا يوجد موظفون مسجلون'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
              itemCount: store.employees.length,
              itemBuilder: (_, i) {
                final emp = store.employees[i];
                final custody = store.employeeCustodyBalance(emp.id);
                final advances = store.employeeAdvanceBalance(emp.id);
                final paidSal = store.employeeSalariesPaid(emp.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: AppTheme.primary.withValues(alpha: 0.14),
                                child: const Icon(Icons.badge_rounded, color: AppTheme.primary),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(emp.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700, fontSize: 15)),
                                    Text('${emp.jobTitle} • ${emp.phone}',
                                        style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                              ),
                              Text('مرتب: ${fmtMoney(emp.baseSalary, currency: c)}',
                                  style: const TextStyle(
                                      fontSize: 12, fontWeight: FontWeight.w700)),
                            ],
                          ),
                          const Divider(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _EmpStat('مرتبات مدفوعة', fmtMoney(paidSal, currency: c),
                                  AppTheme.primary),
                              _EmpStat('السُلف', fmtMoney(advances, currency: c),
                                  AppTheme.accent),
                              _EmpStat('رصيد العُهدة', fmtMoney(custody, currency: c),
                                  custody > 0 ? AppTheme.danger : AppTheme.success),
                            ],
                          ),
                          if (store.role.canManageEmployees) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                ActionChip(
                                  label: const Text('صرف مرتب'),
                                  onPressed: () =>
                                      _openTxnDialog(context, emp, EmployeeTxnType.salary),
                                ),
                                ActionChip(
                                  label: const Text('سلفة'),
                                  onPressed: () =>
                                      _openTxnDialog(context, emp, EmployeeTxnType.advance),
                                ),
                                ActionChip(
                                  label: const Text('صرف عُهدة'),
                                  onPressed: () =>
                                      _openTxnDialog(context, emp, EmployeeTxnType.custody),
                                ),
                                ActionChip(
                                  label: const Text('تسوية عُهدة'),
                                  onPressed: () => _openTxnDialog(
                                      context, emp, EmployeeTxnType.custodyReturn),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _openAddEmployee(BuildContext context) {
    final nameCtrl = TextEditingController();
    final jobCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final salCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة موظف جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'الاسم')),
            const SizedBox(height: 8),
            TextField(controller: jobCtrl, decoration: const InputDecoration(labelText: 'الوظيفة')),
            const SizedBox(height: 8),
            TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'رقم الهاتف')),
            const SizedBox(height: 8),
            TextField(
                controller: salCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'المرتب الأساسي')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              await store.addEmployee(
                name: nameCtrl.text.trim(),
                jobTitle: jobCtrl.text.trim(),
                phone: phoneCtrl.text.trim(),
                baseSalary: double.tryParse(salCtrl.text) ?? 0,
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _openTxnDialog(BuildContext context, Employee emp, EmployeeTxnType type) {
    final amtCtrl = TextEditingController(
      text: type == EmployeeTxnType.salary ? emp.baseSalary.toStringAsFixed(0) : '',
    );
    final noteCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${type.label} — ${emp.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amtCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'المبلغ'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(labelText: 'ملاحظات'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () async {
              final amt = double.tryParse(amtCtrl.text) ?? 0;
              if (amt <= 0) return;
              await store.addEmployeeTxn(
                employeeId: emp.id,
                type: type,
                amount: amt,
                notes: noteCtrl.text.trim(),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('تسجيل'),
          ),
        ],
      ),
    );
  }
}

class _EmpStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _EmpStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 11)),
        Text(value,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}
