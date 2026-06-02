import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';
import '../models/activity_model.dart';

class GeminiService {
  static Future<String> getGreenTips({
    required double todayCarbon,
    required Map<ActivityCategory, double> categoryBreakdown,
  }) async {
    // If no API key, return mock tips
    if (AppConstants.geminiApiKey == 'YOUR_GEMINI_API_KEY') {
      return _getMockTips(todayCarbon, categoryBreakdown);
    }

    try {
      final highestCategory = categoryBreakdown.entries
          .reduce((a, b) => a.value > b.value ? a : b);

      final prompt = '''
Tôi là người dùng app theo dõi carbon footprint. Hôm nay tôi đã thải ra ${todayCarbon.toStringAsFixed(2)} kg CO2.
Danh mục phát thải nhiều nhất của tôi là "${highestCategory.key.displayName}" với ${highestCategory.value.toStringAsFixed(2)} kg CO2.

Hãy đưa ra 3 gợi ý ngắn gọn, thực tế và cụ thể bằng tiếng Việt để tôi giảm carbon footprint, tập trung vào danh mục ${highestCategory.key.displayName}.
Mỗi gợi ý không quá 2 câu. Bắt đầu mỗi gợi ý với emoji phù hợp.
      ''';

      final response = await http.post(
        Uri.parse(
            '${AppConstants.geminiBaseUrl}/models/gemini-pro:generateContent?key=${AppConstants.geminiApiKey}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.7,
            'maxOutputTokens': 500,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'] ?? '';
      }

      return _getMockTips(todayCarbon, categoryBreakdown);
    } catch (e) {
      return _getMockTips(todayCarbon, categoryBreakdown);
    }
  }

  static String _getMockTips(
      double todayCarbon, Map<ActivityCategory, double> categoryBreakdown) {
    if (todayCarbon < 5) {
      return '🌟 Tuyệt vời! Hôm nay bạn phát thải rất ít CO2. Hãy duy trì lối sống xanh này!\n\n'
          '🚲 Thử đi xe đạp thay xe máy cho quãng đường ngắn để giảm thêm carbon.\n\n'
          '🌱 Chia sẻ thành tích xanh của bạn để truyền cảm hứng cho bạn bè!';
    }

    final highestCategory = categoryBreakdown.entries
        .where((e) => e.value > 0)
        .fold(
            MapEntry(ActivityCategory.transportation, 0.0),
            (prev, curr) => curr.value > prev.value ? curr : prev);

    switch (highestCategory.key) {
      case ActivityCategory.transportation:
        return '🚌 Thử đi xe buýt hoặc carpooling thay vì lái xe một mình để giảm 50% lượng CO2 từ di chuyển.\n\n'
            '🚲 Với quãng đường dưới 3km, xe đạp hoặc đi bộ là lựa chọn hoàn hảo - không phát thải và tốt cho sức khỏe.\n\n'
            '⚡ Cân nhắc chuyển sang xe điện trong tương lai, xe điện tại Việt Nam thải ít hơn 70% CO2 so với xe xăng.';
      case ActivityCategory.food:
        return '🥗 Thêm 1 bữa chay mỗi ngày có thể giảm tới 0.9kg CO2 - tương đương không đi 9km bằng xe máy.\n\n'
            '🛒 Chọn thực phẩm địa phương và theo mùa để giảm carbon từ vận chuyển và bảo quản lạnh.\n\n'
            '🐟 Thay thịt bò bằng cá hoặc gà - phát thải chỉ bằng 1/6 so với thịt bò.';
      case ActivityCategory.energy:
        return '💡 Thay bóng đèn LED tiết kiệm hơn 75% điện năng so với bóng đèn thường.\n\n'
            '❄️ Đặt điều hòa ở 26°C thay vì 24°C tiết kiệm khoảng 10% điện, tương đương ~0.2kg CO2/ngày.\n\n'
            '🔌 Rút phích cắm thiết bị khi không dùng - "vampire power" có thể chiếm tới 10% hóa đơn điện.';
      default:
        return '🌿 Mỗi hành động nhỏ đều có ý nghĩa lớn. Hãy cố gắng giảm 10% carbon so với hôm nay!\n\n'
            '♻️ Phân loại rác tái chế đúng cách giúp giảm phát thải từ bãi chôn lấp.\n\n'
            '💧 Tiết kiệm nước cũng góp phần giảm năng lượng xử lý nước - hãy tắt vòi khi không cần.';
    }
  }
}
