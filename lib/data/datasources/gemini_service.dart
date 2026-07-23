import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ecotrack/core/constants/app_constants.dart';
import 'package:ecotrack/data/models/activity_model.dart';

class GeminiService {
  static Future<String> getGreenTips({
    required double todayCarbon,
    required Map<ActivityCategory, double> categoryBreakdown,
  }) async {
    if (!AppConstants.hasGeminiKey) {
      return _mockTips(todayCarbon, categoryBreakdown);
    }
    try {
      final highest = categoryBreakdown.entries
          .where((e) => e.value > 0)
          .fold(MapEntry(ActivityCategory.transportation, 0.0), (p, c) => c.value > p.value ? c : p);

      final prompt =
          'Toi la nguoi dung app theo doi carbon. Hom nay toi thai ${todayCarbon.toStringAsFixed(2)} kg CO2. '
          'Danh muc cao nhat: "${highest.key.displayName}" voi ${highest.value.toStringAsFixed(2)} kg CO2. '
          'Hay dua ra 3 goi y ngan gon, thuc te bang tieng Viet de giam carbon, '
          'tap trung vao danh muc ${highest.key.displayName}. Bat dau moi goi y voi emoji.';

      final res = await http.post(
        Uri.parse('${AppConstants.geminiBaseUrl}/models/${AppConstants.geminiModel}:generateContent?key=${AppConstants.geminiApiKey}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [{'parts': [{'text': prompt}]}],
          'generationConfig': {'temperature': 0.7, 'maxOutputTokens': 500},
        }),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
        if (text != null && (text as String).isNotEmpty) return text;
      }
    } catch (_) {}
    return _mockTips(todayCarbon, categoryBreakdown);
  }

  static String _mockTips(double carbon, Map<ActivityCategory, double> breakdown) {
    if (carbon < 5) {
      return '🌟 Tuyet voi! Hom nay ban phat thai rat it CO2. Hay duy tri loi song xanh nay!\n\n'
          '🚲 Thu di xe dap thay xe may cho quang duong ngan de giam them carbon.\n\n'
          '🌱 Chia se thanh tich xanh cua ban de truyen cam hung cho ban be!';
    }
    final top = breakdown.entries
        .where((e) => e.value > 0)
        .fold(MapEntry(ActivityCategory.transportation, 0.0), (p, c) => c.value > p.value ? c : p);
    switch (top.key) {
      case ActivityCategory.transportation:
        return '🚌 Thu di xe buyt hoac carpooling thay vi lai xe mot minh de giam 50% luong CO2 tu di chuyen.\n\n'
            '🚲 Voi quang duong duoi 3km, xe dap hoac di bo la lua chon hoan hao.\n\n'
            '⚡ Can nhac chuyen sang xe dien - thai it hon 70% CO2.';
      case ActivityCategory.food:
        return '🥗 Them 1 bua chay moi ngay co the giam toi 0.9kg CO2.\n\n'
            '🛒 Chon thuc pham dia phuong va theo mua.\n\n'
            '🐟 Thay thit bo bang ca hoac ga - phat thai chi bang 1/6.';
      case ActivityCategory.energy:
        return '💡 Thay bong den LED tiet kiem hon 75% dien nang.\n\n'
            '❄️ Dat dieu hoa o 26°C thay vi 24°C.\n\n'
            '🔌 Rut phich cam thiet bi khi khong dung.';
      default:
        return '🌿 Moi hanh dong nho deu co y nghia lon.\n\n'
            '♻️ Phan loai rac tai che dung cach.\n\n'
            '💧 Tiet kiem nuoc - tat voi khi khong can.';
    }
  }
}
