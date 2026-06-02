import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../language_controller.dart';
import 'package:get/get.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  double parseDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  String formatHeight(Map<String, dynamic> data) {
    double heightCm = parseDouble(data['heightCm']);
    String unit = data['heightUnit'] ?? "cm";

    if (unit == "ft") {
      double totalInches = heightCm / 2.54;
      int feet = (totalInches ~/ 12);
      int inches = (totalInches % 12).round();
      return "$feet ft $inches in";
    } else {
      return "${heightCm.toStringAsFixed(0)} cm";
    }
  }

  String translateGoal(String goal) {
    if (Get.locale?.languageCode == "ur") {
      if (goal == "lose") return "کم کرنا";
      if (goal == "gain") return "بڑھانا";
      if (goal == "maintain") return "برقرار رکھنا";
    }
    return goal;
  }

  // ✅ FIXED: activity level Urdu translation
  String translateActivity(String activity) {
    if (Get.locale?.languageCode == "ur") {
      if (activity == "low") return "کم";
      if (activity == "medium") return "درمیانہ";
      if (activity == "high") return "زیادہ";
    }
    return activity;
  }

  String formatBudget(dynamic value) {
    if (Get.locale?.languageCode == "ur") {
      return "$value روپے";
    }
    return "PKR $value";
  }

  String formatAge(dynamic value) {
    int age = int.tryParse(value?.toString() ?? '') ?? 0;

    if (Get.locale?.languageCode == "ur") {
      return "$age سال";
    }
    return "$age years";
  }

  double calculateCalorieGoal(Map<String, dynamic> data) {
    double weight = parseDouble(data['weight']);
    double height = parseDouble(data['heightCm']);
    int age = int.tryParse(data['age']?.toString() ?? '') ?? 0;
    String gender = (data['gender'] ?? 'female');

    double targetWeight = parseDouble(data['targetWeight']);
    int weeks = int.tryParse(data['targetWeeks']?.toString() ?? '') ?? 1;

    String activity = (data['activityLevel'] ?? 'medium');

    double bmr;
    if (gender == 'male') {
      bmr = 10 * weight + 6.25 * height - 5 * age + 5;
    } else {
      bmr = 10 * weight + 6.25 * height - 5 * age - 161;
    }

    double multiplier = 1.2;
    if (activity == 'medium') multiplier = 1.55;
    if (activity == 'high') multiplier = 1.75;

    double tdee = bmr * multiplier;

    double diff = targetWeight - weight;
    double dailyChange = (diff * 7700) / (weeks * 7);

    return tdee + dailyChange;
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text("Your Profile".tr),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        backgroundColor: const Color(0xFF203A43),
      iconTheme:const
      IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0F2027),
              Color(0xFF203A43),
              Color(0xFF2C5364),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user!.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final data = snapshot.data!.data() as Map<String, dynamic>;

            final double goal = calculateCalorieGoal(data);

            final existingGoal = data['calorieGoal'];

            if (existingGoal == null || existingGoal != goal.round()) {
              FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .update({
                "calorieGoal": goal.round(),
              });
            }

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    const Center(
                      child: Icon(Icons.person, size: 110, color: Colors.white),
                    ),
                    const SizedBox(height: 10),

                    const Text(
                      "Hala Azhar",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      "dietbuddy_user".tr,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 30),

                    _line("age".tr, formatAge(data['age'])),

                    _line(
                      "weight".tr,
                      "${data['weight'] ?? '-'} ${data['weightUnit'] ?? ''}",
                    ),

                    _line("height".tr, formatHeight(data)),

                    _line("budget".tr, formatBudget(data['budget'])),

                    _line("goal".tr, translateGoal(data['goal'] ?? '-')),

                    // ✅ FIXED HERE
                    _line(
                      "activity_level".tr,
                      translateActivity(data['activityLevel'] ?? '-'),
                    ),

                    _line(
                      "target_weight".tr,
                      "${data['targetWeight'] ?? '-'} kg",
                    ),

                    _line(
                      "target_time".tr,
                      "${data['targetWeeks'] ?? '-'} ${Get.locale?.languageCode == "ur" ? "ہفتے" : "weeks"}",
                    ),

                    _line(
                      "daily_calories".tr,
                      "${data['calorieGoal'] ?? '-'} kcal",
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _line(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 5),
          Container(height: 1, color: Colors.white24),
        ],
      ),
    );
  }
}