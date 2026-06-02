import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dashboard_screen.dart';
import '../language_controller.dart';
import 'package:get/get.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int step = 1;

  final TextEditingController ageController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController budgetController = TextEditingController();

  final TextEditingController targetWeightController = TextEditingController();
  final TextEditingController weeksController = TextEditingController();

  String weightUnit = "kg";
  String heightUnit = "cm";

  int feet = 0;
  int inches = 0;

  String activityLevel = "low";

  Future<void> saveData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    double heightCm;

    if (heightUnit == "ft") {
      heightCm = (feet * 30.48) + (inches * 2.54);
    } else {
      heightCm = double.tryParse(heightController.text.trim()) ?? 0;
    }

    double weight = double.tryParse(weightController.text.trim()) ?? 0;
    int age = int.tryParse(ageController.text.trim()) ?? 0;

    double bmr = (10 * weight + 6.25 * heightCm - 5 * age + 5);

    double multiplier = 1.2;
    if (activityLevel == "low") multiplier = 1.2;
    if (activityLevel == "medium") multiplier = 1.55;
    if (activityLevel == "high") multiplier = 1.75;

    double tdee = bmr * multiplier;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      "age": age,
      "weight": weight,
      "weightUnit": weightUnit,
      "heightCm": heightCm,
      "heightUnit": heightUnit,
      "budget": int.tryParse(budgetController.text.trim()) ?? 0,
      "targetWeight": double.tryParse(targetWeightController.text.trim()) ?? 0,
      "targetWeeks": int.tryParse(weeksController.text.trim()) ?? 1,
      "activityLevel": activityLevel,
      "calorieGoal": tdee.round(),
      "hasSeenOnboarding": true,
    }, SetOptions(merge: true));
  }

  Widget inputField(String hint, TextEditingController controller,
      {bool isNumber = false}) {
    return SizedBox(
      height: 56,
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint.tr,
          hintStyle: const TextStyle(color: Colors.white54),
          filled: true,
          fillColor: Colors.white.withOpacity(0.1),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget buildStepContent() {
    switch (step) {
      case 1:
        return inputField("age", ageController, isNumber: true);

      case 2:
        return Column(
          children: [
            SizedBox(
              height: 56,
              child: TextField(
                controller: weightController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "enter_weight".tr,
                  hintStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: ["kg", "lbs"].map((u) {
                final selected = weightUnit == u;
                return GestureDetector(
                  onTap: () => setState(() => weightUnit = u),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? Colors.green : Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      u.toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );

      case 3:
        return Column(
          children: [
            if (heightUnit == "cm")
              SizedBox(
                height: 56,
                child: TextField(
                  controller: heightController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "height".tr,
                    hintStyle: const TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "feet".tr,
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.1),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (v) => feet = int.tryParse(v) ?? 0,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "inches".tr,
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.1),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (v) => inches = int.tryParse(v) ?? 0,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: ["cm", "ft"].map((u) {
                final selected = heightUnit == u;
                return GestureDetector(
                  onTap: () => setState(() => heightUnit = u),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? Colors.green : Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      u.toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );

      case 4:
        return inputField("budget".tr, budgetController, isNumber: true);

      case 5:
        return Column(
          children: [
            inputField("target_weight", targetWeightController, isNumber: true),
            const SizedBox(height: 20),
            inputField("target_weeks", weeksController, isNumber: true),
          ],
        );

    // ⭐ NEW STEP ADDED
      case 6:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "activity_level".tr,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 20),
            Column(
              children: ["low", "medium", "high"].map((level) {
                final selected = activityLevel == level;
                return GestureDetector(
                  onTap: () => setState(() => activityLevel = level),
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                    decoration: BoxDecoration(
                      color: selected ? Colors.green : Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      level.tr,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );

      case 7:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.celebration, color: Colors.green, size: 80),
            const SizedBox(height: 20),
            Text(
              "all_set".tr + " 🎉",
              style: const TextStyle(color: Colors.white, fontSize: 22),
              textAlign: TextAlign.center,
            ),
          ],
        );

      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(30),
                ),
                height: MediaQuery.of(context).size.height * 0.75,
                child: Column(
                  children: [
                    Row(
                      children: List.generate(7, (index) {
                        return Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 5,
                            decoration: BoxDecoration(
                              color: step > index ? Colors.green : Colors.white24,
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 30),

                    Expanded(child: Center(child: buildStepContent())),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (step > 1)
                          TextButton(
                            onPressed: () => setState(() => step--),
                            child: Text("back".tr,
                                style: const TextStyle(color: Colors.white)),
                          )
                        else
                          const SizedBox(width: 60),

                        ElevatedButton(
                          onPressed: () async {
                            if (step == 7) {
                              await saveData();
                              if (mounted) {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const DashboardScreen(),
                                  ),
                                );
                              }
                            } else {
                              setState(() => step++);
                            }
                          },
                          child: Text(step == 7 ? "finish".tr : "next".tr),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}