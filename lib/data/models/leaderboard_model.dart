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

  static List<LeaderboardEntry> getMockData() => const [
        LeaderboardEntry(userId: '1', displayName: 'Minh Tuan',
            weeklyCarbon: 12.3, greenPoints: 2850, rank: 1, streakDays: 45),
        LeaderboardEntry(userId: '2', displayName: 'Thao Nguyen',
            weeklyCarbon: 15.7, greenPoints: 2340, rank: 2, streakDays: 30),
        LeaderboardEntry(userId: '3', displayName: 'Hong Phuc',
            weeklyCarbon: 18.2, greenPoints: 1980, rank: 3, streakDays: 22),
        LeaderboardEntry(userId: '4', displayName: 'Lan Anh',
            weeklyCarbon: 21.5, greenPoints: 1650, rank: 4, streakDays: 15),
        LeaderboardEntry(userId: '5', displayName: 'Quang Dung',
            weeklyCarbon: 24.8, greenPoints: 1320, rank: 5, streakDays: 12),
        LeaderboardEntry(userId: '6', displayName: 'Bao Chau',
            weeklyCarbon: 28.1, greenPoints: 980, rank: 6, streakDays: 8),
        LeaderboardEntry(userId: '7', displayName: 'Tuan Kiet',
            weeklyCarbon: 31.4, greenPoints: 750, rank: 7, streakDays: 5),
      ];
}

class GreenTip {
  final String id;
  final String title;
  final String description;
  final String icon;
  final double potentialSaving;
  final String category;

  const GreenTip({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.potentialSaving,
    required this.category,
  });

  static List<GreenTip> getDefaultTips() => const [
        GreenTip(id: '1', icon: '🚲', category: 'Di chuyen',
            title: 'Chuyen sang xe dap',
            description: 'Thay xe may bang xe dap cho quang duong duoi 5km giup tiet kiem ~0.5kg CO2 moi ngay.',
            potentialSaving: 0.5),
        GreenTip(id: '2', icon: '🥗', category: 'An uong',
            title: 'An chay 1 bua/ngay',
            description: 'Thay mot bua thit bang bua chay co the giam toi 6.2kg CO2 moi tuan.',
            potentialSaving: 0.89),
        GreenTip(id: '3', icon: '💡', category: 'Nang luong',
            title: 'Tat thiet bi khi khong dung',
            description: 'Rut phich cam cac thiet bi dien khi khong su dung giup tiet kiem 10% dien nang.',
            potentialSaving: 0.3),
        GreenTip(id: '4', icon: '🚌', category: 'Di chuyen',
            title: 'Dung xe buyt thay xe may',
            description: 'Di xe buyt tiet kiem hon xe may 0.014kg CO2/km va giam un tac giao thong.',
            potentialSaving: 0.42),
        GreenTip(id: '5', icon: '♻️', category: 'Rac thai',
            title: 'Phan loai rac tai che',
            description: 'Phan loai va tai che rac thai giam phat thai khi nha kinh dang ke.',
            potentialSaving: 0.24),
        GreenTip(id: '6', icon: '🚿', category: 'Nang luong',
            title: 'Tam voi nuoc lanh',
            description: 'Tam nuoc lanh thay nuoc nong giup tiet kiem dien va giam phat thai CO2.',
            potentialSaving: 0.15),
      ];
}
