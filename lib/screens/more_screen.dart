import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../services/store.dart';
import '../theme.dart';
import 'employees_screen.dart';
import 'expenses_screen.dart';
import 'parties_screen.dart';
import 'settings_screen.dart';

class MoreScreen extends StatelessWidget {
  final HesabiStore store;
  const MoreScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final c = store.settings.currency;
    return Scaffold(
      appBar: AppBar(title: const Text('المزيد')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppTheme.primaryLight,
                child: Icon(Icons.person_rounded, color: AppTheme.primary),
              ),
              title: Text(store.currentUser?.name ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('الصلاحية: ${store.role.label} — ${store.role.description}',
                  style: const TextStyle(fontSize: 12)),
            ),
          ),
          const SizedBox(height: 14),
          _MenuTile(
            icon: Icons.people_alt_rounded,
            color: AppTheme.info,
            title: 'العملاء والموردين',
            subtitle: '${store.parties.length} حساب • كشوف حساب وسندات قبض/صرف',
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => PartiesScreen(store: store))),
          ),
          const SizedBox(height: 8),
          _MenuTile(
            icon: Icons.money_off_rounded,
            color: AppTheme.accent,
            title: 'المصروفات (شخصي ومشروع)',
            subtitle: 'الإجمالي: ${fmtMoney(store.totalExpenses(), currency: c)}',
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => ExpensesScreen(store: store))),
          ),
          if (store.role.canManageEmployees) ...[
            const SizedBox(height: 8),
            _MenuTile(
              icon: Icons.badge_rounded,
              color: AppTheme.primary,
              title: 'الموظفين والمرتبات والعُهد',
              subtitle: '${store.employees.length} موظف • مرتبات، سُلف، عُهد',
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => EmployeesScreen(store: store))),
            ),
          ],
          const SizedBox(height: 8),
          _MenuTile(
            icon: Icons.settings_rounded,
            color: AppTheme.lightMuted,
            title: 'الإعدادات والصلاحيات والنسخ الاحتياطي',
            subtitle: 'الضريبة ${store.settings.defaultTaxRate.toStringAsFixed(0)}% • إدارة المستخدمين • JSON',
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => SettingsScreen(store: store))),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => store.logout(),
            icon: const Icon(Icons.logout_rounded, color: AppTheme.danger),
            label: const Text('تبديل المستخدم / تسجيل الخروج',
                style: TextStyle(color: AppTheme.danger, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.14),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11.5)),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
