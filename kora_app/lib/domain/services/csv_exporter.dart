import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/models.dart';

abstract final class CsvExporter {
  static String buildCsv({
    required List<Transaction> transactions,
    required List<Category> categories,
  }) {
    final categoryMap = {for (final c in categories) c.id: c.name};
    final buffer = StringBuffer();
    // BOM UTF-8 para que Excel abra acentos correctamente
    buffer.write('\uFEFF');
    buffer.writeln(
      'Fecha,Año,Mes,Tipo,Categoría,Descripción,Monto COP,Registrado Por,Texto Original Chat',
    );

    final sorted = [...transactions]
      ..sort((a, b) => b.dateEpochMillis.compareTo(a.dateEpochMillis));

    for (final tx in sorted) {
      final dt = DateTime.fromMillisecondsSinceEpoch(tx.dateEpochMillis);
      final dateStr =
          '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
      final catName = categoryMap[tx.categoryId] ?? tx.categoryId;
      final member = MemberProfile.fromId(tx.recordedBy)?.displayName ??
          tx.recordedBy;
      final signedAmount = tx.type == TransactionType.income
          ? tx.amount
          : -tx.amount;

      buffer.writeln([
        _escape(dateStr),
        tx.year,
        tx.month,
        _escape(TransactionType.label(tx.type)),
        _escape(catName),
        _escape(tx.description),
        signedAmount,
        _escape(member),
        _escape(tx.originalChatText ?? ''),
      ].join(','));
    }

    return buffer.toString();
  }

  static Future<File> exportAndShare({
    required List<Transaction> transactions,
    required List<Category> categories,
    required String fileName,
  }) async {
    final csv = buildCsv(transactions: transactions, categories: categories);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(csv);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'text/csv')],
      subject: 'Respaldo Kora — $fileName',
    );
    return file;
  }

  static String _escape(String value) {
    final escaped = value.replaceAll('"', '""');
    if (escaped.contains(',') ||
        escaped.contains('\n') ||
        escaped.contains('\r') ||
        escaped.contains('"')) {
      return '"$escaped"';
    }
    return escaped;
  }
}
