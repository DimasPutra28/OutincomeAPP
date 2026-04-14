import 'package:intl/intl.dart';

String formatRupiah(int number) {
  final formatter = NumberFormat("#,###", "id_ID");
  return formatter.format(number);
}