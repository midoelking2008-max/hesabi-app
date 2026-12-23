import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../theme.dart';

class MonthlyBarChart extends StatelessWidget {
  final List<MonthlySummary> data;
  const MonthlyBarChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppTheme.darkMuted : AppTheme.lightMuted;
    final gridColor = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    return Column(
      children: [
        SizedBox(
          height: 175,
          width: double.infinity,
          child: CustomPaint(
            painter: _BarChartPainter(
              data: data,
              textColor: textColor,
              gridColor: gridColor,
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Wrap(
          spacing: 14,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            _LegendDot(color: AppTheme.primary, label: 'المبيعات'),
            _LegendDot(color: AppTheme.danger, label: 'المصروفات'),
            _LegendDot(color: AppTheme.accent, label: 'الربح'),
          ],
        ),
      ],
    );
  }
}

class _BarChartPainter extends CustomPainter {
  final List<MonthlySummary> data;
  final Color textColor;
  final Color gridColor;

  _BarChartPainter({
    required this.data,
    required this.textColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    const bottomPad = 24.0;
    const topPad = 12.0;
    final chartH = size.height - bottomPad - topPad;

    double maxVal = 100;
    for (final m in data) {
      maxVal = math.max(maxVal, math.max(m.sales, math.max(m.expenses, m.profit.abs())));
    }
    maxVal *= 1.15;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.8;
    for (int i = 0; i <= 3; i++) {
      final y = topPad + chartH * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final slotW = size.width / data.length;
    final barW = math.min(12.0, slotW * 0.22);

    final salesPaint = Paint()..color = AppTheme.primary;
    final expPaint = Paint()..color = AppTheme.danger;
    final profitPaint = Paint()..color = AppTheme.accent;

    for (int i = 0; i < data.length; i++) {
      final item = data[i];
      final cx = slotW * i + slotW / 2;

      void drawBar(double val, double offsetX, Paint paint) {
        final h = (val.clamp(0, maxVal) / maxVal) * chartH;
        final rect = RRect.fromRectAndCorners(
          Rect.fromLTWH(cx + offsetX - barW / 2, topPad + chartH - h, barW, math.max(h, 2)),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        );
        canvas.drawRRect(rect, paint);
      }

      drawBar(item.sales, -barW - 2, salesPaint);
      drawBar(item.expenses, 0, expPaint);
      drawBar(item.profit > 0 ? item.profit : 0, barW + 2, profitPaint);

      final tp = TextPainter(
        text: TextSpan(
          text: item.label,
          style: TextStyle(fontFamily: 'Cairo', fontSize: 10, color: textColor),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      tp.paint(canvas, Offset(cx - tp.width / 2, size.height - bottomPad + 5));
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) => true;
}

class ExpenseDonutChart extends StatelessWidget {
  final Map<String, double> breakdown;
  final String currency;

  const ExpenseDonutChart({
    super.key,
    required this.breakdown,
    required this.currency,
  });

  static const _palette = [
    Color(0xFF0F766E),
    Color(0xFFD97706),
    Color(0xFFDC2626),
    Color(0xFF0369A1),
    Color(0xFF15803D),
    Color(0xFF64748B),
  ];

  @override
  Widget build(BuildContext context) {
    final total = breakdown.values.fold(0.0, (s, v) => s + v);
    if (total <= 0) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: Text('لا توجد مصروفات مسجلة بعد')),
      );
    }
    final entries = breakdown.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        SizedBox(
          width: 120,
          height: 120,
          child: CustomPaint(
            painter: _DonutPainter(
              values: entries.map((e) => e.value).toList(),
              colors: _palette,
              holeColor: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('الإجمالي', style: TextStyle(fontSize: 10)),
                  Text(
                    total.round().toString(),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < entries.length && i < 5; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _palette[i % _palette.length],
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(entries[i].key,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12.5)),
                      ),
                      Text(
                        '${((entries[i].value / total) * 100).round()}%',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  final Color holeColor;

  _DonutPainter({required this.values, required this.colors, required this.holeColor});

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold(0.0, (s, v) => s + v);
    if (total <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    double start = -math.pi / 2;
    for (int i = 0; i < values.length; i++) {
      final sweep = (values[i] / total) * 2 * math.pi;
      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.fill;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep - 0.03,
        true,
        paint,
      );
      start += sweep;
    }
    canvas.drawCircle(center, radius * 0.58, Paint()..color = holeColor);
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => true;
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
