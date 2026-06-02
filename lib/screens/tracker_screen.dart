import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'history_screen.dart';
import '../language_controller.dart';
import 'package:get/get.dart';
import '../data/food_data.dart';

class TrackerScreen extends StatefulWidget {
  const TrackerScreen({Key? key}) : super(key: key);

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  final Color accentColor = const Color(0xFF1E566C);
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get userId => FirebaseAuth.instance.currentUser?.uid ?? "";

  String? selectedFood;
  double quantity = 1.0;
  int caloriesPerUnit = 0;
  String unit = "Piece";

  String sourceType = "home";

  String searchQuery = "";
  final TextEditingController _customFoodController = TextEditingController();
  bool isCustomFood = false;

  String get todayKey => DateTime.now().toString().substring(0, 10);

  void updateFoodMeta(String food, int calories) {
    final f = food.toLowerCase();

    if (f.contains("egg") || f.contains("samosa") || f.contains("kebab") || f.contains("burger") || f.contains("roll") || f.contains("banana") || f.contains("apple") || f.contains("mango") || f.contains("guava") || f.contains("khajoor") || f.contains("jamun") || f.contains("jalebi")) {
      unit = "Piece";
      quantity = 1.0;
    } else if (f.contains("milk") || f.contains("chai") || f.contains("tea") || f.contains("coffee") || f.contains("lassi") || f.contains("juice") || f.contains("soda")) {
      unit = "ml";
      quantity = 250.0;
    } else if (f.contains("rice") || f.contains("biryani") || f.contains("pulao") || f.contains("chawal") || f.contains("karahi") || f.contains("handi") || f.contains("curry") || f.contains("daal") || f.contains("sabzi") || f.contains("masala") || f.contains("bharta") || f.contains("saag")) {
      unit = "Plate";
      quantity = 1.0;
    } else if (f.contains("roti") || f.contains("paratha") || f.contains("naan") || f.contains("puri") || f.contains("slice")) {
      unit = "Bread";
      quantity = 1.0;
    } else {
      unit = "Serving";
      quantity = 1.0;
    }

    caloriesPerUnit = calories;
  }

  void adjustQuantity(bool isIncrement) {
    setState(() {
      if (unit == "ml") {
        if (isIncrement) quantity += 50.0;
        else if (quantity > 50.0) quantity -= 50.0;
      } else if (unit == "Plate") {
        if (isIncrement) quantity += 0.5;
        else if (quantity > 0.5) quantity -= 0.5;
      } else {
        if (isIncrement) quantity += 1.0;
        else if (quantity > 1.0) quantity -= 1.0;
      }
    });
  }

  String getQuantityText() {
    if (unit == "ml") return "${quantity.toInt()} ${"ml".tr}";
    String formattedQty = quantity % 1 == 0 ? quantity.toInt().toString() : quantity.toString();
    if (unit == "Plate") return "$formattedQty ${quantity == 1.0 ? "plate".tr : "plates".tr}";
    if (unit == "Bread") return "$formattedQty ${quantity == 1.0 ? "item".tr : "items".tr}";
    if (unit == "Piece") return "$formattedQty ${quantity == 1.0 ? "piece".tr : "pieces".tr}";
    return "$formattedQty ${quantity == 1.0 ? "serving".tr : "servings".tr}";
  }

  Future<void> addEntry() async {
    String finalFoodName = "";
    int finalCalories = 0;
    int finalCost = 0;

    if (isCustomFood) {
      if (_customFoodController.text.trim().isEmpty) return;
      finalFoodName = _customFoodController.text.trim();
      finalCalories = 150;
      finalCost = 60;
    } else {
      if (selectedFood == null) return;
      finalFoodName = selectedFood!;
      final item = foodDatabase.firstWhere((f) => f.name == selectedFood);

      int baseCalories = item.calories;
      int baseCost = item.cost;

      if (sourceType == "home") {
        if (item.category == "lunch" || item.category == "dinner") {
          baseCalories = (baseCalories * 0.85).round();
        }
        baseCost = (baseCost / 2.5).round();
        if (baseCost < 15 && item.category != "snack") baseCost = 15;
      }
      finalCalories = baseCalories;
      finalCost = baseCost;
    }

    double multiplier = unit == "ml" ? (quantity / 250.0) : quantity;
    int calculatedTotalCalories = (finalCalories * multiplier).round();
    int calculatedTotalCost = (finalCost * multiplier).round();

    await _db.collection("entries").add({
      "userId": userId,
      "food": finalFoodName,
      "qty": quantity % 1 == 0 ? quantity.toInt() : quantity,
      "unit": unit,
      "calories": calculatedTotalCalories,
      "cost": calculatedTotalCost,
      "timestamp": Timestamp.now(),
      "dateKey": todayKey,
      "sourceType": sourceType,
    });

    setState(() {
      selectedFood = null;
      _customFoodController.clear();
      isCustomFood = false;
      searchQuery = "";
      quantity = 1.0;
      unit = "Piece";
      sourceType = "home";
    });
  }

