import 'dart:math';
import '../data/food_data.dart';

class PlanGenerator {
  static Map<String, dynamic> generateWeeklyPlan(
      int targetCalories,
      int budgetLimit, {
        String goal = "gain",
      }) {
    Map<String, dynamic> weeklyPlan = {};
    List<String> days = [
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday",
      "Sunday"
    ];

    List<Food> breakfasts =
    foodDatabase.where((f) => f.category == "breakfast").toList();
    List<Food> lunches =
    foodDatabase.where((f) => f.category == "lunch").toList();
    List<Food> dinners =
    foodDatabase.where((f) => f.category == "dinner").toList();
    List<Food> snacks =
    foodDatabase.where((f) => f.category == "snack").toList();

    Food rotiFood = foodDatabase.firstWhere(
          (f) =>
      f.name.toLowerCase().contains("roti") ||
          f.name.toLowerCase().contains("chapati"),
      orElse: () => Food(
        name: "Roti",
        calories: 120,
        protein: 3,
        carbs: 26,
        fat: 0,
        category: "lunch",
        cost: 20,
      ),
    );

    final random = Random();

    int minCals, maxCals;
    if (goal.toLowerCase() == "gain") {
      minCals = targetCalories;
      maxCals = targetCalories + 150;
    } else {
      minCals = targetCalories - 150;
      maxCals = targetCalories;
    }

    for (String day in days) {
      Map<String, List<Map<String, dynamic>>> dayMeals = {
        "Breakfast": [],
        "Lunch": [],
        "Dinner": [],
        "Snacks": []
      };

      int globalAttempts = 0;
      bool foundPerfectDay = false;

      List<String> usedMealNames = [];

      while (!foundPerfectDay && globalAttempts < 500) {
        globalAttempts++;

        // 🎯 UNIQUE PICK HELPER (NO REPEATS)
        Food pickUnique(List<Food> list) {
          Food item;
          int attempts = 0;

          do {
            item = list[random.nextInt(list.length)];
            attempts++;
          } while (usedMealNames.contains(item.name) && attempts < 10);

          usedMealNames.add(item.name);
          return item;
        }

        // 🎯 CALORIE DISTRIBUTION TARGETS
        int breakfastTarget = (targetCalories * 0.25).round();
        int lunchTarget = (targetCalories * 0.35).round();
        int dinnerTarget = (targetCalories * 0.30).round();
        int snackTarget = (targetCalories * 0.10).round();

        // 🍳 BREAKFAST (2–3 items)
        Food b1 = pickUnique(breakfasts);
        Food b2 = pickUnique(breakfasts);
        Food b3 = pickUnique(breakfasts);

        int breakfastCalories = b1.calories + b2.calories + b3.calories;

        // 🍛 LUNCH
        Food l = pickUnique(lunches);

        bool lunchNeedsRoti = !l.name.toLowerCase().contains("rice") &&
            !l.name.toLowerCase().contains("biryani") &&
            !l.name.toLowerCase().contains("pulao");

        // 🍛 DINNER
        Food d = pickUnique(dinners);

        bool dinnerNeedsRoti = !d.name.toLowerCase().contains("rice") &&
            !d.name.toLowerCase().contains("biryani") &&
            !d.name.toLowerCase().contains("pulao");

        // 🍪 SNACKS (2–3 items)
        List<Food> sList = [];
        int snackCount = 2 + random.nextInt(2);

        for (int i = 0; i < snackCount; i++) {
          sList.add(pickUnique(snacks));
        }

        int snackCalories =
        sList.fold(0, (sum, item) => sum + item.calories);

        // 🎯 TOTAL CALORIES (UNCHANGED LOGIC, ONLY STRUCTURED)
        int total = breakfastCalories +
            l.calories +
            d.calories +
            (lunchNeedsRoti ? rotiFood.calories : 0) +
            (dinnerNeedsRoti ? rotiFood.calories : 0) +
            snackCalories;

        if (total >= minCals && total <= maxCals) {
          // Breakfast (3 items)
          dayMeals["Breakfast"]!.add(b1.toMap());
          dayMeals["Breakfast"]!.add(b2.toMap());
          dayMeals["Breakfast"]!.add(b3.toMap());

          // Lunch
          dayMeals["Lunch"]!.add(l.toMap());
          if (lunchNeedsRoti) dayMeals["Lunch"]!.add(rotiFood.toMap());

          // Dinner
          dayMeals["Dinner"]!.add(d.toMap());
          if (dinnerNeedsRoti) dayMeals["Dinner"]!.add(rotiFood.toMap());

          // Snacks (2–3 items)
          for (var s in sList) {
            dayMeals["Snacks"]!.add(s.toMap());
          }

          foundPerfectDay = true;
        }
      }

      // 🔁 FALLBACK (UNCHANGED LOGIC)
      if (!foundPerfectDay) {
        Food b = breakfasts[0];
        Food l = lunches[0];
        Food d = dinners[0];

        dayMeals["Breakfast"]!.add(b.toMap());
        dayMeals["Lunch"]!.add(l.toMap());
        dayMeals["Dinner"]!.add(d.toMap());

        int diff = targetCalories - (b.calories + l.calories + d.calories);

        if (diff > 0) {
          dayMeals["Snacks"]!.add({
            "name": "Custom Nutrition Pack",
            "calories": diff + 50,
            "protein": 15,
            "carbs": 30,
            "fat": 10,
            "cost": 50
          });
        }
      }

      weeklyPlan[day] = dayMeals;
    }

    return weeklyPlan;
  }
}