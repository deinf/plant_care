import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../models/plant_model.dart';

class ReportService {
  /// Export plant list to a styled PDF
  static Future<void> exportPlantsToPdf(List<PlantModel> plants) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageTheme: const pw.PageTheme(
          margin: pw.EdgeInsets.all(24),
        ),
        build: (context) => [
          pw.Center(
            child: pw.Text(
              'Plant Care Tracker Report',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.green900,
              ),
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            "Generated on: ${DateTime.now()}",
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['Name', 'Notes', 'Last Watered', 'Synced?'],
            data: plants.map((p) {
              return [
                p.plantName,
                p.notes,
                p.lastWatered.toString(),
                p.isSynced ? 'Yes' : 'No'
              ];
            }).toList(),
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.green700,
            ),
            cellAlignment: pw.Alignment.centerLeft,
            cellHeight: 25,
            oddRowDecoration:
                const pw.BoxDecoration(color: PdfColors.green50),
          ),
        ],
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/plants_report.pdf');
    await file.writeAsBytes(await pdf.save());
    await OpenFilex.open(file.path);
  }

}
