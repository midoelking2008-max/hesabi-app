import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../services/store.dart';
import '../theme.dart';

class SettingsScreen extends StatefulWidget {
  final HesabiStore store;
  const SettingsScreen({super.key, required this.store});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addrCtrl;
  late TextEditingController _taxCtrl;

  @override
  void initState() {
    super.initState();
    final s = widget.store.settings;
    _nameCtrl = TextEditingController(text: s.businessName);
    _phoneCtrl = TextEditingController(text: s.businessPhone);
    _addrCtrl = TextEditingController(text: s.businessAddress);
    _taxCtrl = TextEditingController(text: s.defaultTaxRate.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addrCtrl.dispose();
    _taxCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final canEdit = store.role.canManageSettings;

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات والصلاحيات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('بيانات النشاط والفواتير',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _nameCtrl,
                    enabled: canEdit,
                    decoration: const InputDecoration(labelText: 'اسم المشروع / المحل'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _phoneCtrl,
                    enabled: canEdit,
                    decoration: const InputDecoration(labelText: 'رقم الهاتف'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _addrCtrl,
                    enabled: canEdit,
                    decoration: const InputDecoration(labelText: 'العنوان'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _taxCtrl,
                          enabled: canEdit,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'نسبة الضريبة (%)'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('تفعيل افتراضي', style: TextStyle(fontSize: 12.5)),
                          value: store.settings.taxEnabledByDefault,
                          onChanged: canEdit
                              ? (v) => store.updateSettings(
                                  store.settings.copyWith(taxEnabledByDefault: v))
                              : null,
                        ),
                      ),
                    ],
                  ),
                  if (canEdit) ...[
                    const SizedBox(height: 10),
                    FilledButton(
                      onPressed: () async {
                        await store.updateSettings(
                          store.settings.copyWith(
                            businessName: _nameCtrl.text.trim(),
                            businessPhone: _phoneCtrl.text.trim(),
                            businessAddress: _addrCtrl.text.trim(),
                            defaultTaxRate: double.tryParse(_taxCtrl.text) ?? 14.0,
                          ),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم حفظ الإعدادات بنجاح')),
                          );
                        }
                      },
                      child: const Text('حفظ بيانات النشاط'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: SwitchListTile(
              title: const Text('الوضع الليلي (Dark Mode)',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              secondary: const Icon(Icons.dark_mode_rounded),
              value: store.settings.darkMode,
              onChanged: (v) => store.updateSettings(store.settings.copyWith(darkMode: v)),
            ),
          ),
          const SizedBox(height: 14),
          if (store.role.canManageUsers) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('المستخدمون والصلاحيات',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                        TextButton.icon(
                          onPressed: () => _openAddUser(context),
                          icon: const Icon(Icons.person_add_rounded, size: 18),
                          label: const Text('إضافة'),
                        ),
                      ],
                    ),
                    const Divider(),
                    for (final u in store.users)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${u.role.label} • PIN: ${u.pin}',
                            style: const TextStyle(fontSize: 12)),
                        trailing: store.users.length > 1 && u.id != store.currentUser?.id
                            ? IconButton(
                                icon: const Icon(Icons.delete_outline_rounded,
                                    color: AppTheme.danger),
                                onPressed: () => store.deleteUser(u.id),
                              )
                            : null,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('النسخ الاحتياطي والبيانات',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: store.exportJson()));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم نسخ النسخة الاحتياطية (JSON) للحافظة')),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('نسخ نسخة احتياطية JSON'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => _openImportDialog(context),
                    icon: const Icon(Icons.restore_rounded),
                    label: const Text('استعادة نسخة احتياطية'),
                  ),
                  if (canEdit) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () async {
                        await store.resetAllData(withDemo: true);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تمت استعادة البيانات التجريبية')),
                          );
                        }
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('إعادة تحميل البيانات التجريبية'),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        await store.resetAllData(withDemo: false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم تصفير جميع البيانات للبدء من جديد')),
                          );
                        }
                      },
                      icon: const Icon(Icons.delete_forever_rounded, color: AppTheme.danger),
                      label: const Text('تصفير كل البيانات',
                          style: TextStyle(color: AppTheme.danger)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openAddUser(BuildContext context) {
    final nameCtrl = TextEditingController();
    final pinCtrl = TextEditingController();
    UserRole role = UserRole.cashier;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('إضافة مستخدم جديد'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'الاسم')),
              const SizedBox(height: 8),
              TextField(
                controller: pinCtrl,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(labelText: 'رمز الدخول PIN', counterText: ''),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<UserRole>(
                initialValue: role,
                decoration: const InputDecoration(labelText: 'الصلاحية'),
                items: UserRole.values
                    .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                    .toList(),
                onChanged: (v) => setS(() => role = v ?? UserRole.cashier),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty || pinCtrl.text.trim().length < 4) return;
                await widget.store.addUser(nameCtrl.text.trim(), pinCtrl.text.trim(), role);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  void _openImportDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('استعادة نسخة احتياطية'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(hintText: 'الصق نص JSON هنا...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () async {
              final ok = await widget.store.importJson(ctrl.text.trim());
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(ok ? 'تمت الاستعادة بنجاح' : 'صيغة JSON غير صحيحة')),
                );
              }
            },
            child: const Text('استعادة'),
          ),
        ],
      ),
    );
  }
}
