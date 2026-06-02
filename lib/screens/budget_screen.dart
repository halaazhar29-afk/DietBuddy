import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../language_controller.dart';
import 'package:get/get.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({Key? key}) : super(key: key);

  String get userId => FirebaseAuth.instance.currentUser?.uid ?? "";

  String get todayKey => DateTime.now().toString().substring(0, 10);

  int calculateSpent(List<QueryDocumentSnapshot> docs) {
    int total = 0;

    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      total += (data['cost'] ?? 0) as int;
    }

    return total;
  }

  @override
  Widget build(BuildContext context) {
    final FirebaseFirestore db = FirebaseFirestore.instance;
    final lang = Get.find<LanguageController>();

    return Scaffold(
      appBar: AppBar(
        title: Text("budget_overview".tr),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20, // Profile screen jaisa size
          fontWeight: FontWeight.bold,
        ),
        backgroundColor: const Color(0xFF203A43),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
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

          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: StreamBuilder(
              stream: db
                  .collection("entries")
                  .where("dateKey", isEqualTo: todayKey)
                  .where("userId", isEqualTo: userId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;
                int spent = calculateSpent(docs);

                return StreamBuilder<DocumentSnapshot>(
                  stream: db.collection("users").doc(userId).snapshots(),
                  builder: (context, userSnapshot) {
                    if (!userSnapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final userData =
                        userSnapshot.data!.data() as Map<String, dynamic>? ?? {};

                    int budget = int.tryParse(
                        userData['budget']?.toString() ?? '') ??
                        0;

                    double progress =
                    budget == 0 ? 0 : (spent / budget).clamp(0.0, 1.0);

                    int remaining = budget - spent;

                    String status;
                    Color statusColor;

                    if (spent == 0) {
                      status = "budget_start_tracking".tr;
                      statusColor = Colors.white70;
                    } else if (spent <= budget) {
                      status = "budget_within".tr;
                      statusColor = Colors.green;
                    } else {
                      status = "budget_exceeded".tr;
                      statusColor = Colors.red;
                    }

                    final isUrdu =
                        Get.locale?.languageCode == "ur";

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        const SizedBox(height: 20),

                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [

                              Text(
                                isUrdu
                                    ? "${"spent".tr}: روپے $spent"
                                    : "${"spent".tr}: PKR $spent",
                                style: const TextStyle(
                                  color: Colors.white70,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                isUrdu
                                    ? "${"budget".tr}: روپے $budget"
                                    : "${"budget".tr}: PKR $budget",
                                style: const TextStyle(
                                  color: Colors.white70,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                isUrdu
                                    ? "${"remaining".tr}: روپے $remaining"
                                    : "${"remaining".tr}: PKR $remaining",
                                style: TextStyle(
                                  color: remaining < 0
                                      ? Colors.red
                                      : Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 12),

                              LinearProgressIndicator(
                                value: progress,
                                backgroundColor: Colors.white24,
                                color: spent > budget
                                    ? Colors.red
                                    : Colors.green,
                              ),

                              const SizedBox(height: 12),

                              Text(
                                status,
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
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
    );
  }
}