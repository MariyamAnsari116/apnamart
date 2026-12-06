// Small functions to change numbers and dates into text.
class Formatters {
  // Example: 1160 -> "Rs. 1,160"
  static String money(int amount) {
    String digits = amount.toString();
    String result = '';
    int count = 0;
    // go from the last digit to the first digit
    for (int i = digits.length - 1; i >= 0; i--) {
      result = digits[i] + result;
      count++;
      if (count % 3 == 0 && i != 0) {
        result = ',$result';
      }
    }
    return 'Rs. $result';
  }

  // Example: "6:05 PM"
  static String time(DateTime date) {
    int hour = date.hour % 12;
    if (hour == 0) {
      hour = 12;
    }
    String minute = date.minute.toString().padLeft(2, '0');
    String amPm = date.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $amPm';
  }

  // Example: "12 Nov 2026, 6:05 PM"
  static String date(DateTime date) {
    List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}, ${time(date)}';
  }

  // Example: "Ayesha Khan" -> "AK"
  static String initials(String name) {
    List<String> words = name.trim().split(' ');
    words.removeWhere((word) => word.isEmpty); // remove extra spaces
    if (words.isEmpty) {
      return '?';
    }
    if (words.length == 1) {
      return words[0][0].toUpperCase();
    }
    return (words[0][0] + words[words.length - 1][0]).toUpperCase();
  }

  // Example: 8049 seconds -> "02:14:09"
  static String countdown(int seconds) {
    int h = seconds ~/ 3600;
    int m = (seconds % 3600) ~/ 60;
    int s = seconds % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
