import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:permission_handler/permission_handler.dart';
import '../services/transaction_service.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String selectedMonth = "";

  // =====================
  // EXPORT PDF (FIX)
  // =====================
  Future<void> exportToPDF() async {
    await Permission.storage.request();

    var data = await TransactionService.getTransactions();

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "Laporan Keuangan",
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),

              pw.Table.fromTextArray(
                headers: ["Type", "Nama", "Jumlah", "Tanggal"],
                data: data.map((item) {
                  return [
                    item["type"],
                    item["name"],
                    "Rp ${item["amount"]}",
                    item["date"],
                  ];
                }).toList(),
              ),
            ],
          );
        },
      ),
    );

    // =====================
    // SIMPAN KE DOWNLOAD
    // =====================
    final path = "/storage/emulated/0/Download/inoutcome.pdf";

    final file = File(path);

    await file.writeAsBytes(await pdf.save());

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("PDF tersimpan di Download")),
    );

    print("✅ PDF PATH: $path");
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Future.wait([
        TransactionService.getMonthlySummary(),
        TransactionService.getItemFrequency(),
        TransactionService.getMonthlyOutcomeByItem(),
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator());
        }

        var monthly = snapshot.data![0] as Map<String, Map<String, int>>;
        var freq = snapshot.data![1] as Map<String, int>;
        var monthlyItem =
            snapshot.data![2] as Map<String, Map<String, int>>;

        List<String> months = monthlyItem.keys.toList();

        if (selectedMonth.isEmpty && months.isNotEmpty) {
          selectedMonth = months.last;
        }

        var selectedData = monthlyItem[selectedMonth] ?? {};

        var sorted = freq.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        var topItems = sorted.take(5).toList();
        var lowItems = sorted.reversed.take(5).toList();

        return SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =====================
              // BAR CHART
              // =====================
              Text(
                "Grafik Bulanan",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    barGroups: monthly.entries.map((e) {
                      int index = monthly.keys.toList().indexOf(e.key);

                      int income = e.value["income"]!;
                      int outcome = e.value["outcome"]!;

                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: income.toDouble(),
                            color: Colors.green,
                          ),
                          BarChartRodData(
                            toY: outcome.toDouble(),
                            color: Colors.red,
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),

              SizedBox(height: 20),

              // =====================
              // DROPDOWN
              // =====================
              DropdownButton<String>(
                value: selectedMonth,
                isExpanded: true,
                items: months.map((m) {
                  return DropdownMenuItem(value: m, child: Text(m));
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    selectedMonth = val!;
                  });
                },
              ),

              SizedBox(height: 10),

              // =====================
              // PIE CHART
              // =====================
              Text("Distribusi Pengeluaran"),

              if (selectedData.isEmpty)
                Padding(
                  padding: EdgeInsets.all(20),
                  child: Text("Tidak ada data"),
                )
              else
                SizedBox(
                  height: 220,
                  child: PieChart(
                    PieChartData(
                      sections: selectedData.entries.map((e) {
                        double total = selectedData.values.fold(
                          0,
                          (sum, val) => sum + val,
                        );

                        double percent = (e.value / total) * 100;

                        return PieChartSectionData(
                          value: e.value.toDouble(),
                          title:
                              "${e.key}\n${percent.toStringAsFixed(1)}%",
                          radius: 60,
                        );
                      }).toList(),
                    ),
                  ),
                ),

              SizedBox(height: 20),

              // =====================
              // TOP ITEMS
              // =====================
              Text("Terbanyak Dibeli"),
              ...topItems.map(
                (e) => ListTile(
                  title: Text(e.key),
                  trailing: Text("${e.value}x"),
                ),
              ),

              SizedBox(height: 10),

              // =====================
              // LOW ITEMS
              // =====================
              Text("Paling Jarang Dibeli"),
              ...lowItems.map(
                (e) => ListTile(
                  title: Text(e.key),
                  trailing: Text("${e.value}x"),
                ),
              ),

              SizedBox(height: 20),

              // =====================
              // BUTTON EXPORT (FIX)
              // =====================
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: exportToPDF,
                  child: Text("Export PDF"),
                ),
              ),

              SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }
}