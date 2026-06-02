import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/plan_generator.dart';
import '../data/food_data.dart';

class PlanController extends GetxController {
  var weeklyPlan = <String, dynamic>{}.obs;
  var isLoading = true.obs;

  int calorieGoal = 2000;
  int budget = 1000;

  String get userId => FirebaseAuth.instance.currentUser?.uid ?? "";

  @override
  void onInit() {
    super.onInit();
    loadPlanFromDatabase();
  }

  Future<void> loadPlanFromDatabase() async {
    isLoading.value = true;
    try {
      if (userId.isEmpty) {
        // Bina login ke default plan
        weeklyPlan.value = PlanGenerator.generateWeeklyPlan(calorieGoal, budget);
        return;
      }

      // 1. Fresh profile data load karo
      DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection("users").doc(userId).get();
      if (userDoc.exists && userDoc.data() != null) {
        final userData = userDoc.data() as Map<String, dynamic>;
        calorieGoal = (userData['calorieGoal'] ?? 2000).toInt();
        budget = (userData['budget'] ?? 1000).toInt();
      }

      // 2. Saved plan fetch karo
      DocumentSnapshot planDoc = await FirebaseFirestore.instance.collection("users").doc(userId).collection("plans").doc("weeklyPlan").get();

      if (!planDoc.exists || planDoc.data() == null) {
        await generateAndSaveNewPlan();
      } else {
        final savedData = planDoc.data() as Map<String, dynamic>;
        int savedCalorieGoal = (savedData['calorieGoal'] ?? 0).toInt();
        int savedBudget = (savedData['budget'] ?? 0).toInt();

        // ✅ ISSUE FIX: Agar budget YA calorieGoal mein se kuch bhi badla hai, toh regenerate karo
        if (savedCalorieGoal != calorieGoal || savedBudget != budget) {
          print("Profile Mismatch! Regenerating for new settings...");
          await generateAndSaveNewPlan();
        } else {
          if (savedData['plan'] != null) {
            weeklyPlan.value = Map<String, dynamic>.from(savedData['plan']);
          } else {
            await generateAndSaveNewPlan();
          }
        }
      }
    } catch (e) {
      print("Error loading plan: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> generateAndSaveNewPlan() async {
    isLoading.value = true;
    try {
      String userGoal = "gain";
      DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection("users").doc(userId).get();
      if(userDoc.exists) {
        userGoal = userDoc.get('goal') ?? "gain";
      }

      // 🎯 GENERATION
      Map<String, dynamic> newPlan = PlanGenerator.generateWeeklyPlan(
          calorieGoal,
          budget,
          goal: userGoal
      );

      // ✅ SAVING: Firestore mein naya budget aur calories bhi save karein
      if (userId.isNotEmpty) {
        await FirebaseFirestore.instance.collection("users").doc(userId).collection("plans").doc("weeklyPlan").set({
          "plan": newPlan,
          "calorieGoal": calorieGoal,
          "budget": budget,
          "createdAt": FieldValue.serverTimestamp(),
        });
      }

      weeklyPlan.value = newPlan;
    } catch (e) {
      print("Exception generation: $e");
    } finally {
      isLoading.value = false;
    }
  }
}