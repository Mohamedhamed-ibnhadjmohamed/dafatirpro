import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../core/exceptions.dart';
import '../../core/logger_service.dart';
import '../models/entry.dart';
import '../models/ledger.dart';
import '../repositories/entry_repository.dart';

/// Service d'export et d'import des données.
class ExportService {
  static const _tag = 'ExportService';

  static String _csvEscape(String? value) {
    if (value == null) return '';
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  static String generateCsv(List<Entry> entries) {
    final buf = StringBuffer();
    buf.writeln('Type,Montant,Description,Date,Récurrent,Fréquence');
    for (final e in entries) {
      buf.writeln(
        '${_csvEscape(e.type.name)},'
        '${e.amount.toStringAsFixed(2)},'
        '${_csvEscape(e.description)},'
        '${_csvEscape('${e.date.year}-${e.date.month.toString().padLeft(2, '0')}-${e.date.day.toString().padLeft(2, '0')}')},'
        '${e.isRecurring ? "Oui" : "Non"},'
        '${_csvEscape(e.frequency?.name)}',
      );
    }
    return buf.toString();
  }

  static Future<void> shareCsv(List<Entry> entries, String ledgerName) async {
    try {
      final csv = generateCsv(entries);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${ledgerName}_export.csv');
      await file.writeAsString(csv);
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'Export $ledgerName - DafatirPro',
      );
    } catch (e, st) {
      LoggerService.instance.error('shareCsv failed', tag: _tag, error: e, stackTrace: st);
      throw ExportException("Erreur lors de l'export CSV", stackTrace: st);
    }
  }

  static Future<void> sharePdf({
    required Ledger ledger,
    required List<Entry> entries,
    required double balance,
    required double income,
    required double expense,
    String currencySymbol = 'DT',
  }) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (ctx) => [
            pw.Header(level: 0, text: 'DafatirPro'),
            pw.Header(level: 1, text: ledger.name),
            if (ledger.description != null && ledger.description!.isNotEmpty)
              pw.Paragraph(text: ledger.description!),
            pw.SizedBox(height: 16),
            pw.Header(level: 2, text: 'Résumé'),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headers: ['', 'Montant'],
              data: [
                ['Solde', '${balance.toStringAsFixed(2)} $currencySymbol'],
                ['Revenus', '${income.toStringAsFixed(2)} $currencySymbol'],
                ['Dépenses', '${expense.toStringAsFixed(2)} $currencySymbol'],
                if (ledger.budget != null) ['Budget', '${ledger.budget!.toStringAsFixed(2)} $currencySymbol'],
              ],
            ),
            pw.SizedBox(height: 24),
            pw.Header(level: 2, text: 'Écritures (${entries.length})'),
            if (entries.isEmpty)
              pw.Paragraph(text: 'Aucune écriture')
            else
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headers: ['Date', 'Type', 'Montant', 'Description'],
                data: entries.map((e) => [
                  '${e.date.year}-${e.date.month.toString().padLeft(2, '0')}-${e.date.day.toString().padLeft(2, '0')}',
                  e.type == EntryType.income ? 'Revenu' : 'Dépense',
                  '${e.amount.toStringAsFixed(2)} $currencySymbol',
                  e.description ?? '',
                ]).toList(),
              ),
            pw.SizedBox(height: 32),
            pw.Paragraph(
              text: 'Généré par DafatirPro — ${DateTime.now().toIso8601String().substring(0, 10)}',
              style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
            ),
          ],
        ),
      );

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${ledger.name}_rapport.pdf');
      await file.writeAsBytes(await pdf.save());
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'Rapport ${ledger.name} - DafatirPro',
      );
    } catch (e, st) {
      LoggerService.instance.error('sharePdf failed', tag: _tag, error: e, stackTrace: st);
      throw ExportException("Erreur lors de l'export PDF", stackTrace: st);
    }
  }

  static Future<int> importCsv({
    required int ledgerId,
    required EntryRepository repo,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );
      if (result == null || result.files.single.path == null) return 0;

      final file = File(result.files.single.path!);
      final lines = await file.readAsLines();
      if (lines.length < 2) return 0;

      int count = 0;
      for (int i = 1; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) continue;
        final parts = _parseCsvLine(line);
        if (parts.length < 2) continue;

        final entry = Entry(
          ledgerId: ledgerId,
          type: parts[0].trim().toLowerCase() == EntryType.income.name ? EntryType.income : EntryType.expense,
          amount: double.tryParse(parts[1].trim()) ?? 0,
          description: parts.length > 2 ? parts[2].trim() : null,
          date: parts.length > 3 && parts[3].trim().isNotEmpty
              ? DateTime.tryParse(parts[3].trim()) ?? DateTime.now()
              : DateTime.now(),
          isRecurring: parts.length > 4 && parts[4].trim().toLowerCase() == 'oui',
          frequency: parts.length > 5 && parts[5].trim().isNotEmpty
              ? RecurrenceFrequency.values.firstWhere(
                  (f) => f.name == parts[5].trim().toLowerCase(),
                  orElse: () => RecurrenceFrequency.monthly,
                )
              : null,
        );
        if (entry.amount <= 0) continue;
        await repo.insertEntry(entry);
        count++;
      }
      return count;
    } catch (e, st) {
      LoggerService.instance.error('importCsv failed', tag: _tag, error: e, stackTrace: st);
      throw ExportException("Erreur lors de l'import CSV", stackTrace: st);
    }
  }

  /// Analyse une ligne CSV en tenant compte des guillemets et des virgules échappées.
  /// Gère les guillemets doublés ("" -> ") dans les champs entre guillemets.
  static List<String> _parseCsvLine(String line) {
    final result = <String>[];
    bool inQuotes = false;
    final buf = StringBuffer();
    for (int i = 0; i < line.length; i++) {
      final c = line[i];
      if (c == '"') {
        // Guillemet doublé dans un champ entre guillemets => guillemet échappé
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          buf.write('"');
          i++;
        } else {
          // Ouvre ou ferme une section entre guillemets
          inQuotes = !inQuotes;
        }
      } else if (c == ',' && !inQuotes) {
        // Virgule hors guillemets => fin d'un champ
        result.add(buf.toString());
        buf.clear();
      } else {
        buf.write(c);
      }
    }
    // Dernier champ après la dernière virgule
    result.add(buf.toString());
    return result;
  }
}
