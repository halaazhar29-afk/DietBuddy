import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../language_controller.dart';
import 'package:get/get.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  bool isYesterday(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    return isSameDay(date, yesterday);
  }

  bool isThisWeek(DateTime date) {
    final now = DateTime.now();

    final weekAgo = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 7));

    return date.isAfter(weekAgo) &&
        !isSameDay(date, DateTime.now()) &&
        !isYesterday(date);
  }

  String translateFood(String food) {
    if (Get.locale?.languageCode == 'ur') {
      return food.tr;
    }
    return food;
  }

  Widget item(Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              "${translateFood(data['food'])} x${data['qty']}",
              style: const TextStyle(
                color: Colors.white,
              ),
            ),
          ),
          Text(
            "${data['calories']} kcal",
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text("meal_history".tr),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        backgroundColor:  const Color(0xFF203A43),
        iconTheme:const
        IconThemeData(color: Colors.white),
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
        child: StreamBuilder<QuerySnapshot>(
          stream: db
              .collection("entries")
              .orderBy(
            "timestamp",
            descending: true,
          )
              .limit(50)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                ),
              );
            }

            final docs = snapshot.data!.docs;

            List<Widget> today = [];
            List<Widget> yesterday = [];
            List<Widget> week = [];
            List<Widget> older = [];

            for (var doc in docs) {
              final data =
              doc.data() as Map<String, dynamic>;

              final ts = data['timestamp'];

              DateTime? date;

              if (ts is Timestamp) {
                date = ts.toDate();
              } else if (ts is int) {
                date = DateTime.fromMillisecondsSinceEpoch(ts);
              }

              if (date == null) continue;

              final widgetItem = item(data);

              if (isSameDay(date, DateTime.now())) {
                today.add(widgetItem);
              } else if (isYesterday(date)) {
                yesterday.add(widgetItem);
              } else if (isThisWeek(date)) {
                week.add(widgetItem);
              } else {
                older.add(widgetItem);
              }
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [

                // TODAY
                Text(
                  "today".tr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                today.isEmpty
                    ? Text(
                  "no_entries".tr,
                  style: const TextStyle(
                    color: Colors.white70,
                  ),
                )
                    : Column(children: today),

                const SizedBox(height: 20),

                // YESTERDAY
                Text(
                  "yesterday".tr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                yesterday.isEmpty
                    ? Text(
                  "no_entries_yesterday".tr,
                  style: const TextStyle(
                    color: Colors.white70,
                  ),
                )
                    : Column(children: yesterday),

                const SizedBox(height: 20),

                // THIS WEEK
                if (week.isNotEmpty) ...[
                  Text(
                    "this_week".tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  ...week,

                  const SizedBox(height: 20),
                ],

                // OLDER
                if (older.isNotEmpty)
                  Builder(
                    builder: (context) {
                      final Map<String, List<Widget>>
                      grouped = {};

                      for (var doc in docs) {
                        final data = doc.data()
                        as Map<String, dynamic>;

                        final ts = data['timestamp'];

                        DateTime? date;

                        if (ts is Timestamp) {
                          date = ts.toDate();
                        } else if (ts is int) {
                          date =
                              DateTime.fromMillisecondsSinceEpoch(ts);
                        }

                        if (date == null) continue;

                        String monthKey =
                            "${date.year}-${date.month.toString().padLeft(2, '0')}";

                        grouped.putIfAbsent(
                          monthKey,
                              () => [],
                        );

                        grouped[monthKey]!
                            .add(item(data));
                      }

                      return Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            "older".tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          ...grouped.entries.map((entry) {
                            return Theme(
                              data: Theme.of(context)
                                  .copyWith(
                                dividerColor:
                                Colors.transparent,
                              ),
                              child: ExpansionTile(
                                iconColor: Colors.white,
                                collapsedIconColor:
                                Colors.white,
                                title: Text(
                                  entry.key,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight:
                                    FontWeight.bold,
                                  ),
                                ),
                                children: entry.value,
                              ),
                            );
                          }).toList(),
                        ],
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}