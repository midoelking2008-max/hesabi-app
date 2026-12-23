import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets/charts.dart';

class DashboardScreen extends StatelessWidget {
  final HesabiStore store;
  final void Function(int tabIndex) onNavigateTab;
  final VoidCallback onOpenExpenses;
  final VoidCallback onOpenParties;
  final VoidCallback onOpenEmployees;

  const DashboardScreen({
    super.key,
    required this.store,
    required this.onNavigateTab,
    required this.onOpenExpenses,
    required this.onOpenParties,
    required this.onOpenEmployees,
  });

  @override
  Widget build(BuildContext context) {
    final c = store.settings.currency;
    final canProfit = store.role.canViewProfits;
    final lowCount = store.lowStockProducts.length;
    final overdueCount = store.overdueDebts.length;
    final monthly = store.monthlyChartData();
    final expMap = store.expenseBreakdown();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(store.settings.businessName, style: const TextStyle(fontSize: 16.5)),
            Text(
              'مرحباً ${store.currentUser?.name ?? ''} • ${store.role.label}',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w400,
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppTheme.darkMuted
                    : AppTheme.lightMuted,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'الوضع الليلي',
            onPressed: () => store.updateSettings(
              store.settings.copyWith(darkMode: !store.settings.darkMode),
            ),
            icon: Icon(
              store.settings.darkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Hero Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryDark],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  canProfit ? 'السيولة النقدية بالخزينة' : 'إجمالي مبيعات الفواتير',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  fmtMoney(canProfit ? store.cashInHand : store.totalSales, currency: c),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (canProfit) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _HeroStat(
                          label: 'صافي الربح',
                          value: fmtMoney(store.netProfit, currency: c),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 30,
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: _HeroStat(
                            label: 'إجمالي المبيعات',
                            value: fmtMoney(store.totalSales, currency: c),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Alerts Strip
          if (lowCount > 0 || overdueCount > 0) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (lowCount > 0)
                  ActionChip(
                    avatar: const Icon(Icons.inventory_2_rounded, size: 17, color: AppTheme.accent),
                    label: Text('$lowCount أصناف قاربت على النفاد'),
                    backgroundColor: AppTheme.accent.withValues(alpha: 0.12),
                    side: BorderSide.none,
                    onPressed: () => onNavigateTab(3),
                  ),
                if (overdueCount > 0 && store.role.canManageDebts)
                  ActionChip(
                    avatar: const Icon(Icons.warning_amber_rounded, size: 17, color: AppTheme.danger),
                    label: Text('$overdueCount مديونيات متأخرة'),
                    backgroundColor: AppTheme.danger.withValues(alpha: 0.12),
                    side: BorderSide.none,
                    onPressed: () => onNavigateTab(2),
                  ),
              ],
            ),
            const SizedBox(height: 14),
          ],

          // Quick Actions
          Row(
            children: [
              _QuickAction(
                icon: Icons.receipt_long_rounded,
                label: 'فاتورة جديدة',
                color: AppTheme.primary,
                onTap: () => onNavigateTab(1),
              ),
              const SizedBox(width: 8),
              _QuickAction(
                icon: Icons.account_balance_wallet_rounded,
                label: 'المديونيات',
                color: AppTheme.danger,
                onTap: () => onNavigateTab(2),
              ),
              const SizedBox(width: 8),
              _QuickAction(
                icon: Icons.money_off_rounded,
                label: 'مصروف',
                color: AppTheme.accent,
                onTap: onOpenExpenses,
              ),
              const SizedBox(width: 8),
              _QuickAction(
                icon: Icons.people_alt_rounded,
                label: 'العملاء',
                color: AppTheme.info,
                onTap: onOpenParties,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // KPI Grid
          if (canProfit) ...[
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.72,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _KpiCard(
                  title: 'مديونيات ليا',
                  value: fmtMoney(store.totalReceivables, currency: c),
                  icon: Icons.call_received_rounded,
                  color: AppTheme.success,
                  onTap: () => onNavigateTab(2),
                ),
                _KpiCard(
                  title: 'مديونيات عليّا',
                  value: fmtMoney(store.totalPayables, currency: c),
                  icon: Icons.call_made_rounded,
                  color: AppTheme.danger,
                  onTap: () => onNavigateTab(2),
                ),
                _KpiCard(
                  title: 'مصاريف المشروع',
                  value: fmtMoney(store.totalExpenses(scope: 'مشروع'), currency: c),
                  icon: Icons.storefront_rounded,
                  color: AppTheme.accent,
                  onTap: onOpenExpenses,
                ),
                _KpiCard(
                  title: 'مصاريف شخصية',
                  value: fmtMoney(store.totalExpenses(scope: 'شخصي'), currency: c),
                  icon: Icons.person_rounded,
                  color: AppTheme.info,
                  onTap: onOpenExpenses,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Bar Chart
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'أداء آخر 6 شهور',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    MonthlyBarChart(data: monthly),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Donut Chart
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'توزيع المصروفات حسب البند',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    ExpenseDonutChart(breakdown: expMap, currency: c),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Recent Invoices
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('أحدث الفواتير',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              TextButton(
                onPressed: () => onNavigateTab(1),
                child: const Text('عرض الكل'),
              ),
            ],
          ),
          for (final inv in store.invoices.take(4))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: (inv.type == InvoiceType.sale
                            ? AppTheme.primary
                            : AppTheme.accent)
                        .withValues(alpha: 0.14),
                    child: Icon(
                      inv.type == InvoiceType.sale
                          ? Icons.trending_up_rounded
                          : Icons.shopping_cart_rounded,
                      color: inv.type == InvoiceType.sale
                          ? AppTheme.primary
                          : AppTheme.accent,
                      size: 20,
                    ),
                  ),
                  title: Text('${inv.number} • ${inv.partyName}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                  subtitle: Text(
                    '${inv.type == InvoiceType.sale ? 'بيع' : 'شراء'} • ${fmtDate(inv.date)}',
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        fmtMoney(inv.total, currency: c),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      if (inv.remaining > 0)
                        Text(
                          'متبقي ${fmtMoney(inv.remaining, currency: c)}',
                          style: const TextStyle(fontSize: 10.5, color: AppTheme.danger),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String label;
  final String value;
  const _HeroStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 11.5)),
        Text(value,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14.5)),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Column(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(height: 5),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.2, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(title,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12)),
                  ),
                  Icon(icon, size: 18, color: color),
                ],
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
