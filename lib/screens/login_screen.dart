import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../services/store.dart';
import '../theme.dart';

class LoginScreen extends StatefulWidget {
  final HesabiStore store;
  const LoginScreen({super.key, required this.store});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _pinCtrl = TextEditingController();
  String? _error;

  void _submitPin() {
    final pin = _pinCtrl.text.trim();
    if (!widget.store.loginWithPin(pin)) {
      setState(() => _error = 'رمز الدخول غير صحيح');
    } else {
      setState(() => _error = null);
    }
  }

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primaryDark],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.account_balance_wallet_rounded,
                              color: Colors.white, size: 32),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'حساباتي',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'إدارة ذكية للمشروع والمصاريف الشخصية والمديونيات',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'تسجيل الدخول برمز PIN',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _pinCtrl,
                            keyboardType: TextInputType.number,
                            obscureText: true,
                            maxLength: 6,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              letterSpacing: 6,
                              fontWeight: FontWeight.w700,
                            ),
                            decoration: InputDecoration(
                              hintText: '• • • •',
                              counterText: '',
                              errorText: _error,
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                            ),
                            onSubmitted: (_) => _submitPin(),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _submitPin,
                            icon: const Icon(Icons.login_rounded),
                            label: const Text('دخول'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'أو اختر حساب للتجربة السريعة حسب الصلاحية:',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? AppTheme.darkMuted : AppTheme.lightMuted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final user in widget.store.users)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: ListTile(
                          onTap: () => widget.store.loginAs(user),
                          leading: CircleAvatar(
                            backgroundColor: _roleColor(user.role).withValues(alpha: 0.14),
                            child: Icon(_roleIcon(user.role), color: _roleColor(user.role)),
                          ),
                          title: Text(user.name,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                          subtitle: Text(
                            '${user.role.description} • PIN: ${user.pin}',
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _roleColor(UserRole r) {
    switch (r) {
      case UserRole.admin:
        return AppTheme.primary;
      case UserRole.accountant:
        return AppTheme.info;
      case UserRole.cashier:
        return AppTheme.accent;
    }
  }

  IconData _roleIcon(UserRole r) {
    switch (r) {
      case UserRole.admin:
        return Icons.admin_panel_settings_rounded;
      case UserRole.accountant:
        return Icons.analytics_rounded;
      case UserRole.cashier:
        return Icons.point_of_sale_rounded;
    }
  }
}
