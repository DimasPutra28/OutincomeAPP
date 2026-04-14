import 'package:flutter/material.dart';
import '../services/transaction_service.dart';
import '../utils/format_uang.dart';

class CountPage extends StatefulWidget {
  @override
  _CountPageState createState() => _CountPageState();
}

class _CountPageState extends State<CountPage> {

  late Future<List<dynamic>> futureData;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() {
    futureData = Future.wait([
      TransactionService.getTotalIncome(),
      TransactionService.getTotalOutcome(),
      TransactionService.getTransactions(),
    ]);
  }

  void refresh() {
    setState(() {
      loadData();
    });
  }

  // ======================
  // DELETE
  // ======================
  void deleteItem(int id) async {
    await TransactionService.deleteTransaction(id);

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Data dihapus")));

    refresh();
  }

  // ======================
  // UPDATE
  // ======================
  void showEditDialog(Map item) {
    TextEditingController name = TextEditingController(text: item["name"]);
    TextEditingController amount =
        TextEditingController(text: item["amount"].toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Edit Data"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: name),
              TextField(
                controller: amount,
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await TransactionService.updateTransaction(
                  item["id"],
                  name.text,
                  int.parse(amount.text),
                );

                Navigator.pop(context);
                refresh();
              },
              child: Text("Simpan"),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: futureData,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator());
        }

        int income = snapshot.data![0] as int;
        int outcome = snapshot.data![1] as int;
        int total = income - outcome;
        var data = snapshot.data![2] as List;

        return Column(
          children: [

            // ======================
            // SALDO
            // ======================
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              margin: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Total Saldo",
                      style: TextStyle(color: Colors.white70)),
                  SizedBox(height: 8),
                  Text(
                    "Rp ${formatRupiah(total)}",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // ======================
            // INCOME OUTCOME
            // ======================
            Row(
              children: [
                Expanded(
                  child: Card(
                    color: Colors.green[100],
                    margin: EdgeInsets.all(8),
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        children: [
                          Text("Rp ${formatRupiah(income)}"),
                          Text("Rp $income",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green)),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Card(
                    color: Colors.red[100],
                    margin: EdgeInsets.all(8),
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        children: [
                          Text("Rp ${formatRupiah(outcome)}"),
                          Text("Rp $outcome",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // ======================
            // LIST
            // ======================
            Expanded(
              child: ListView.builder(
                itemCount: data.length,
                itemBuilder: (context, index) {
                  var item = data[index];
                  bool isIncome = item["type"] == "income";

                  return Card(
                    margin: EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    child: ListTile(

                      leading: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => deleteItem(item["id"]),
                      ),

                      title: Text(item["name"]),
                      subtitle: Text(item["date"]),

                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          Text(
                            "${isIncome ? "+" : "-"} Rp ${formatRupiah(item["amount"])}",
                            style: TextStyle(
                              color: isIncome
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => showEditDialog(item),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}