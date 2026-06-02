class Food {
  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String category;
  final int cost;

  const Food({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.category,
    required this.cost,
  });

  factory Food.fromMap(Map<String, dynamic> map) {
    return Food(
      name: map['name'] ?? '',
      calories: (map['calories'] ?? 0).toInt(),
      protein: (map['protein'] ?? 0).toInt(),
      carbs: (map['carbs'] ?? 0).toInt(),
      fat: (map['fat'] ?? 0).toInt(),
      category: map['category'] ?? '',
      cost: (map['cost'] ?? 0).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "name": name,
      "calories": calories,
      "protein": protein,
      "carbs": carbs,
      "fat": fat,
      "category": category,
      "cost": cost,
    };
  }
}

// 🇵🇰 100% CLEAN & FIXED PAKISTANI FOOD MASTER DATABASE
const List<Food> foodDatabase = [
  // ==================== 1. BREAKFAST ITEMS ====================
  Food(name: "Egg Fried", calories: 120, protein: 6, carbs: 1, fat: 10, category: "breakfast", cost: 35),
  Food(name: "Boiled Egg", calories: 75, protein: 6, carbs: 1, fat: 5, category: "breakfast", cost: 30),
  Food(name: "Omelette Plain", calories: 120, protein: 7, carbs: 1, fat: 10, category: "breakfast", cost: 45),
  Food(name: "Omelette Veggie", calories: 140, protein: 7, carbs: 4, fat: 11, category: "breakfast", cost: 55),
  Food(name: "Egg Khagina", calories: 160, protein: 8, carbs: 5, fat: 12, category: "breakfast", cost: 60),
  Food(name: "Sada Paratha", calories: 320, protein: 5, carbs: 46, fat: 14, category: "breakfast", cost: 40),
  Food(name: "Aloo Paratha", calories: 380, protein: 6, carbs: 58, fat: 15, category: "breakfast", cost: 65),
  Food(name: "Mooli Paratha", calories: 340, protein: 5, carbs: 50, fat: 14, category: "breakfast", cost: 60),
  Food(name: "Gobi Paratha", calories: 350, protein: 6, carbs: 52, fat: 14, category: "breakfast", cost: 60),
  Food(name: "Chana Paratha Combo", calories: 480, protein: 12, carbs: 68, fat: 19, category: "breakfast", cost: 90),
  Food(name: "Suji Ka Halwa", calories: 260, protein: 3, carbs: 42, fat: 10, category: "breakfast", cost: 60),
  Food(name: "Puri", calories: 150, protein: 2, carbs: 18, fat: 9, category: "breakfast", cost: 25),
  Food(name: "Halwa Puri Combo", calories: 520, protein: 9, carbs: 70, fat: 24, category: "breakfast", cost: 100),
  Food(name: "Sweet Yogurt", calories: 160, protein: 5, carbs: 18, fat: 8, category: "breakfast", cost: 45),
  Food(name: "Sada Dahi", calories: 110, protein: 6, carbs: 6, fat: 7, category: "breakfast", cost: 40),
  Food(name: "White Bread Slice", calories: 75, protein: 2, carbs: 14, fat: 1, category: "breakfast", cost: 10),
  Food(name: "Brown Bread Slice", calories: 68, protein: 3, carbs: 12, fat: 1, category: "breakfast", cost: 12),
  Food(name: "Butter", calories: 100, protein: 0, carbs: 0, fat: 11, category: "breakfast", cost: 20),
  Food(name: "Balai", calories: 90, protein: 1, carbs: 1, fat: 9, category: "breakfast", cost: 15),
  Food(name: "Andaa Shami Burger", calories: 420, protein: 16, carbs: 45, fat: 18, category: "breakfast", cost: 120),
  Food(name: "French Toast", calories: 220, protein: 6, carbs: 28, fat: 9, category: "breakfast", cost: 50),
  Food(name: "Bong Paye", calories: 460, protein: 32, carbs: 2, fat: 35, category: "breakfast", cost: 250),

  // ==================== 2. LUNCH ITEMS ====================
  Food(name: "Chicken Biryani", calories: 480, protein: 22, carbs: 68, fat: 14, category: "lunch", cost: 160),
  Food(name: "Beef Biryani", calories: 530, protein: 25, carbs: 68, fat: 18, category: "lunch", cost: 190),
  Food(name: "Mutton Biryani", calories: 560, protein: 26, carbs: 66, fat: 21, category: "lunch", cost: 280),
  Food(name: "Chicken Pulao", calories: 430, protein: 20, carbs: 62, fat: 11, category: "lunch", cost: 150),
  Food(name: "Beef Pulao", calories: 490, protein: 23, carbs: 62, fat: 16, category: "lunch", cost: 180),
  Food(name: "Matar Pulao", calories: 360, protein: 8, carbs: 64, fat: 8, category: "lunch", cost: 90),
  Food(name: "Chana Pulao", calories: 380, protein: 10, carbs: 66, fat: 7, category: "lunch", cost: 85),
  Food(name: "Yakhni Pulao", calories: 440, protein: 19, carbs: 60, fat: 12, category: "lunch", cost: 160),
  Food(name: "Boiled Rice", calories: 250, protein: 5, carbs: 55, fat: 0, category: "lunch", cost: 50),
  Food(name: "Tarka Rice", calories: 310, protein: 5, carbs: 58, fat: 6, category: "lunch", cost: 60),
  Food(name: "Daal Chawal Combo", calories: 410, protein: 13, carbs: 72, fat: 7, category: "lunch", cost: 95),
  Food(name: "Kadhi Chawal Combo", calories: 440, protein: 12, carbs: 69, fat: 13, category: "lunch", cost: 110),
  Food(name: "White Chane Chawal", calories: 420, protein: 14, carbs: 74, fat: 8, category: "lunch", cost: 100),
  Food(name: "Tandoori Roti", calories: 120, protein: 4, carbs: 26, fat: 0, category: "lunch", cost: 15),
  Food(name: "Ghar Ki Roti", calories: 110, protein: 4, carbs: 24, fat: 0, category: "lunch", cost: 10),
  Food(name: "Khamiri Roti", calories: 150, protein: 5, carbs: 32, fat: 1, category: "lunch", cost: 20),
  Food(name: "Sada Naan", calories: 260, protein: 8, carbs: 52, fat: 3, category: "lunch", cost: 25),
  Food(name: "Chopri Roti", calories: 170, protein: 4, carbs: 24, fat: 6, category: "lunch", cost: 15),
  Food(name: "Zeera Raita", calories: 45, protein: 2, carbs: 3, fat: 3, category: "lunch", cost: 20),
  Food(name: "Kacche Umar Salad", calories: 25, protein: 1, carbs: 5, fat: 0, category: "lunch", cost: 15),
  Food(name: "Roghani Naan", calories: 340, protein: 9, carbs: 54, fat: 10, category: "lunch", cost: 45),
  Food(name: "Garlic Naan", calories: 290, protein: 8, carbs: 52, fat: 5, category: "lunch", cost: 50),
  Food(name: "Kulcha", calories: 270, protein: 7, carbs: 50, fat: 4, category: "lunch", cost: 30),

  // ==================== 3. DINNER VEGETABLES & LENTILS ====================
  Food(name: "Aloo Matar Gajar", calories: 190, protein: 5, carbs: 28, fat: 7, category: "dinner", cost: 70),
  Food(name: "Bhindi Masala", calories: 150, protein: 3, carbs: 14, fat: 9, category: "dinner", cost: 65),
  Food(name: "Aloo Palak", calories: 160, protein: 4, carbs: 19, fat: 8, category: "dinner", cost: 60),
  Food(name: "Karela Pyaz", calories: 140, protein: 3, carbs: 15, fat: 8, category: "dinner", cost: 75),
  Food(name: "Aloo Gobhi", calories: 180, protein: 4, carbs: 24, fat: 8, category: "dinner", cost: 65),
  Food(name: "Shimla Mirch Aloo", calories: 170, protein: 4, carbs: 22, fat: 8, category: "dinner", cost: 80),
  Food(name: "Lauki Tori", calories: 120, protein: 2, carbs: 11, fat: 7, category: "dinner", cost: 55),
  Food(name: "Tinda Masala", calories: 130, protein: 2, carbs: 12, fat: 8, category: "dinner", cost: 60),
  Food(name: "Baingan Bharta", calories: 150, protein: 3, carbs: 16, fat: 9, category: "dinner", cost: 65),
  Food(name: "Arvi Masala", calories: 180, protein: 3, carbs: 26, fat: 8, category: "dinner", cost: 70),
  Food(name: "Aloo Methi", calories: 165, protein: 4, carbs: 20, fat: 8, category: "dinner", cost: 60),
  Food(name: "Mongray Aloo", calories: 155, protein: 3, carbs: 18, fat: 8, category: "dinner", cost: 75),
  Food(name: "Palak Paneer", calories: 240, protein: 11, carbs: 10, fat: 18, category: "dinner", cost: 140),
  Food(name: "Aloo Matar Shorba", calories: 175, protein: 4, carbs: 25, fat: 7, category: "dinner", cost: 60),
  Food(name: "Sarson Ka Saag", calories: 210, protein: 5, carbs: 14, fat: 16, category: "dinner", cost: 80),
  Food(name: "Shalgam Masala", calories: 110, protein: 2, carbs: 15, fat: 6, category: "dinner", cost: 55),
  Food(name: "Ghiya Chana Daal", calories: 190, protein: 8, carbs: 24, fat: 7, category: "dinner", cost: 70),
  Food(name: "Moong Masoor Daal", calories: 190, protein: 9, carbs: 26, fat: 5, category: "dinner", cost: 60),
  Food(name: "Mash Daal Fry", calories: 240, protein: 11, carbs: 32, fat: 8, category: "dinner", cost: 85),
  Food(name: "Chana Daal Tarka", calories: 210, protein: 10, carbs: 30, fat: 6, category: "dinner", cost: 70),
  Food(name: "Daal Makhni", calories: 260, protein: 9, carbs: 28, fat: 13, category: "dinner", cost: 90),
  Food(name: "White Lobia Curry", calories: 200, protein: 11, carbs: 34, fat: 4, category: "dinner", cost: 75),
  Food(name: "Kala Chana Curry", calories: 195, protein: 10, carbs: 31, fat: 5, category: "dinner", cost: 65),

  // ==================== 4. DINNER PROTEINS & MEATS ====================
  Food(name: "Chicken Curry", calories: 340, protein: 26, carbs: 7, fat: 19, category: "dinner", cost: 180),
  Food(name: "Chicken Karahi", calories: 390, protein: 28, carbs: 5, fat: 23, category: "dinner", cost: 200),
  Food(name: "Chicken Handi", calories: 460, protein: 27, carbs: 6, fat: 32, category: "dinner", cost: 240),
  Food(name: "Chicken White Karahi", calories: 420, protein: 28, carbs: 5, fat: 28, category: "dinner", cost: 220),
  Food(name: "Chicken Korma", calories: 380, protein: 25, carbs: 8, fat: 24, category: "dinner", cost: 195),
  Food(name: "Mutton Curry", calories: 390, protein: 26, carbs: 6, fat: 26, category: "dinner", cost: 320),
  Food(name: "Mutton Karahi", calories: 450, protein: 29, carbs: 5, fat: 30, category: "dinner", cost: 360),
  Food(name: "Beef Curry", calories: 360, protein: 27, carbs: 5, fat: 22, category: "dinner", cost: 160),
  Food(name: "Beef Kebab", calories: 220, protein: 20, carbs: 4, fat: 14, category: "dinner", cost: 100),
  Food(name: "Chicken Shami Kebab", calories: 150, protein: 14, carbs: 9, fat: 7, category: "dinner", cost: 50),
  Food(name: "Beef Shami Kebab", calories: 180, protein: 15, carbs: 8, fat: 10, category: "dinner", cost: 60),
  Food(name: "Chicken Tikka", calories: 220, protein: 32, carbs: 2, fat: 10, category: "dinner", cost: 180),
  Food(name: "Chicken Malai Boti", calories: 290, protein: 24, carbs: 4, fat: 20, category: "dinner", cost: 190),
  Food(name: "Chicken Seekh Kebab", calories: 190, protein: 18, carbs: 3, fat: 11, category: "dinner", cost: 80),
  Food(name: "Beef Seekh Kebab", calories: 230, protein: 19, carbs: 3, fat: 15, category: "dinner", cost: 90),
  Food(name: "Chicken Haleem", calories: 320, protein: 24, carbs: 30, fat: 12, category: "dinner", cost: 130),
  Food(name: "Beef Nihari", calories: 410, protein: 28, carbs: 12, fat: 26, category: "dinner", cost: 170),
  Food(name: "Chicken Kofta Curry", calories: 340, protein: 22, carbs: 10, fat: 21, category: "dinner", cost: 160),
  Food(name: "Beef Kofta Curry", calories: 380, protein: 24, carbs: 9, fat: 25, category: "dinner", cost: 150),
  Food(name: "Lahori Fried Fish", calories: 280, protein: 22, carbs: 12, fat: 15, category: "dinner", cost: 220),
  Food(name: "Chicken Sajji", calories: 310, protein: 34, carbs: 1, fat: 17, category: "dinner", cost: 260),
  Food(name: "Chicken Jalfrezi", calories: 290, protein: 24, carbs: 14, fat: 13, category: "dinner", cost: 190),

  // ==================== 5. SNACKS & STREET FOOD ====================
  Food(name: "Aloo Samosa", calories: 210, protein: 3, carbs: 26, fat: 11, category: "snack", cost: 30),
  Food(name: "Chicken Samosa", calories: 170, protein: 9, carbs: 18, fat: 7, category: "snack", cost: 40),
  Food(name: "Beef Qeema Samosa", calories: 190, protein: 11, carbs: 18, fat: 9, category: "snack", cost: 45),
  Food(name: "Mix Pakoday", calories: 60, protein: 1, carbs: 7, fat: 4, category: "snack", cost: 10),
  Food(name: "Dahi Bhallay", calories: 230, protein: 7, carbs: 34, fat: 8, category: "snack", cost: 85),
  Food(name: "Fruit Chaat", calories: 140, protein: 2, carbs: 32, fat: 1, category: "snack", cost: 65),
  Food(name: "Gol Gappay", calories: 190, protein: 3, carbs: 32, fat: 6, category: "snack", cost: 70),
  Food(name: "Aloo Tikki", calories: 130, protein: 2, carbs: 20, fat: 5, category: "snack", cost: 25),
  Food(name: "French Fries", calories: 290, protein: 3, carbs: 38, fat: 14, category: "snack", cost: 70),
  Food(name: "Chicken Shawarma", calories: 410, protein: 22, carbs: 44, fat: 15, category: "snack", cost: 160),
  Food(name: "Chicken Roll Paratha", calories: 520, protein: 18, carbs: 54, fat: 24, category: "snack", cost: 180),

  // ==================== 6. BEVERAGES ====================
  Food(name: "Doodh Patti Chai", calories: 110, protein: 4, carbs: 14, fat: 5, category: "snack", cost: 40),
  Food(name: "Sada Chai With Sugar", calories: 75, protein: 2, carbs: 10, fat: 3, category: "snack", cost: 35),
  Food(name: "Sada Chai No Sugar", calories: 35, protein: 2, carbs: 3, fat: 2, category: "snack", cost: 35),
  Food(name: "Green Tea", calories: 5, protein: 0, carbs: 1, fat: 0, category: "snack", cost: 20),
  Food(name: "Kashmiri Chai", calories: 130, protein: 5, carbs: 11, fat: 7, category: "snack", cost: 60),
  Food(name: "Coffee With Milk", calories: 140, protein: 4, carbs: 18, fat: 5, category: "snack", cost: 65),
  Food(name: "Black Coffee", calories: 5, protein: 0, carbs: 0, fat: 0, category: "snack", cost: 50),
  Food(name: "Lassi Sweet", calories: 260, protein: 6, carbs: 32, fat: 11, category: "snack", cost: 70),
  Food(name: "Lassi Namkeen", calories: 140, protein: 6, carbs: 8, fat: 9, category: "snack", cost: 60),
  Food(name: "Sugarcane Juice", calories: 160, protein: 0, carbs: 40, fat: 0, category: "snack", cost: 40),
  Food(name: "Fresh Lime Soda", calories: 60, protein: 0, carbs: 15, fat: 0, category: "snack", cost: 50),

  // ==================== 7. FRUITS & DESSERTS ====================
  Food(name: "Banana", calories: 95, protein: 1, carbs: 24, fat: 0, category: "snack", cost: 15),
  Food(name: "Apple", calories: 85, protein: 0, carbs: 21, fat: 0, category: "snack", cost: 30),
  Food(name: "Mango", calories: 150, protein: 1, carbs: 38, fat: 0, category: "snack", cost: 50),
  Food(name: "Guava", calories: 45, protein: 1, carbs: 10, fat: 0, category: "snack", cost: 15),
  Food(name: "Watermelon Slice", calories: 60, protein: 1, carbs: 14, fat: 0, category: "snack", cost: 20),
  Food(name: "Khajoor", calories: 120, protein: 1, carbs: 32, fat: 0, category: "snack", cost: 20),
  Food(name: "Roasted Chana", calories: 135, protein: 7, carbs: 19, fat: 3, category: "snack", cost: 25),
  Food(name: "Gulab Jamun", calories: 150, protein: 2, carbs: 24, fat: 6, category: "snack", cost: 40),
  Food(name: "Jalebi", calories: 240, protein: 2, carbs: 44, fat: 7, category: "snack", cost: 30),
  Food(name: "Kheer", calories: 210, protein: 5, carbs: 32, fat: 6, category: "snack", cost: 60),
  Food(name: "Rasmalai", calories: 160, protein: 6, carbs: 18, fat: 8, category: "snack", cost: 70),
];