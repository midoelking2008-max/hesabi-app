import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/models.dart';
import '../theme.dart';

class PdfService {
  static Future<pw.ThemeData> _loadArabicTheme() async {
    final reg = pw.Font.ttf(await rootBundle.load('assets/fonts/Cairo-Regular.ttf'));
    final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/Cairo-Bold.ttf'));
    return pw.ThemeData.withFont(base: reg, bold: bold);
  }

  static Future<void> printInvoice(Invoice inv, AppSettings settings) async {
    final theme = await _loadArabicTheme();
    final doc = pw.Document(theme: theme);
    final teal = PdfColor.fromHex('#0F766E');
    final lightBg = PdfColor.fromHex('#F0FDFA');
    final borderCol = PdfColor.fromHex('#CBD5E1');
    final title = inv.type == InvoiceType.sale ? 'فاتورة مبيعات' : 'فاتورة مشتريات';

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: teal,
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(settings.businessName,
                          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                      if (settings.businessAddress.isNotEmpty)
                        pw.Text(settings.businessAddress,
                            style: const pw.TextStyle(fontSize: 10, color: PdfColors.white)),
                      if (settings.businessPhone.isNotEmpty)
                        pw.Text('هاتف: ${settings.businessPhone}',
                            style: const pw.TextStyle(fontSize: 10, color: PdfColors.white)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(title,
                          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                      pw.Text('رقم: ${inv.number}',
                          style: const pw.TextStyle(fontSize: 11, color: PdfColors.white)),
                      pw.Text('التاريخ: ${fmtDate(inv.date)}',
                          style: const pw.TextStyle(fontSize: 10, color: PdfColors.white)),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: lightBg,
                border: pw.Border.all(color: borderCol),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('${inv.type == InvoiceType.sale ? 'العميل' : 'المورد'}: ${inv.partyName}',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                  pw.Text('أعدّها: ${inv.createdBy}', style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
            pw.Table(
              border: pw.TableBorder.all(color: borderCol, width: 0.7),
              columnWidths: {
                0: const pw.FlexColumnWidth(1.4),
                1: const pw.FlexColumnWidth(1.2),
                2: const pw.FlexColumnWidth(1),
                3: const pw.FlexColumnWidth(3),
              },
              children: [
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: teal),
                  children: [
                    _hdrCell('الإجمالي'),
                    _hdrCell('سعر الوحدة'),
                    _hdrCell('الكمية'),
                    _hdrCell('الصنف'),
                  ],
                ),
                ...inv.items.map(
                  (item) => pw.TableRow(
                    children: [
                      _bodyCell(fmtMoney(item.total, currency: settings.currency)),
                      _bodyCell(fmtMoney(item.unitPrice, currency: settings.currency)),
                      _bodyCell(item.quantity == item.quantity.roundToDouble()
                          ? item.quantity.toInt().toString()
                          : item.quantity.toString()),
                      _bodyCell(item.name, align: pw.TextAlign.right),
                    ],
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 16),
            pw.Align(
              alignment: pw.Alignment.centerLeft,
              child: pw.Container(
                width: 240,
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: borderCol),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  children: [
                    _sumRow('المجموع الفرعي', fmtMoney(inv.subtotal, currency: settings.currency)),
                    if (inv.discount > 0)
                      _sumRow('الخصم', '- ${fmtMoney(inv.discount, currency: settings.currency)}'),
                    if (inv.taxEnabled)
                      _sumRow('ضريبة القيمة المضافة (${inv.taxRate.toStringAsFixed(0)}%)',
                          fmtMoney(inv.taxAmount, currency: settings.currency)),
                    pw.Divider(),
                    _sumRow('الإجمالي النهائي', fmtMoney(inv.total, currency: settings.currency), bold: true),
                    _sumRow('المدفوع', fmtMoney(inv.paidAmount, currency: settings.currency)),
                    _sumRow('المتبقي', fmtMoney(inv.remaining, currency: settings.currency), bold: true),
                  ],
                ),
              ),
            ),
            if (inv.notes.isNotEmpty) ...[
              pw.SizedBox(height: 14),
              pw.Text('ملاحظات: ${inv.notes}', style: const pw.TextStyle(fontSize: 10)),
            ],
            pw.Spacer(),
            pw.Divider(color: borderCol),
            pw.Center(
              child: pw.Text('تم إصدار الفاتورة بواسطة تطبيق حساباتي — شكراً لتعاملكم معنا',
                  style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
            ),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(
      name: '${inv.number}.pdf',
      onLayout: (format) async => doc.save(),
    );
  }

  static Future<void> printStatement(
    Party party,
    List<StatementLine> lines,
    double finalBalance,
    AppSettings settings,
  ) async {
    final theme = await _loadArabicTheme();
    final doc = pw.Document(theme: theme);
    final teal = PdfColor.fromHex('#0F766E');
    final borderCol = PdfColor.fromHex('#CBD5E1');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Text('${settings.businessName} — كشف حساب',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: teal)),
          pw.SizedBox(height: 4),
          pw.Text('${party.type == PartyType.customer ? 'العميل' : 'المورد'}: ${party.name}  |  هاتف: ${party.phone}'),
          pw.Text('تاريخ التقرير: ${fmtDate(DateTime.now())}', style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 12),
          pw.Table(
            border: pw.TableBorder.all(color: borderCol, width: 0.6),
            children: [
              pw.TableRow(
                decoration: pw.BoxDecoration(color: teal),
                children: [
                  _hdrCell('الرصيد'),
                  _hdrCell('له'),
                  _hdrCell('عليه'),
                  _hdrCell('البيان'),
                  _hdrCell('التاريخ'),
                ],
              ),
              ...lines.map((l) => pw.TableRow(
                    children: [
                      _bodyCell(fmtMoney(l.balanceAfter, currency: settings.currency)),
                      _bodyCell(l.credit > 0 ? fmtMoney(l.credit, currency: settings.currency) : '-'),
                      _bodyCell(l.debit > 0 ? fmtMoney(l.debit, currency: settings.currency) : '-'),
                      _bodyCell(l.description, align: pw.TextAlign.right),
                      _bodyCell(fmtDate(l.date)),
                    ],
                  )),
            ],
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            'الرصيد الحالي: ${fmtMoney(finalBalance.abs(), currency: settings.currency)} (${finalBalance > 0 ? 'عليه لنا' : finalBalance < 0 ? 'له علينا' : 'حساب متزن'})',
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      name: 'statement_${party.name}.pdf',
      onLayout: (format) async => doc.save(),
    );
  }

  static Future<void> printDebtsReport(List<DebtRecord> debts, AppSettings settings) async {
    final theme = await _loadArabicTheme();
    final doc = pw.Document(theme: theme);
    final teal = PdfColor.fromHex('#0F766E');
    final borderCol = PdfColor.fromHex('#CBD5E1');
    final owedToMe = debts
        .where((d) => d.direction == DebtDirection.owedToMe && !d.isSettled)
        .fold(0.0, (s, d) => s + d.remaining);
    final iOwe = debts
        .where((d) => d.direction == DebtDirection.iOwe && !d.isSettled)
        .fold(0.0, (s, d) => s + d.remaining);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Text('${settings.businessName} — تقرير المديونيات',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: teal)),
          pw.Text('التاريخ: ${fmtDate(DateTime.now())}', style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 10),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('إجمالي اللي ليا: ${fmtMoney(owedToMe, currency: settings.currency)}',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text('إجمالي اللي عليّا: ${fmtMoney(iOwe, currency: settings.currency)}',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Table(
            border: pw.TableBorder.all(color: borderCol, width: 0.6),
            children: [
              pw.TableRow(
                decoration: pw.BoxDecoration(color: teal),
                children: [
                  _hdrCell('الاستحقاق'),
                  _hdrCell('المتبقي'),
                  _hdrCell('النوع'),
                  _hdrCell('الشخص'),
                  _hdrCell('البيان'),
                ],
              ),
              ...debts.map((d) => pw.TableRow(
                    children: [
                      _bodyCell(fmtDate(d.dueDate)),
                      _bodyCell(fmtMoney(d.remaining, currency: settings.currency)),
                      _bodyCell(d.direction == DebtDirection.owedToMe ? 'ليا عنده' : 'عليّا ليه'),
                      _bodyCell(d.personName),
                      _bodyCell('${d.title} (${d.scope})', align: pw.TextAlign.right),
                    ],
                  )),
            ],
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      name: 'debts_report.pdf',
      onLayout: (format) async => doc.save(),
    );
  }

  static pw.Widget _hdrCell(String text) => pw.Padding(
        padding: const pw.EdgeInsets.all(6),
        child: pw.Text(text,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(color: PdfColors.white, fontSize: 10, fontWeight: pw.FontWeight.bold)),
      );

  static pw.Widget _bodyCell(String text, {pw.TextAlign align = pw.TextAlign.center}) => pw.Padding(
        padding: const pw.EdgeInsets.all(6),
        child: pw.Text(text, textAlign: align, style: const pw.TextStyle(fontSize: 9.5)),
      );

  static pw.Widget _sumRow(String label, String val, {bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(label,
                style: pw.TextStyle(
                    fontSize: bold ? 11 : 10,
                    fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
            pw.Text(val,
                style: pw.TextStyle(
                    fontSize: bold ? 11 : 10,
                    fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
          ],
        ),
      );
}
