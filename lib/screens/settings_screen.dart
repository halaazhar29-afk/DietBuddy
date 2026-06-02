import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../language_controller.dart';
import 'package:get/get.dart';
import '../services/plan_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  String get userId => FirebaseAuth.instance.currentUser?.uid ?? "";

  String formatHeight(dynamic cmValue, String? unit) {
    try {
      double cm = double.tryParse(cmValue.toString()) ?? 0;
      if (cm <= 0) return "-";

      if (unit == "ft" || unit == "feet" || unit == "Feet & Inches") {
        double totalInches = cm / 2.54;
        int feet = (totalInches / 12).floor();
        int inches = (totalInches % 12).round();

        if (inches == 12) {
          feet++;
          inches = 0;
        }

        // ✅ Urdu aur English dono ke liye simple format
        // Taake Right-to-Left alignment mein text ulta na nazar aaye
        return "$feet ft $inches in";
      } else {
        return "$cm cm";
      }
    } catch (e) {
      return cmValue.toString();
    }
  }

  Future<void> updateField(String field, dynamic value) async {
    final docRef = FirebaseFirestore.instance.collection('users').doc(userId);
    dynamic finalValue = value;

    if (field == "age" || field == "targetWeeks" || field == "budget") {
      finalValue = int.tryParse(value.toString()) ?? 0;
    } else if (field == "weight" || field == "targetWeight" || field == "heightCm") {
      finalValue = double.tryParse(value.toString()) ?? 0;
    }

    await docRef.update({field: finalValue});

    final snapshot = await docRef.get();
    final data = snapshot.data() as Map<String, dynamic>? ?? {};

    double parseDouble(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0;
    }

    double weight = parseDouble(data['weight']);
    double targetWeight = parseDouble(data['targetWeight']);

    // ✅ NEW LOGIC: Automatically update goal based on weight comparison
    String autoGoal = "maintain";
    if (targetWeight > weight) {
      autoGoal = "gain";
    } else if (targetWeight < weight) {
      autoGoal = "lose";
    }

    // Goal ko update karein
    await docRef.update({"goal": autoGoal});

    // Baqi calorie calculation logic waisa hi hai
    double height = parseDouble(data['heightCm']);
    int age = int.tryParse(data['age']?.toString() ?? '') ?? 0;
    int weeks = int.tryParse(data['targetWeeks']?.toString() ?? '') ?? 1;
    String activity = data['activityLevel'] ?? 'medium';

    double bmr = 10 * weight + 6.25 * height - 5 * age + 5;
    double multiplier = (activity == 'medium') ? 1.55 : (activity == 'high' ? 1.75 : 1.2);
    double tdee = bmr * multiplier;
    double diff = targetWeight - weight;
    double dailyChange = (diff * 7700) / (weeks * 7);
    double finalCalories = tdee + dailyChange;

    await docRef.update({"calorieGoal": finalCalories.round()});
    await docRef.collection("plans").doc("weeklyPlan").delete();

    try {
      if (Get.isRegistered<PlanController>()) {
        final planController = Get.find<PlanController>();
        planController.calorieGoal = finalCalories.round();
        if (data['budget'] != null) {
          planController.budget = int.tryParse(data['budget'].toString()) ?? 5000;
        }
        await planController.generateAndSaveNewPlan();
      }
    } catch (e) {
      print("Background refresh error: $e");
    }
  }

  String translateActivity(String value) {
    if (Get.locale?.languageCode == "ur") {
      if (value == "low") return "کم";
      if (value == "medium") return "درمیانہ";
      if (value == "high") return "زیادہ";
    } else {
      if (value == "low") return "Low";
      if (value == "medium") return "Medium";
      if (value == "high") return "High";
    }
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final LanguageController langController = Get.find();

    return Scaffold(
      appBar: AppBar(
        title: Text("Settings".tr),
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
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          ),
        ),
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('users').doc(userId).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

            final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};

            // ✅ Yahan hum user ka saved unit fetch kar rahe hain
            String? userUnit = data['heightUnit'];

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _sectionTitle("profile_settings".tr),
                  _card([
                    _item(
                      context,
                      "age".tr,
                      "${data['age'] ?? '-'} ${'years'.tr}",
                          () => _editDialog(context, "age".tr, "age"),
                    ),
                    _item(
                      context,
                      "height".tr,
                      // ✅ Ab ye function unit ko dekh kar height dikhayega
                      formatHeight(data['heightCm'], userUnit),
                          () => _editDialog(context, "height".tr, "heightCm"),
                    ),
                    _item(
                      context,
                      "weight".tr,
                      "${data['weight'] ?? '-'} kg",
                          () => _editDialog(context, "weight".tr, "weight"),
                    ),
                    _item(
                      context,
                      "target_weight".tr,
                      "${data['targetWeight'] ?? '-'} kg",
                          () => _editDialog(context, "target_weight".tr, "targetWeight"),
                    ),
                    _item(
                      context,
                      "goal".tr,
                      "${(data['goal'] ?? '-').toString().tr}",
                          () => _editDialog(context, "goal".tr, "goal"),
                    ),
                    _item(
                      context,
                      "activity_level".tr,
                      translateActivity(data['activityLevel'] ?? '-'),
                          () => _editDialog(context, "activity_level".tr, "activityLevel"),
                    ),
                    _item(
                      context,
                      "target_weeks".tr,
                      "${data['targetWeeks'] ?? '-'} ${'target_weeks'.tr}",
                          () => _editDialog(context, "target_weeks".tr, "targetWeeks"),
                    ),
                    _item(
                      context,
                      "budget".tr,
                      Get.locale?.languageCode == "ur"
                          ? "${data['budget'] ?? '-'} روپے"
                          : "PKR ${data['budget'] ?? '-'}",
                          () => _editDialog(context, "budget".tr, "budget"),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  _sectionTitle("app_settings".tr),
                  _card([
                    ListTile(
                      title: Text("language".tr, style: const TextStyle(color: Colors.white)),
                      subtitle: Text(
                        langController.isUrdu.value ? "urdu".tr : "english".tr,
                        style: const TextStyle(color: Colors.white54),
                      ),
                      trailing: const Icon(Icons.arrow_drop_down, color: Colors.white70),
                      onTap: () => _showLanguageDialog(context, langController),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  _sectionTitle("account".tr),
                  _card([
                    ListTile(
                      title: Text("logout".tr, style: const TextStyle(color: Colors.red)),
                      onTap: () => FirebaseAuth.instance.signOut(),
                    ),
                  ]),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, LanguageController controller) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF203A43),
        title: Text("choose_language".tr, style: const TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text("english".tr, style: const TextStyle(color: Colors.white)),
              onTap: () {
                controller.isUrdu.value = false;
                Get.updateLocale(const Locale('en'));
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text("urdu".tr, style: const TextStyle(color: Colors.white)),
              onTap: () {
                controller.isUrdu.value = true;
                Get.updateLocale(const Locale('ur'));
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold)),
    ),
  );

  Widget _card(List<Widget> children) => Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
    child: Column(children: children),
  );

  Widget _item(BuildContext context, String title, String value, VoidCallback onTap) =>
      ListTile(
        title: Text(title, style: const TextStyle(color: Colors.white)),
        subtitle: Text(value, style: const TextStyle(color: Colors.white54)),
        trailing: const Icon(Icons.edit, color: Colors.white54),
        onTap: onTap,
      );

  void _editDialog(BuildContext context, String title, String field) {
    final controller = TextEditingController();

    // Check if current language is Urdu
    final isUrdu = Get.locale?.languageCode == "ur";

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF203A43),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          // ✅ THIS IS THE MAGIC LINE:
          // If Urdu, start typing from Right. If English, start from Left.
          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,

          keyboardType: (field == "age" || field == "weight" || field == "budget")
              ? TextInputType.number
              : TextInputType.text,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
              hintText: "enter_value".tr,
              hintStyle: const TextStyle(color: Colors.white54)
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("cancel".tr, style: const TextStyle(color: Colors.white70))
          ),
          ElevatedButton(
            onPressed: () {
              updateField(field, controller.text);
              Navigator.pop(context);
            },
            child: Text("save".tr),
          ),
        ],
      ),
    );
  }
}