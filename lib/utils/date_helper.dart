class DateHelper {

  static String now(){

    DateTime now = DateTime.now();

    String day = now.day.toString().padLeft(2,'0');
    String month = now.month.toString().padLeft(2,'0');
    String year = now.year.toString();

    return "$day/$month/$year";
  }

}