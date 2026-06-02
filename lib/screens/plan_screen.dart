import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/plan_controller.dart';
import '../data/food_data.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  Food _parseFood(dynamic e) {
    if (e is Food) return e;
    if (e is Map) return Food.fromMap(Map<String, dynamic>.from(e));
    return Food(name: "Pakistani Meal", calories: 350, protein: 15, carbs: 40, fat: 10, category: "lunch", cost: 120);
  }

  @override
  Widget build(BuildContext context) {
    final PlanController controller = Get.put(PlanController());

    return Scaffold(
      appBar: AppBar(
        title: Text("weekly_plan".tr),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        backgroundColor: const Color(0xFF203A43),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => controller.generateAndSaveNewPlan(),
          )
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          ),
        ),
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator(color: Colors.greenAccent));
          }

          if (controller.weeklyPlan.isEmpty) {
            return const Center(child: Text("No Plan Available. Tap Refresh.", style: TextStyle(color: Colors.white)));
          }

          final displayedPlan = controller.weeklyPlan;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"].map((dayKey) {

              if (!displayedPlan.containsKey(dayKey)) return const SizedBox.shrink();

              String day = dayKey;
              Map<String, dynamic> meals = Map<String, dynamic>.from(displayedPlan[dayKey]);
              int dayCalorieTotal = 0;

              // ✅ FIX: Order mapping to ensure Breakfast -> Lunch -> Snacks -> Dinner sequence
              final orderedMealKeys = ["Breakfast", "Lunch", "Snacks", "Dinner"];

              return Card(
                color: Colors.black.withOpacity(0.3),
                margin: const EdgeInsets.only(bottom: 12),
                child: ExpansionTile(
                  title: Text(day.tr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  children: [
                    ...orderedMealKeys.map((mealKey) {
                      if (!meals.containsKey(mealKey)) return const SizedBox.shrink();

                      List<dynamic> rawFoodsList = (meals[mealKey] is List) ? meals[mealKey] : [];
                      List<Food> foods = rawFoodsList.map(_parseFood).toList();

                      int mealCalories = foods.fold(0, (p, e) => p + e.calories);
                      dayCalorieTotal += mealCalories;

                      return ListTile(
                        title: Text(mealKey.tr, style: const TextStyle(color: Colors.greenAccent, fontSize: 12)),
                        subtitle: Text(
                          foods.map((f) => f.name.tr).join("، "),
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              Get.locale?.languageCode == "ur" ? "کیلوریz $mealCalories" : "$mealCalories kcal",
                              style: const TextStyle(color: Colors.white, fontSize: 13),
                            ),
                            // ✅ REMOVED: Individual meal cost lines are completely deleted from here
                          ],
                        ),
                      );
                    }).toList(),

                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            Get.locale?.languageCode == "ur" ? "${"daily_total".tr}: کیلوریز $dayCalorieTotal" : "${"daily_total".tr}: $dayCalorieTotal kcal",
                            style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              );
            }).toList(),
          );
        }),
      ),
    );
  }
}