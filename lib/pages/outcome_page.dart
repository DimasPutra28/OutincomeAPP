import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:permission_handler/permission_handler.dart';

import '../services/transaction_service.dart';

class OutcomePage extends StatefulWidget {
  @override
  _OutcomePageState createState() => _OutcomePageState();
}

class _OutcomePageState extends State<OutcomePage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  final stt.SpeechToText speech = stt.SpeechToText();

  bool isListening = false;
  Timer? _timer;

  String getCurrentDate() {
    return DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now());
  }

  @override
  void dispose() {
    speech.stop();
    _timer?.cancel();
    nameController.dispose();
    priceController.dispose();
    super.dispose();
  }

  // =============================
  // SUBMIT + AUTO SUBMIT 
  // =============================
  Future<void> submitOutcome([String? name, int? price]) async {
    // Manual atau auto
    String finalName = name ?? nameController.text.trim();
    String priceStr = price != null
        ? price.toString()
        : priceController.text.replaceAll('.', '').replaceAll(',', '');

    print("💾 Submit: '$finalName' = '$priceStr'");

    if (finalName.isEmpty || priceStr.isEmpty) {
      showSnack("⚠️ Isi nama & harga dulu");
      return;
    }

    int finalPrice = int.tryParse(priceStr) ?? 0;
    if (finalPrice <= 0) {
      showSnack("⚠️ Harga tidak valid");
      return;
    }

    try {
      await TransactionService.insertTransaction(
        "outcome",
        finalName,
        finalPrice,
        getCurrentDate(),
      );

      String msg = price != null
          ? "🤖 Auto: $finalName - Rp${formatRupiah(finalPrice)}"
          : "✅ $finalName - Rp${formatRupiah(finalPrice)} tersimpan";

      showSnack(msg);

      // Clear fields untuk manual
      if (price == null) {
        nameController.clear();
        priceController.clear();
      }
    } catch (e) {
      print("❌ Error: $e");
      showSnack("❌ Gagal simpan: $e");
    }
  }

  void showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // =============================
  // VOICE INPUT - SUPER FIX 
  // =============================
  void startListening() async {
    var status = await Permission.microphone.request();
    if (!status.isGranted) {
      showSnack("❌ Izin mikrofon diperlukan");
      return;
    }

    bool available = await speech.initialize(
      onError: (error) => print('❌ Speech: ${error.errorMsg}'),
    );

    if (!available) {
      showSnack("❌ Speech tidak tersedia");
      return;
    }

    setState(() => isListening = true);
    print("🎤 Listening...");

    speech.listen(
      localeId: "id_ID",
      listenFor: Duration(seconds: 8),
      pauseFor: Duration(seconds: 2),
      partialResults: false,
      onResult: (result) {
        print("🎤 Raw: '${result.recognizedWords}'");
        if (result.finalResult) {
          parseVoice(result.recognizedWords);
          stopListening();
        }
      },
    );
  }

  void stopListening() {
    setState(() => isListening = false);
    speech.stop();
  }

  void parseVoice(String text) {
    print("🔍 Parsing: '$text'");
    text = text.toLowerCase().trim();

    RegExp numWithDot = RegExp(r'(\d{1,3}(?:\.\d{3})+)');
    var matchDot = numWithDot.firstMatch(text);
    if (matchDot != null) {
      String numStr = matchDot.group(1)!.replaceAll('.', '');
      int price = int.parse(numStr);
      String name = text.substring(0, matchDot.start).trim();
      _processVoiceResult(name, price);
      return;
    }

    RegExp numPlain = RegExp(r'\b(\d{4,6})\b');
    var matchPlain = numPlain.firstMatch(text);
    if (matchPlain != null) {
      int price = int.parse(matchPlain.group(1)!);
      String name = text.substring(0, matchPlain.start).trim();
      _processVoiceResult(name, price);
      return;
    }

    RegExp numSmall = RegExp(r'\b(\d{3,4})\b');
    var matchSmall = numSmall.firstMatch(text);
    if (matchSmall != null) {
      int price = int.parse(matchSmall.group(1)!);
      String name = text.substring(0, matchSmall.start).trim();
      _processVoiceResult(name, price);
      return;
    }

    int indonPrice = parseIndonesian(text);
    if (indonPrice > 0) {
      String name = text
          .replaceAll(RegExp(r'\b(satu|dua|tiga|ribu|puluh)\b'), '')
          .trim();
      _processVoiceResult(name, indonPrice);
      return;
    }

    showSnack("❌ Coba: 'ayam 13000' atau 'nasi dua puluh lima ribu'");
  }

  void _processVoiceResult(String name, int price) {
    print("✅ VOICE: '$name' = Rp$price");

    setState(() {
      nameController.text = name;
      priceController.text = formatRupiah(price);
    });

    _timer?.cancel();
    _timer = Timer(Duration(seconds: 2), () {
      submitOutcome(name, price);
    });
  }

  int parseIndonesian(String text) {
    Map<String, int> nums = {
      'satu': 1,
      'dua': 2,
      'tiga': 3,
      'empat': 4,
      'lima': 5,
      'enam': 6,
      'tujuh': 7,
      'delapan': 8,
      'sembilan': 9,
      'sepuluh': 10,
    };

    if (text.contains('ribu')) {
      var parts = text.split('ribu');
      String before = parts[0].trim();

      // Cari angka di before
      RegExp digit = RegExp(r'\d+');
      var dMatch = digit.firstMatch(before);
      int base = dMatch != null ? int.parse(dMatch.group(0)!) : 0;

      // Tambah kata
      for (var n in nums.entries) {
        if (before.contains(n.key)) base += n.value;
      }

      return base * 1000;
    }

    return 0;
  }

  String formatRupiah(int number) {
    return NumberFormat("#,###", "id_ID").format(number);
  }

 
  @override
  Widget build(BuildContext context) {
    String date = getCurrentDate();

    return Scaffold(
      appBar: AppBar(
        title: Text("Tambah Pengeluaran"),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // ================= INPUT CARD =================
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: "Nama Item",
                        prefixIcon: Icon(
                          Icons.shopping_cart,
                          color: Colors.blue,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: "Harga",
                        prefixIcon: Icon(
                          Icons.attach_money,
                          color: Colors.green,
                        ),
                        prefixText: "Rp ",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                    ),
                    SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "📅 $date",
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),

            // ================= VOICE BUTTON =================
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isListening ? null : startListening,
                icon: Icon(isListening ? Icons.mic : Icons.mic_none, size: 24),
                label: Text(isListening ? "🎤 Listening..." : "🎤 Voice Input"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isListening ? Colors.red : Colors.blue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),

            // ================= SUBMIT =================
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: submitOutcome,
                icon: Icon(Icons.save, size: 24),
                label: Text("💾 Simpan Transaksi"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
