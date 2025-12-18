import 'package:intl/intl.dart';

class PrayerService {
  // Returns sample prayer times for Bandung. In production replace with API.
  Future<Map<String, String>> getPrayerTimesBandung() async {
    // Sample static times; replace with real API call if needed.
    await Future.delayed(const Duration(milliseconds: 200));
    return {
      'Subuh': '04:30',
      'Dzuhur': '12:00',
      'Ashar': '15:15',
      'Maghrib': '18:05',
      'Isya': '19:20',
    };
  }

  // Returns simple date info (gregorian + hijri strings)
  Future<Map<String, dynamic>> getDateInfo(String city, String country) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final now = DateTime.now();
    final greg = DateFormat('dd MMMM yyyy').format(now);
    // Hijri is approximated here; for production use a proper library/API
    final hijri = '1 Muharram 1447';
    return {
      'gregorianDate': greg,
      'hijriDate': hijri,
    };
  }
}
