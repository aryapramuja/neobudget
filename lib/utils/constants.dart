class AppConstants {
  static const String appName = 'NeoBudget';
  static const String appSlogan = 'Kelola Keuangan dengan Sederhana';
  
  static const List<String> expenseCategories = [
    'Makanan & Minuman',
    'Transportasi',
    'Belanja',
    'Hiburan',
    'Kesehatan',
    'Pendidikan',
    'Tagihan',
    'Lainnya',
  ];
  
  static const List<String> incomeCategories = [
    'Gaji',
    'Bonus',
    'Investasi',
    'Hadiah',
    'Freelance',
    'Lainnya',
  ];
  
  static const List<Map<String, dynamic>> chartColors = [
    {'color': 0xFF4285F4, 'name': 'Biru'},
    {'color': 0xFF34A853, 'name': 'Hijau'},
    {'color': 0xFFFBBC05, 'name': 'Kuning'},
    {'color': 0xFFEA4335, 'name': 'Merah'},
    {'color': 0xFF8E44AD, 'name': 'Ungu'},
    {'color': 0xFFF39C12, 'name': 'Oranye'},
    {'color': 0xFF1ABC9C, 'name': 'Turquoise'},
    {'color': 0xFF7F8C8D, 'name': 'Abu'},
  ];
  
  static const List<Map<String, dynamic>> transactionIcons = [
    {'category': 'Makanan & Minuman', 'icon': 'restaurant'},
    {'category': 'Transportasi', 'icon': 'directions_car'},
    {'category': 'Belanja', 'icon': 'shopping_bag'},
    {'category': 'Hiburan', 'icon': 'movie'},
    {'category': 'Kesehatan', 'icon': 'local_hospital'},
    {'category': 'Pendidikan', 'icon': 'school'},
    {'category': 'Tagihan', 'icon': 'receipt'},
    {'category': 'Gaji', 'icon': 'work'},
    {'category': 'Bonus', 'icon': 'card_giftcard'},
    {'category': 'Investasi', 'icon': 'trending_up'},
    {'category': 'Hadiah', 'icon': 'redeem'},
    {'category': 'Freelance', 'icon': 'computer'},
    {'category': 'Lainnya', 'icon': 'category'},
  ];
}