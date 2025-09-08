// import 'dart:io';
// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/ui/home/deposit/add-card/transactionModel.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/bottomsheet-widgets.dart';
// import 'package:mxe_mobile/widgets/toast.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:share_plus/share_plus.dart';

// class ShareBottomSheet extends StatelessWidget {
//   final TransactionModel transaction;

//   const ShareBottomSheet({super.key, required this.transaction});

//   @override
//   Widget build(BuildContext context) {
//     return ClipRRect(
//       borderRadius: const BorderRadius.only(
//           topLeft: Radius.circular(20), topRight: Radius.circular(20)),
//       child: SingleChildScrollView(
//         child: Container(
//           padding:
//               EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
//           color: AppColors.bgColor,
//           child: Padding(
//             padding:
//                 const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 8.0.sbH,
//                 const SheetHandle(),
//                 36.0.sbH,
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     GestureDetector(
//                       behavior: HitTestBehavior.opaque,
//                       onTap: () => _shareAsPDF(context),
//                       child: Column(
//                         children: [
//                           SvgPicture.asset('pdf'.svg),
//                           4.sbH,
//                           AutoSizeText(
//                             "Share as PDF",
//                             style: GoogleFonts.plusJakartaSans(
//                               fontWeight: FontWeight.w400,
//                               fontSize: 16,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     24.sbW,
//                     GestureDetector(
//                       behavior: HitTestBehavior.opaque,
//                       onTap: () => _shareAsImage(context),
//                       child: Column(
//                         children: [
//                           SvgPicture.asset('image'.svg),
//                           4.sbH,
//                           AutoSizeText(
//                             "Share as Image",
//                             style: GoogleFonts.plusJakartaSans(
//                               fontWeight: FontWeight.w400,
//                               fontSize: 16,
//                             ),
//                           ),
//                         ],
//                       ),
//                     )
//                   ],
//                 ),
//                 32.sbH,
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Future<void> _shareAsPDF(BuildContext context) async {
//     try {
//       Navigator.pop(context);
//       showCustomToast("Generating PDF...");

//       // Generate PDF
//       final pdf = await _generatePDF();

//       // Save to temporary directory
//       final output = await getTemporaryDirectory();
//       final file = File(
//           '${output.path}/receipt_${DateTime.now().millisecondsSinceEpoch}.pdf');
//       await file.writeAsBytes(await pdf.save());

//       // Share the PDF
//       await Share.shareXFiles([XFile(file.path)], text: 'Transaction Receipt');

//       showCustomToast("PDF shared successfully!");
//     } catch (e) {
//       showCustomToast("Error generating PDF");
//     }
//   }

//   Future<pw.Document> _generatePDF() async {
//     final pdf = pw.Document();

//     pdf.addPage(
//       pw.Page(
//         pageFormat: PdfPageFormat.a4,
//         build: (pw.Context context) {
//           return pw.Column(
//             crossAxisAlignment: pw.CrossAxisAlignment.start,
//             children: [
//               // Header
//               pw.Center(
//                 child: pw.Text(
//                   'MXE Transaction Receipt',
//                   style: pw.TextStyle(
//                       fontSize: 24, fontWeight: pw.FontWeight.bold),
//                 ),
//               ),
//               pw.SizedBox(height: 30),

//               // Amount
//               pw.Center(
//                 child: pw.Column(
//                   children: [
//                     pw.Text('Transaction Amount',
//                         style: pw.TextStyle(fontSize: 16)),
//                     pw.SizedBox(height: 10),
//                     pw.Text(
//                       'NGN ${transaction.amount}',
//                       style: pw.TextStyle(
//                           fontSize: 28, fontWeight: pw.FontWeight.bold),
//                     ),
//                   ],
//                 ),
//               ),
//               pw.SizedBox(height: 30),

//               // Details
//               pw.Container(
//                 padding: pw.EdgeInsets.all(16),
//                 decoration: pw.BoxDecoration(
//                   border: pw.Border.all(color: PdfColors.grey300),
//                   borderRadius: pw.BorderRadius.circular(8),
//                 ),
//                 child: pw.Column(
//                   children: [
//                     _buildPDFRow(
//                         'Date & Time', _cleanText(transaction.dateTime)),
//                     _buildPDFRow('Status', _cleanText(transaction.status)),
//                     _buildPDFRow('Transaction Type',
//                         _cleanText(transaction.transactionType)),
//                     _buildPDFRow('Reference Number',
//                         _cleanText(transaction.referenceNumber)),
//                     _buildPDFRow('Source', _cleanText(transaction.source)),
//                     _buildPDFRow('Details', _cleanText(transaction.details)),
//                   ],
//                 ),
//               ),

//               pw.SizedBox(height: 40),

//               // Footer
//               pw.Center(
//                 child: pw.Text(
//                   'Thank you for using MXE',
//                   style: pw.TextStyle(fontSize: 14, color: PdfColors.grey600),
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );

//     return pdf;
//   }

//   String _cleanText(String text) {
//     // Replace ₦ symbol with NGN to avoid font issues
//     return text.replaceAll('₦', 'NGN ');
//   }

//   pw.Widget _buildPDFRow(String title, String value) {
//     return pw.Padding(
//       padding: pw.EdgeInsets.symmetric(vertical: 8),
//       child: pw.Row(
//         mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//         children: [
//           pw.Text(title, style: pw.TextStyle(fontSize: 14)),
//           pw.Expanded(
//             child: pw.Text(
//               value,
//               style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
//               textAlign: pw.TextAlign.right,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _shareAsImage(BuildContext context) {
//     Navigator.pop(context);
//   }
// }

// shareBottomSheet(BuildContext context, TransactionModel transaction) {
//   showModalBottomSheet(
//       enableDrag: true,
//       isDismissible: true,
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) {
//         return ShareBottomSheet(transaction: transaction);
//       });
// }

// import 'dart:io';
// import 'dart:typed_data';
// import 'dart:ui' as ui;
// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/rendering.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mxe_mobile/core/styles/color-styles.dart';
// import 'package:mxe_mobile/ui/home/deposit/add-card/transactionModel.dart';
// import 'package:mxe_mobile/utils/string-extensions.dart';
// import 'package:mxe_mobile/utils/widget_extensions.dart';
// import 'package:mxe_mobile/widgets/bottomsheet-widgets.dart';
// import 'package:mxe_mobile/widgets/toast.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:share_plus/share_plus.dart';

// class ShareBottomSheet extends StatelessWidget {
//   final TransactionModel transaction;

//   const ShareBottomSheet({super.key, required this.transaction});

//   @override
//   Widget build(BuildContext context) {
//     return ClipRRect(
//       borderRadius: const BorderRadius.only(
//           topLeft: Radius.circular(20), topRight: Radius.circular(20)),
//       child: SingleChildScrollView(
//         child: Container(
//           padding:
//               EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
//           color: AppColors.bgColor,
//           child: Padding(
//             padding:
//                 const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 8.0.sbH,
//                 const SheetHandle(),
//                 36.0.sbH,
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     GestureDetector(
//                       behavior: HitTestBehavior.opaque,
//                       onTap: () => _shareAsPDF(context),
//                       child: Column(
//                         children: [
//                           SvgPicture.asset('pdf'.svg),
//                           4.sbH,
//                           AutoSizeText(
//                             "Share as PDF",
//                             style: GoogleFonts.plusJakartaSans(
//                               fontWeight: FontWeight.w400,
//                               fontSize: 16,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     24.sbW,
//                     GestureDetector(
//                       behavior: HitTestBehavior.opaque,
//                       onTap: () => _shareAsImage(context),
//                       child: Column(
//                         children: [
//                           SvgPicture.asset('image'.svg),
//                           4.sbH,
//                           AutoSizeText(
//                             "Share as Image",
//                             style: GoogleFonts.plusJakartaSans(
//                               fontWeight: FontWeight.w400,
//                               fontSize: 16,
//                             ),
//                           ),
//                         ],
//                       ),
//                     )
//                   ],
//                 ),
//                 32.sbH,
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Future<void> _shareAsPDF(BuildContext context) async {
//     try {
//       Navigator.pop(context);
//       showCustomToast("Generating PDF...");

//       // Generate PDF
//       final pdf = await _generatePDF();

//       // Save to temporary directory
//       final output = await getTemporaryDirectory();
//       final file = File(
//           '${output.path}/receipt_${DateTime.now().millisecondsSinceEpoch}.pdf');
//       await file.writeAsBytes(await pdf.save());

//       // Share the PDF
//       await Share.shareXFiles([XFile(file.path)], text: 'Transaction Receipt');

//       showCustomToast("PDF shared successfully!");
//     } catch (e) {
//       showCustomToast("Error generating PDF");
//     }
//   }

//   Future<pw.Document> _generatePDF() async {
//     final pdf = pw.Document();

//     pdf.addPage(
//       pw.Page(
//         pageFormat: PdfPageFormat.a4,
//         build: (pw.Context context) {
//           return pw.Column(
//             crossAxisAlignment: pw.CrossAxisAlignment.start,
//             children: [
//               // Header
//               pw.Center(
//                 child: pw.Text(
//                   'MXE Transaction Receipt',
//                   style: pw.TextStyle(
//                       fontSize: 24, fontWeight: pw.FontWeight.bold),
//                 ),
//               ),
//               pw.SizedBox(height: 30),

//               // Amount
//               pw.Center(
//                 child: pw.Column(
//                   children: [
//                     pw.Text('Transaction Amount',
//                         style: pw.TextStyle(fontSize: 16)),
//                     pw.SizedBox(height: 10),
//                     pw.Text(
//                       'NGN ${transaction.amount}',
//                       style: pw.TextStyle(
//                           fontSize: 28, fontWeight: pw.FontWeight.bold),
//                     ),
//                   ],
//                 ),
//               ),
//               pw.SizedBox(height: 30),

//               // Details
//               pw.Container(
//                 padding: pw.EdgeInsets.all(16),
//                 decoration: pw.BoxDecoration(
//                   border: pw.Border.all(color: PdfColors.grey300),
//                   borderRadius: pw.BorderRadius.circular(8),
//                 ),
//                 child: pw.Column(
//                   children: [
//                     _buildPDFRow(
//                         'Date & Time', _cleanText(transaction.dateTime)),
//                     _buildPDFRow('Status', _cleanText(transaction.status)),
//                     _buildPDFRow('Transaction Type',
//                         _cleanText(transaction.transactionType)),
//                     _buildPDFRow('Reference Number',
//                         _cleanText(transaction.referenceNumber)),
//                     _buildPDFRow('Source', _cleanText(transaction.source)),
//                     _buildPDFRow('Details', _cleanText(transaction.details)),
//                   ],
//                 ),
//               ),

//               pw.SizedBox(height: 40),

//               // Footer
//               pw.Center(
//                 child: pw.Text(
//                   'Thank you for using MXE',
//                   style: pw.TextStyle(fontSize: 14, color: PdfColors.grey600),
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );

//     return pdf;
//   }

//   String _cleanText(String text) {
//     // Replace ₦ symbol with NGN to avoid font issues
//     return text.replaceAll('₦', 'NGN ');
//   }

//   pw.Widget _buildPDFRow(String title, String value) {
//     return pw.Padding(
//       padding: pw.EdgeInsets.symmetric(vertical: 8),
//       child: pw.Row(
//         mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//         children: [
//           pw.Text(title, style: pw.TextStyle(fontSize: 14)),
//           pw.Expanded(
//             child: pw.Text(
//               value,
//               style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
//               textAlign: pw.TextAlign.right,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _shareAsImage(BuildContext context) async {
//     try {
//       Navigator.pop(context);
//       showCustomToast("Generating image...");

//       // Create a GlobalKey for the receipt widget
//       final GlobalKey receiptKey = GlobalKey();

//       // Show the receipt widget temporarily to capture it
//       await showDialog(
//         context: context,
//         barrierColor: Colors.transparent,
//         builder: (context) => Material(
//           color: Colors.transparent,
//           child: Transform.translate(
//             offset: const Offset(0, -2000), // Move off-screen
//             child: RepaintBoundary(
//               key: receiptKey,
//               child: _buildReceiptWidget(),
//             ),
//           ),
//         ),
//       );

//       // Give a moment for the widget to render
//       await Future.delayed(const Duration(milliseconds: 100));

//       // Capture the widget as image
//       final RenderRepaintBoundary boundary = receiptKey.currentContext!
//           .findRenderObject() as RenderRepaintBoundary;
//       final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
//       final ByteData? byteData =
//           await image.toByteData(format: ui.ImageByteFormat.png);
//       final Uint8List pngBytes = byteData!.buffer.asUint8List();

//       // Save to temporary directory
//       final output = await getTemporaryDirectory();
//       final file = File(
//           '${output.path}/receipt_${DateTime.now().millisecondsSinceEpoch}.png');
//       await file.writeAsBytes(pngBytes);

//       // Share the image
//       await Share.shareXFiles([XFile(file.path)], text: 'Transaction Receipt');

//       Navigator.pop(context); // Close the invisible dialog
//       showCustomToast("Image shared successfully!");
//     } catch (e) {
//       showCustomToast("Error generating image");
//     }
//   }

//   Widget _buildReceiptWidget() {
//     return Container(
//       width: 400,
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.1),
//             blurRadius: 10,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Header
//           Text(
//             'MXE Transaction Receipt',
//             style: GoogleFonts.plusJakartaSans(
//               fontSize: 24,
//               fontWeight: FontWeight.bold,
//               color: AppColors.bgContrast,
//             ),
//           ),
//           const SizedBox(height: 30),

//           // Amount
//           Column(
//             children: [
//               Text(
//                 'Transaction Amount',
//                 style: GoogleFonts.plusJakartaSans(
//                   fontSize: 16,
//                   color: AppColors.textLight,
//                 ),
//               ),
//               const SizedBox(height: 10),
//               Text(
//                 '₦${transaction.amount}',
//                 style: GoogleFonts.plusJakartaSans(
//                   fontSize: 32,
//                   fontWeight: FontWeight.bold,
//                   color: AppColors.bgContrast,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 30),

//           // Details
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               border: Border.all(color: AppColors.border),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Column(
//               children: [
//                 _buildImageRow('Date & Time', transaction.dateTime),
//                 _buildImageRow('Status', transaction.status),
//                 _buildImageRow('Transaction Type', transaction.transactionType),
//                 _buildImageRow('Reference Number', transaction.referenceNumber),
//                 _buildImageRow('Source', transaction.source),
//                 _buildImageRow('Details', transaction.details),
//               ],
//             ),
//           ),

//           const SizedBox(height: 30),

//           // Footer
//           Text(
//             'Thank you for using MXE',
//             style: GoogleFonts.plusJakartaSans(
//               fontSize: 14,
//               color: AppColors.textLight,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildImageRow(String title, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             title,
//             style: GoogleFonts.plusJakartaSans(
//               fontSize: 14,
//               color: AppColors.textLight,
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               style: GoogleFonts.plusJakartaSans(
//                 fontSize: 14,
//                 fontWeight: FontWeight.bold,
//                 color: AppColors.bgContrast,
//               ),
//               textAlign: TextAlign.right,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// shareBottomSheet(BuildContext context, TransactionModel transaction) {
//   showModalBottomSheet(
//       enableDrag: true,
//       isDismissible: true,
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) {
//         return ShareBottomSheet(transaction: transaction);
//       });
// }

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mxe_mobile/core/styles/color-styles.dart';
import 'package:mxe_mobile/ui/home/deposit/add-card/transactionModel.dart';
import 'package:mxe_mobile/utils/string-extensions.dart';
import 'package:mxe_mobile/utils/widget_extensions.dart';
import 'package:mxe_mobile/widgets/bottomsheet-widgets.dart';
import 'package:mxe_mobile/widgets/toast.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class ShareBottomSheet extends StatelessWidget {
  final TransactionModel transaction;

  const ShareBottomSheet({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      child: SingleChildScrollView(
        child: Container(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          color: AppColors.bgColor,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                8.0.sbH,
                const SheetHandle(),
                36.0.sbH,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => shareAsPDF(context),
                      child: Column(
                        children: [
                          SvgPicture.asset('pdf'.svg),
                          4.sbH,
                          AutoSizeText(
                            "Share as PDF",
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w400,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    24.sbW,
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => shareAsImage(context),
                      child: Column(
                        children: [
                          SvgPicture.asset('image'.svg),
                          4.sbH,
                          AutoSizeText(
                            "Share as Image",
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w400,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
                32.sbH,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> shareAsPDF(BuildContext context) async {
    try {
      Navigator.pop(context);
      showCustomToast("Generating PDF...");

      // Generate PDF
      final pdf = await generatePDF();

      // Save to temporary directory
      final output = await getTemporaryDirectory();
      final file = File(
          '${output.path}/receipt_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(await pdf.save());

      // Share the PDF
      await Share.shareXFiles([XFile(file.path)], text: 'Transaction Receipt');

      showCustomToast("PDF shared successfully!");
    } catch (e) {
      debugPrint('PDF generation error: $e');
      showCustomToast("Error generating PDF");
    }
  }

  Future<pw.Document> generatePDF() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Text(
                  'MXE Transaction Receipt',
                  style: pw.TextStyle(
                      fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.SizedBox(height: 30),

              // Amount
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text('Transaction Amount',
                        style: pw.TextStyle(fontSize: 16)),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'NGN ${transaction.amount}',
                      style: pw.TextStyle(
                          fontSize: 28, fontWeight: pw.FontWeight.bold),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 30),

              // Details
              pw.Container(
                padding: pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  children: [
                    buildPDFRow('Date & Time', cleanText(transaction.dateTime)),
                    buildPDFRow('Status', cleanText(transaction.status)),
                    buildPDFRow('Transaction Type',
                        cleanText(transaction.transactionType)),
                    buildPDFRow('Reference Number',
                        cleanText(transaction.referenceNumber)),
                    buildPDFRow('Source', cleanText(transaction.source)),
                    buildPDFRow('Details', cleanText(transaction.details)),
                  ],
                ),
              ),

              pw.SizedBox(height: 40),

              // Footer
              pw.Center(
                child: pw.Text(
                  'Thank you for using MXE',
                  style: pw.TextStyle(fontSize: 14, color: PdfColors.grey600),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  String cleanText(String text) {
    return text.replaceAll('₦', 'NGN ');
  }

  pw.Widget buildPDFRow(String title, String value) {
    return pw.Padding(
      padding: pw.EdgeInsets.symmetric(vertical: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(title, style: pw.TextStyle(fontSize: 14)),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
              textAlign: pw.TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> shareAsImage(BuildContext context) async {
    try {
      Navigator.pop(context);
      showCustomToast("Generating image...");

      // Create image directly without using dialog or widget rendering
      final imageBytes = await generateReceiptImage();

      // Save to temporary directory
      final output = await getTemporaryDirectory();
      final file = File(
          '${output.path}/receipt_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(imageBytes);

      // Share the image
      await Share.shareXFiles([XFile(file.path)], text: 'Transaction Receipt');

      showCustomToast("Image shared successfully!");
    } catch (e) {
      debugPrint('Image generation error: $e');
      showCustomToast("Error generating image");
    }
  }

  Future<Uint8List> generateReceiptImage() async {
    // Create a PictureRecorder to draw the receipt
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    const double width = 400;
    const double height = 600;

    // Draw background
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, 0, width, height), bgPaint);

    // Draw content using TextPainter for better performance
    double yPosition = 40;

    // Header
    yPosition = drawText(
      canvas,
      'MXE Transaction Receipt',
      width / 2,
      yPosition,
      TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
      TextAlign.center,
    );

    yPosition += 40;

    // Transaction Amount Label
    yPosition = drawText(
      canvas,
      'Transaction Amount',
      width / 2,
      yPosition,
      TextStyle(
        fontSize: 16,
        color: Colors.grey[600],
      ),
      TextAlign.center,
    );

    yPosition += 20;

    // Amount
    yPosition = drawText(
      canvas,
      '₦${transaction.amount}',
      width / 2,
      yPosition,
      TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
      TextAlign.center,
    );

    yPosition += 50;

    // Details section
    final details = [
      ['Date & Time', transaction.dateTime],
      ['Status', transaction.status],
      ['Transaction Type', transaction.transactionType],
      ['Reference Number', transaction.referenceNumber],
      ['Source', transaction.source],
      ['Details', transaction.details],
    ];

    // Draw border for details section
    final borderPaint = Paint()
      ..color = Colors.grey[300]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const detailsRect = Rect.fromLTWH(20, 0, width - 40, 0);
    final detailsHeight = details.length * 35.0 + 40;
    final actualDetailsRect =
        Rect.fromLTWH(20, yPosition, width - 40, detailsHeight);

    canvas.drawRRect(
      RRect.fromRectAndRadius(actualDetailsRect, const Radius.circular(8)),
      borderPaint,
    );

    yPosition += 20;

    // Draw details
    for (final detail in details) {
      yPosition = drawDetailRow(canvas, detail[0], detail[1], yPosition, width);
      yPosition += 30;
    }

    yPosition += 30;

    // Footer
    drawText(
      canvas,
      'Thank you for using MXE',
      width / 2,
      yPosition,
      TextStyle(
        fontSize: 14,
        color: Colors.grey[600],
      ),
      TextAlign.center,
    );

    // Convert to image
    final picture = recorder.endRecording();
    final image = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    return byteData!.buffer.asUint8List();
  }

  double drawText(
    Canvas canvas,
    String text,
    double x,
    double y,
    TextStyle style,
    TextAlign align,
  ) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: align,
    );

    textPainter.layout();

    double offsetX = x;
    if (align == TextAlign.center) {
      offsetX = x - (textPainter.width / 2);
    } else if (align == TextAlign.right) {
      offsetX = x - textPainter.width;
    }

    textPainter.paint(canvas, Offset(offsetX, y));
    return y + textPainter.height + 10;
  }

  double drawDetailRow(
      Canvas canvas, String title, String value, double y, double width) {
    // Draw title (left)
    drawText(
      canvas,
      title,
      30,
      y,
      TextStyle(
        fontSize: 14,
        color: Colors.grey[600],
      ),
      TextAlign.left,
    );

    // Draw value (right)
    drawText(
      canvas,
      value,
      width - 30,
      y,
      TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
      TextAlign.right,
    );

    return y;
  }
}

shareBottomSheet(BuildContext context, TransactionModel transaction) {
  showModalBottomSheet(
      enableDrag: true,
      isDismissible: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ShareBottomSheet(transaction: transaction);
      });
}
