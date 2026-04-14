import 'dart:io';
import '../services/transaction_service.dart';

class ExportHelper {

  static Future<void> exportCSV() async {

    // ambil data dari SQLite
    final data = await TransactionService.getTransactions();

    // header CSV
    String csv = "Type,Name,Amount,Date\n";

    // looping data database
    for (var t in data) {
      csv += "${t['type']},${t['name']},${t['amount']},${t['date']}\n";
    }

    // simpan file
    final file = File("/storage/emulated/0/Download/transactions.csv");

    await file.writeAsString(csv);

  }

}