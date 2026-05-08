import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../features/pos/domain/entities/order.dart';
import 'package:intl/intl.dart';

class PDFService {
  static Future<void> generatePaymentSlip({
    required Order order,
    required OrderPayment payment,
    required String businessName,
  }) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text(businessName, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('PAYMENT RECEIPT', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Order #:'),
                  pw.Text(order.orderNumber),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Date:'),
                  pw.Text(dateFormat.format(payment.paymentDate)),
                ],
              ),
              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Payment Method:'),
                  pw.Text(payment.paymentMethod.toUpperCase()),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Amount Paid:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text('\$${payment.paidAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Total Amount:'),
                  pw.Text('\$${order.totalAmount.toStringAsFixed(2)}'),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Total Paid:'),
                  pw.Text('\$${order.paidAmount.toStringAsFixed(2)}'),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Remaining Balance:', style: pw.TextStyle(color: PdfColors.red)),
                  pw.Text('\$${order.outstanding.toStringAsFixed(2)}', style: pw.TextStyle(color: PdfColors.red)),
                ],
              ),
              pw.SizedBox(height: 30),
              pw.Text('Thank you for your business!', style: pw.TextStyle(fontStyle: pw.FontStyle.italic)),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> generateInvoice({
    required Order order,
    required String businessName,
    String? businessAddress,
    String? businessPhone,
  }) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(businessName, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                        if (businessAddress != null) pw.Text(businessAddress),
                        if (businessPhone != null) pw.Text(businessPhone),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('INVOICE', style: pw.TextStyle(fontSize: 32, fontWeight: pw.FontWeight.bold, color: PdfColors.blue)),
                        pw.Text('Order #: ${order.orderNumber}'),
                        pw.Text('Date: ${dateFormat.format(order.saleDate)}'),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 40),
                pw.Text('Order Details', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                pw.Divider(),
                pw.SizedBox(height: 10),
                
                // Table Header
                pw.Row(
                  children: [
                    pw.Expanded(flex: 3, child: pw.Text('Item', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(child: pw.Text('Qty', style: pw.TextStyle(fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.center)),
                    pw.Expanded(child: pw.Text('Price', style: pw.TextStyle(fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right)),
                    pw.Expanded(child: pw.Text('Total', style: pw.TextStyle(fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right)),
                  ],
                ),
                pw.SizedBox(height: 10),
                pw.Divider(),

                // Table Items
                if (order.items != null)
                  ...order.items!.map((item) => pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(vertical: 4),
                    child: pw.Row(
                      children: [
                        pw.Expanded(flex: 3, child: pw.Text('Product #${item.itemId}')), // In real case, you'd join with product name
                        pw.Expanded(child: pw.Text(item.quantity.toStringAsFixed(2), textAlign: pw.TextAlign.center)),
                        pw.Expanded(child: pw.Text('\$${item.unitPrice.toStringAsFixed(2)}', textAlign: pw.TextAlign.right)),
                        pw.Expanded(child: pw.Text('\$${item.lineTotal.toStringAsFixed(2)}', textAlign: pw.TextAlign.right)),
                      ],
                    ),
                  )),

                pw.SizedBox(height: 40),
                pw.Divider(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        _buildTotalRow('Subtotal', '\$${order.subtotal.toStringAsFixed(2)}'),
                        if (order.taxAmount > 0) _buildTotalRow('Tax', '\$${order.taxAmount.toStringAsFixed(2)}'),
                        if (order.discountAmount > 0) _buildTotalRow('Discount', '-\$${order.discountAmount.toStringAsFixed(2)}'),
                        if (order.transportCharge > 0) _buildTotalRow('Transport', '\$${order.transportCharge.toStringAsFixed(2)}'),
                        pw.SizedBox(width: 150, child: pw.Divider()),
                        _buildTotalRow('Total', '\$${order.totalAmount.toStringAsFixed(2)}', isBold: true),
                        _buildTotalRow('Amount Paid', '\$${order.paidAmount.toStringAsFixed(2)}', color: PdfColors.green),
                        _buildTotalRow('Outstanding', '\$${order.outstanding.toStringAsFixed(2)}', color: PdfColors.red, isBold: true),
                      ],
                    ),
                  ],
                ),
                pw.Spacer(),
                pw.Center(child: pw.Text('Thank you for shopping with us!', style: pw.TextStyle(fontStyle: pw.FontStyle.italic))),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> generatePaymentHistory({
    required Order order,
    required List<OrderPayment> payments,
    required String businessName,
  }) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(businessName, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 10),
                pw.Text('PAYMENT HISTORY REPORT', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                pw.Divider(),
                pw.SizedBox(height: 20),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Order #: ${order.orderNumber}'),
                    pw.Text('Total Amount: \$${order.totalAmount.toStringAsFixed(2)}'),
                  ],
                ),
                pw.SizedBox(height: 20),
                pw.Text('Transactions:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 10),
                pw.TableHelper.fromTextArray(
                  headers: ['Date', 'Method', 'Amount'],
                  data: payments.map((p) => [
                    dateFormat.format(p.paymentDate),
                    p.paymentMethod.toUpperCase(),
                    '\$${p.paidAmount.toStringAsFixed(2)}',
                  ]).toList(),
                ),
                pw.SizedBox(height: 30),
                pw.Divider(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('Total Paid: \$${order.paidAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text('Remaining Balance: \$${order.outstanding.toStringAsFixed(2)}', 
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.red)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static pw.Widget _buildTotalRow(String label, String value, {bool isBold = false, PdfColor? color}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.SizedBox(width: 100, child: pw.Text(label, style: pw.TextStyle(fontWeight: isBold ? pw.FontWeight.bold : null))),
          pw.SizedBox(width: 80, child: pw.Text(value, textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: isBold ? pw.FontWeight.bold : null, color: color))),
        ],
      ),
    );
  }

  static Future<void> generateAnalyticsReport({
    required String businessName,
    required String period,
    required double revenue,
    required double profit,
    required double cost,
    required int totalOrders,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(32),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(businessName, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 8),
                pw.Text('Sales Analytics Report - $period', style: pw.TextStyle(fontSize: 18)),
                pw.Divider(height: 32),
                
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatCard('Total Revenue', '\$${revenue.toStringAsFixed(2)}'),
                    _buildStatCard('Total Profit', '\$${profit.toStringAsFixed(2)}'),
                  ],
                ),
                pw.SizedBox(height: 16),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatCard('Total Cost', '\$${cost.toStringAsFixed(2)}'),
                    _buildStatCard('Total Orders', totalOrders.toString()),
                  ],
                ),

                pw.SizedBox(height: 40),
                pw.Text('Summary', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 8),
                pw.Text('This report summarizes the financial performance for the selected period.'),
                
                pw.Spacer(),
                pw.Align(
                  alignment: pw.Alignment.center,
                  child: pw.Text('Generated on ${DateFormat('dd MMM yyyy').format(DateTime.now())}'),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static pw.Widget _buildStatCard(String label, String value) {
    return pw.Container(
      width: 200,
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: pw.TextStyle(color: PdfColors.grey700, fontSize: 12)),
          pw.SizedBox(height: 4),
          pw.Text(value, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }
}
