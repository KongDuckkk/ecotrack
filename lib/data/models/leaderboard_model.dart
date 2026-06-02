class LeaderboardEntry {
  final String userId;
  final String displayName;
  final String? photoUrl;
  final double weeklyCarbon;
  final int greenPoints;
  final int rank;
  final int streakDays;

  const LeaderboardEntry({
    required this.userId,
    required this.displayName,
    this.photoUrl,
    required this.weeklyCarbon,
    required this.greenPoints,
    required this.rank,
    required this.streakDays,
  });

  factory LeaderboardEntry.fromMap(Map<String, dynamic> data) {
    return LeaderboardEntry(
      userId: data['userId'] ?? '',
      displayName: data['displayName'] ?? '',
      photoUrl: data['photoUrl'],
      weeklyCarbon: (data['weeklyCarbon'] ?? 0).toDouble(),
      greenPoints: data['greenPoints'] ?? 0,
      rank: data['rank'] ?? 0,
      streakDays: data['streakDays'] ?? 0,
    );
  }

  // Mock data for demo
  static List<LeaderboardEntry> getMockData() {
    return [
      const LeaderboardEntry(
        userId: '1',
        displayName: 'Minh Tuấn',
        weeklyCarbon: 12.3,
        greenPoints: 2850,
        rank: 1,
        streakDays: 45,
      ),
      const LeaderboardEntry(
        userId: '2',
        displayName: 'Thảo Nguyên',
        weeklyCarbon: 15.7,
        greenPoints: 2340,
        rank: 2,
        streakDays: 30,
      ),
      const LeaderboardEntry(
        userId: '3',
        displayName: 'Hồng Phúc',
        weeklyCarbon: 18.2,
        greenPoints: 1980,
        rank: 3,
        streakDays: 22,
      ),
      const LeaderboardEntry(
        userId: '4',
        displayName: 'Lan Anh',
        weeklyCarbon: 21.5,
        greenPoints: 1650,
        rank: 4,
        streakDays: 15,
      ),
      const LeaderboardEntry(
        userId: '5',
        displayName: 'Quang Dũng',
        weeklyCarbon: 24.8,
        greenPoints: 1320,
        rank: 5,
        streakDays: 12,
      ),
    ];
  }
}

class GreenTip {
  final String id;
  final String title;
  final String description;
  final String icon;
  final double potentialSaving; // kg CO2
  final String category;

  const GreenTip({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.potentialSaving,
    required this.category,
  });

  static List<GreenTip> getDefaultTips() {
    return [
      const GreenTip(
        id: '1',
        title: 'Chuyển sang xe đạp',
        description:
            'Thay thế xe máy bằng xe đạp cho quãng đường dưới 5km giúp tiết kiệm ~0.5kg CO2 mỗi ngày.',
        icon: '🚲',
        potentialSaving: 0.5,
        category: 'Di chuyển',
      ),
      const GreenTip(
        id: '2',
        title: 'Ăn chay 1 bữa/ngày',
        description:
            'Thay một bữa thịt bằng bữa chay có thể giảm tới 6.2kg CO2 mỗi tuần.',
        icon: '🥗',
        potentialSaving: 0.89,
        category: 'Ăn uống',
      ),
      const GreenTip(
        id: '3',
        title: 'Tắt thiết bị khi không dùng',
        description:
            'Rút phích cắm các thiết bị điện khi không sử dụng giúp tiết kiệm 10% điện năng.',
        icon: '💡',
        potentialSaving: 0.3,
        category: 'Năng lượng',
      ),
      const GreenTip(
        id: '4',
        title: 'Dùng xe buýt thay xe máy',
        description:
            'Đi xe buýt tiết kiệm hơn xe máy 0.014kg CO2/km và giảm ùn tắc giao thông.',
        icon: '🚌',
        potentialSaving: 0.42,
        category: 'Di chuyển',
      ),
      const GreenTip(
        id: '5',
        title: 'Phân loại rác tái chế',
        description:
            'Phân loại và tái chế rác thải giảm phát thải khí nhà kính đáng kể từ bãi chôn lấp.',
        icon: '♻️',
        potentialSaving: 0.24,
        category: 'Rác thải',
      ),
      const GreenTip(
        id: '6',
        title: 'Tắm nước lạnh',
        description:
            'Tắm nước lạnh thay nước nóng giúp tiết kiệm điện và giảm phát thải CO2.',
        icon: '🚿',
        potentialSaving: 0.15,
        category: 'Năng lượng',
      ),
    ];
  }
}