  @override
  void dispose() {
    _customFoodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isUrdu = Get.locale?.languageCode == "ur";

    return Scaffold(
      appBar: AppBar(
        title: Text("today_tracker".tr),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        backgroundColor: const Color(0xFF203A43),
        actions: [
          IconButton(icon: const Icon(Icons.history), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())))
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)]),
        ),
        child: Column(
          children: [
            const SizedBox(height: 20),

            if (!isCustomFood)
              GestureDetector(
                onTap: () async {
                  final String? selected = await showSearch<String>(
                    context: context,
                    delegate: FoodSearchDelegate(foodDatabase, isUrdu),
                  );
                  if (selected != null) {
                    final selectedItem = foodDatabase.firstWhere((f) => f.name == selected);
                    setState(() {
                      selectedFood = selected;
                      updateFoodMeta(selectedItem.name, selectedItem.calories);
                    });
                  }
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white24)
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        selectedFood == null ? "select_food".tr : (isUrdu ? selectedFood!.tr : selectedFood!),
                        style: TextStyle(color: selectedFood == null ? Colors.white70 : Colors.white, fontSize: 16),
                      ),
                      const Icon(Icons.arrow_drop_down, color: Colors.white70),
                    ],
                  ),
                ),
              ),

            if (isCustomFood)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                child: TextField(
                  controller: _customFoodController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "what_did_you_eat".tr,
                    hintStyle: const TextStyle(color: Colors.white70),
                    border: InputBorder.none,
                    suffixIcon: IconButton(icon: const Icon(Icons.cancel, color: Colors.white70), onPressed: () => setState(() { isCustomFood = false; _customFoodController.clear(); })),
                  ),
                ),
              ),

            const SizedBox(height: 12),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  onTap: () => setState(() { isCustomFood = !isCustomFood; selectedFood = null; searchQuery = ""; quantity = 1.0; }),
                  child: Text(isCustomFood ? "choose_from_list".tr : "cant_find_food".tr, style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 14.5, fontWeight: FontWeight.w500)),
                ),
              ),
            ),

            const SizedBox(height: 15),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(15)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("quantity".tr, style: const TextStyle(color: Colors.white)),
                  Row(
                    children: [
                      IconButton(onPressed: () => adjustQuantity(false), icon: const Icon(Icons.remove, color: Colors.white)),
                      Text(getQuantityText(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      IconButton(onPressed: () => adjustQuantity(true), icon: const Icon(Icons.add, color: Colors.white)),
                    ],
                  )
                ],
              ),
            ),

            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => sourceType = "home"),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: sourceType == "home" ? Colors.white.withOpacity(0.30) : Colors.white.withOpacity(0.10), borderRadius: BorderRadius.circular(15)),
                        child: Column(children: [const Icon(Icons.home, color: Colors.white), const SizedBox(height: 5), Text("home".tr, style: const TextStyle(color: Colors.white))]),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => sourceType = "outside"),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: sourceType == "outside" ? Colors.white.withOpacity(0.30) : Colors.white.withOpacity(0.10), borderRadius: BorderRadius.circular(15)),
                        child: Column(children: [const Icon(Icons.fastfood, color: Colors.white), const SizedBox(height: 5), Text("outside".tr, style: const TextStyle(color: Colors.white))]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: accentColor, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12)), onPressed: addEntry, child: Text("add_meal".tr, style: const TextStyle(color: Colors.white))),
            const SizedBox(height: 15),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _db.collection("entries").where("userId", isEqualTo: userId).orderBy("timestamp", descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final docs = snapshot.data!.docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final ts = data['timestamp'];
                    DateTime? date = (ts is Timestamp) ? ts.toDate() : (ts is int ? DateTime.fromMillisecondsSinceEpoch(ts) : null);
                    return date != null && date.day == DateTime.now().day;
                  }).toList();

                  if (docs.isEmpty) return Center(child: Text("no_meals".tr, style: const TextStyle(color: Colors.white70)));

                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 3.2),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      return Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white10)),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("${isUrdu ? data['food'].toString().tr : data['food']} x${data['qty']}", overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                            Text("${data['calories']} kcal", style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11)),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ✅ NEW CLASS: Handles search inside the dropdown list
class FoodSearchDelegate extends SearchDelegate<String> {
  final List<Food> foodList;
  final bool isUrdu;

  FoodSearchDelegate(this.foodList, this.isUrdu);
  @override
  String get searchFieldLabel => "search_food".tr;

  @override
  ThemeData appBarTheme(BuildContext context) {
    return ThemeData(
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF203A43)),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(color: Colors.white70),
        border: InputBorder.none,
      ),
      textTheme: const TextTheme(titleLarge: TextStyle(color: Colors.white)),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(icon: const Icon(Icons.clear, color: Colors.white), onPressed: () => query = '')
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
      icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => close(context, "")
  );

  @override
  Widget buildResults(BuildContext context) => buildSuggestions(context);

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = foodList.where((food) {
      final name = food.name.toLowerCase();
      final trans = food.name.tr.toLowerCase();
      return name.contains(query.toLowerCase()) || trans.contains(query.toLowerCase());
    }).toList();

    return Container(
      color: const Color(0xFF0F2027),
      child: ListView.builder(
        itemCount: suggestions.length,
        itemBuilder: (context, index) {
          final item = suggestions[index];
          return ListTile(
            title: Text(isUrdu ? item.name.tr : item.name, style: const TextStyle(color: Colors.white)),
            onTap: () => close(context, item.name),
          );
        },
      ),
    );
  }
}