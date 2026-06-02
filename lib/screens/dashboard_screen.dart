import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import 'tracker_screen.dart';
import 'plan_screen.dart';
import 'budget_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'spin_wheel_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  String get userId => FirebaseAuth.instance.currentUser?.uid ?? "";

  Stream<DocumentSnapshot> getUserStream() {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .snapshots();
  }

  Stream<QuerySnapshot> getMealsStream() {
    return FirebaseFirestore.instance
        .collection('entries')
        .where('userId', isEqualTo: userId)
        .snapshots();
  }

  // ⭐ STREAK FEATURE: Calculate streak
  int calculateStreak(List<QueryDocumentSnapshot> docs) {
    final now = DateTime.now();

    Set<String> activeDays = {};

    for (var d in docs) {
      final data = d.data() as Map<String, dynamic>;
      final ts = data['timestamp'];

      DateTime? date;

      if (ts is Timestamp) {
        date = ts.toDate();
      } else if (ts is int) {
        date = DateTime.fromMillisecondsSinceEpoch(ts);
      }

      if (date != null) {
        activeDays.add("${date.year}-${date.month}-${date.day}");
      }
    }

    int streak = 0;

    for (int i = 0; i < 365; i++) {
      final checkDay = now.subtract(Duration(days: i));
      final key = "${checkDay.year}-${checkDay.month}-${checkDay.day}";

      if (activeDays.contains(key)) {
        streak++;
      } else {
        break;
      }
    }

    return streak;
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = Get.locale?.languageCode == "ur";

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0F2027),
              Color(0xFF203A43),
              Color(0xFF2C5364),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: StreamBuilder<DocumentSnapshot>(
              stream: getUserStream(),
              builder: (context, userSnap) {
                final user =
                    userSnap.data?.data() as Map<String, dynamic>? ?? {};

                final calorieGoal =
                    int.tryParse(user['calorieGoal']?.toString() ?? '') ?? 0;

                return StreamBuilder<QuerySnapshot>(
                  stream: getMealsStream(),
                  builder: (context, mealSnap) {
                    int calories = 0;

                    if (mealSnap.hasData) {
                      final now = DateTime.now();
                      final todayStart = DateTime(now.year, now.month, now.day);
                      final tomorrowStart =
                      todayStart.add(const Duration(days: 1));

                      for (var d in mealSnap.data!.docs) {
                        final data = d.data() as Map<String, dynamic>;
                        final ts = data['timestamp'];
                        DateTime? mealTime;

                        if (ts is Timestamp) {
                          mealTime = ts.toDate();
                        } else if (ts is int) {
                          mealTime =
                              DateTime.fromMillisecondsSinceEpoch(ts);
                        }

                        if (mealTime != null &&
                            mealTime.isAfter(todayStart) &&
                            mealTime.isBefore(tomorrowStart)) {
                          final c = data['calories'];
                          if (c is num) {
                            calories += c.toInt();
                          }
                        }
                      }
                    }

                    int remainingCalories = calorieGoal - calories;
                    double percent =
                    calorieGoal == 0 ? 0 : calories / calorieGoal;
                    if (percent > 1) percent = 1;

                    // ⭐ STREAK VALUE
                    int streak = mealSnap.hasData
                        ? calculateStreak(mealSnap.data!.docs)
                        : 0;

                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "dietbuddy".tr,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            PopupMenuButton<String>(
                              color: const Color(0xFF203A43),
                              icon: const Icon(Icons.menu, color: Colors.white),
                              onSelected: (value) async {
                                if (value == 'settings') {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                          const SettingsScreen()));
                                } else if (value == 'logout') {
                                  await FirebaseAuth.instance.signOut();
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                    value: 'settings',
                                    child: Text("Settings".tr,
                                        style: const TextStyle(
                                            color: Colors.white))),
                                PopupMenuItem(
                                    value: 'logout',
                                    child: Text("logout".tr,
                                        style: const TextStyle(
                                            color: Colors.white))),
                              ],
                            )
                          ],
                        ),

                        const SizedBox(height: 20),

                        // --- CALORIES INFO BOX ---
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${"calories_today".tr}: ${isUrdu ? "کیلوریز $calories" : "$calories kcal"}",
                                style: const TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "${"goal".tr}: ${isUrdu ? "کیلوریز $calorieGoal" : "$calorieGoal kcal"}",
                                style: const TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "${"remaining".tr}: ${isUrdu ? "کیلوریز $remainingCalories" : "$remainingCalories kcal"}",
                                style: TextStyle(
                                  color: remainingCalories < 0
                                      ? Colors.red
                                      : Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        LinearProgressIndicator(
                          value: percent,
                          backgroundColor: Colors.white24,
                          color: Colors.green,
                        ),

                        const SizedBox(height: 15),

                        // ⭐ STREAK UI CARD (ADDED HERE)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF1B5E57).withOpacity(0.35),
                                const Color(0xFF0F2027).withOpacity(0.25),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.greenAccent.withOpacity(0.4)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.greenAccent.withOpacity(0.15),
                                blurRadius: 10,
                                spreadRadius: 1,
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.local_fire_department,
                                  color: Colors.greenAccent, size: 30),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                    streak == 0
                    ? (isUrdu
                    ? "آپ کی اسٹریک صفر ہو گئی ہے۔ آج سے دوبارہ شروع کریں 💪"
                        : "Your streak has reset. Start again today 💪")
                        : (isUrdu
                    ? "🔥 آپ کی اسٹریک: $streak دن\nجاری رکھیں 💪"
                        : "🔥 Your Streak: $streak Days\nKeep going 💪"),

                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 15),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const SpinWheelScreen()),
                            );
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.greenAccent.withOpacity(0.25)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.casino, color: Colors.greenAccent, size: 28),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    isUrdu
                                        ? "🎁 روزانہ اسپن کھیلیں (مزید انعامات)"
                                        : "🎁 Try your daily spin (Win rewards!)",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),

                        _buildDailyTipCard(isUrdu),

                        const SizedBox(height: 10),

                        Expanded(
                          child: GridView.count(
                            crossAxisCount: 2,
                            children: [
                              card(context, Icons.track_changes,
                                  "tracker", const TrackerScreen()),
                              card(context, Icons.calendar_month, "plan",
                                  const PlanScreen()),
                              card(context, Icons.wallet, "budget_screen",
                                  const BudgetScreen()),
                              card(context, Icons.person, "profile",
                                  const ProfileScreen()),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // --- DAILY TIP (UNCHANGED)
  Widget _buildDailyTipCard(bool isUrdu) {
    int dayIndex = (DateTime.now().day - 1) % 30;
    String langKey = isUrdu ? 'ur' : 'en';

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('daily_tips')
          .doc(dayIndex.toString())
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists)
          return const SizedBox();

        var data = snapshot.data!.data() as Map<String, dynamic>;
        String tip = data[langKey] ?? data['en'];

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(
            children: [
              const Icon(Icons.lightbulb,
                  color: Colors.amber, size: 30),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isUrdu ? "آج کی ٹپ" : "Daily Health Tip",
                      style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      tip,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget card(BuildContext context, IconData icon, String title,
      Widget screen) {
    return InkWell(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => screen)),
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(height: 8),
            Text(title.tr,
                style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}