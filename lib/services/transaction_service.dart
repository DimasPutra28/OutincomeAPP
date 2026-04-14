import '../database/database_helper.dart';

class TransactionService {
  // INSERT TRANSACTION
  static Future<void> insertTransaction(
    String type,
    String name,
    int amount,
    String date,
  ) async {
    final db = await DatabaseHelper.getDatabase();

    await db.insert('transactions', {
      'type': type,
      'name': name,
      'amount': amount,
      'date': date,
    });
  }

  // GET ALL TRANSACTIONS
  static Future<List<Map<String, dynamic>>> getTransactions() async {
    final db = await DatabaseHelper.getDatabase();

    return await db.query('transactions', orderBy: 'id DESC');
  }

  // GET TOTAL INCOME
  static Future<int> getTotalIncome() async {
    final db = await DatabaseHelper.getDatabase();

    var result = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE type = 'income'",
    );

    return result.first["total"] == null ? 0 : result.first["total"] as int;
  }

  // GET TOTAL OUTCOME
  static Future<int> getTotalOutcome() async {
    final db = await DatabaseHelper.getDatabase();

    var result = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE type = 'outcome'",
    );

    return result.first["total"] == null ? 0 : result.first["total"] as int;
  }

  // DELETE ALL DATA (untuk tombol hapus riwayat)
  static Future<void> deleteAll() async {
    final db = await DatabaseHelper.getDatabase();

    await db.delete('transactions');
  }

  // UPDATE
  static Future<void> updateTransaction(int id, String name, int amount) async {
    final db = await DatabaseHelper.getDatabase();

    await db.update(
      'transactions',
      {'name': name, 'amount': amount},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE
  static Future<void> deleteTransaction(int id) async {
    final db = await DatabaseHelper.getDatabase();

    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // =====================
  // GROUP PER BULAN
  // =====================
  static Future<Map<String, Map<String, int>>> getMonthlySummary() async {
    final data = await getTransactions();

    Map<String, Map<String, int>> result = {};

    for (var item in data) {
      String date = item["date"]; // format: dd/MM/yyyy
      String month = date.substring(3, 10); // MM/yyyy

      result.putIfAbsent(month, () => {"income": 0, "outcome": 0});

      if (item["type"] == "income") {
        result[month]!["income"] =
            result[month]!["income"]! + item["amount"] as int;
      } else {
        result[month]!["outcome"] =
            result[month]!["outcome"]! + item["amount"] as int;
      }
    }

    return result;
  }

  // =====================
  // ITEM TERBANYAK & TERJARANG
  // =====================
  static Future<Map<String, int>> getItemFrequency() async {
    final data = await getTransactions();

    Map<String, int> map = {};

    for (var t in data) {
      if (t["type"] != "outcome") continue;

      String name = t["name"];

      map[name] = (map[name] ?? 0) + 1;
    }

    return map;
  }

  static Future<Map<String, Map<String, int>>> getMonthlyOutcomeByItem() async {
    final data = await getTransactions();

    Map<String, Map<String, int>> result = {};

    for (var item in data) {
      if (item["type"] != "outcome") continue;

      String date = item["date"];
      String month = date.substring(3, 10); 
      String name = item["name"];

      result.putIfAbsent(month, () => {});

      result[month]![name] =
          (result[month]![name] ?? 0) + item["amount"] as int;
    }

    return result;
  }
}
