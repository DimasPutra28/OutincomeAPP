import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';

import '../services/transaction_service.dart';

class IncomePage extends StatefulWidget {
  @override
  _IncomePageState createState() => _IncomePageState();
}

class _IncomePageState extends State<IncomePage> {

  final TextEditingController amountController = TextEditingController();

  // =============================
  // DATE
  // =============================
  String getCurrentDate() {
    return DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now());
  }

  // =============================
  // SUBMIT
  // =============================
  void submitIncome() async {

    String date = getCurrentDate();

    int amount = int.parse(
      amountController.text.replaceAll('.', '').isEmpty
          ? "0"
          : amountController.text.replaceAll('.', ''),
    );

    await TransactionService.insertTransaction(
      "income",
      "Pendapatan",
      amount,
      date,
    );

    amountController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Income berhasil disimpan"))
    );
  }

  // =============================
  // UI
  // =============================
  @override
  Widget build(BuildContext context) {

    String date = getCurrentDate();

    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [

          // INPUT INCOME
          TextField(
            controller: amountController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              ThousandsFormatter(),
            ],
            decoration: InputDecoration(
              labelText: "Pendapatan Hari Ini",
              prefixText: "Rp ",
              border: OutlineInputBorder(),
            ),
          ),

          SizedBox(height: 10),

          // DATE
          Align(
            alignment: Alignment.centerLeft,
            child: Text("📅 $date"),
          ),
          

          SizedBox(height: 20),

          // BUTTON
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: submitIncome,
              child: Text("Submit"),
            ),
          )

        ],
      ),
    );
  }
}

// =============================
// FORMAT RIBUAN
// =============================
class ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digits = newValue.text.replaceAll('.', '');

    if (digits.isEmpty) return newValue;

    final formatter = NumberFormat("#,###", "id_ID");
    String newText = formatter.format(int.parse(digits));

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}