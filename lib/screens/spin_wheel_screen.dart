import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SpinWheelScreen extends StatefulWidget {
  const SpinWheelScreen({Key? key}) : super(key: key);

  @override
  State<SpinWheelScreen> createState() => _SpinWheelScreenState();
}

class _SpinWheelScreenState extends State<SpinWheelScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  double rotation = 0;
  bool isSpinning = false;
  double baseRotation = 0;
  double targetRotation = 0;

  // List of fruits for dynamic suggestion
  final List<Map<String, String>> fruitsList = [
    {"en": "🍎 Apple", "ur": "🍎 سیب"},
    {"en": "🍌 Banana", "ur": "🍌 کیلا"},
    {"en": "🍊 Orange", "ur": "🍊 مالٹا"},
    {"en": "🥭 Mango", "ur": "🥭 آم"},
  ];
  int fruitIndex = 0;

  final List<Map<String, String>> rewards = [
    {
      "en": "Fruit Suggestion",
      "ur": "پھل کی تجویز"
    },
    {
      "en": "Cheat Meal Allowed",
      "ur": "چیٹ میل کی اجازت"
    },
    {
      "en": "Hydration Boost",
      "ur": "ہائیڈریشن بوسٹ"
    },
    {
      "en": "10 Min Walk",
      "ur": "10 منٹ واک"
    },
    {
      "en": "Motivation For You",
      "ur": "آپ کے لیے حوصلہ افزائی"
    },
  ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    _controller.addListener(() {
      setState(() {
        rotation = baseRotation + (_animation.value * (targetRotation - baseRotation));
      });
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          isSpinning = false;
          baseRotation = rotation % (2 * pi);
        });
        _showResult();
      }
    });
  }

  void spinWheel() {
    if (isSpinning) return;

    final random = Random();

    // 🎯 1. Pehle decide karo ke kaunsa gift/index jitwana hai (0 se 4 tak random)
    int targetIndex = random.nextInt(rewards.length);

    // 🎯 2. Us target index ka exact center angle calculate karo
    // Har segment ka size (2 * pi / 5) hai. Top arrow (0 rad) par lane ke liye math reverse hoti hai
    double segmentSize = (2 * pi) / rewards.length;
    double targetAngle = (rewards.length - targetIndex) * segmentSize;

    // 🎯 3. Multi-spin effect (4 se 6 full circles) add karo aur target angle par perfectly lock kardo
    double additionalSpins = (4 + random.nextInt(3)) * 2 * pi;

    setState(() {
      isSpinning = true;
      // Ab wheel completely random line par nahi rukega, balkay exact center angle par freeze hoga
      targetRotation = baseRotation + additionalSpins + (targetAngle - (baseRotation % (2 * pi)));
    });

    _controller.reset();
    _controller.forward();
  }

  void _showResult() {
    double normalized = (rotation % (2 * pi));

    // Adding a tiny offset (0.01) to avoid rounding issues on strict boundaries
    int index = (((rewards.length - (normalized / (2 * pi) * rewards.length)) + 0.01) % rewards.length).floor();
    if (index < 0) index = 0;

    final isUrdu = Get.locale?.languageCode == "ur";
    final selected = rewards[index];

    String popupTitle = isUrdu ? selected["ur"]! : selected["en"]!;
    String popupBody = "";

    if (index == 0) {
      var currentFruit = fruitsList[fruitIndex];
      popupBody = isUrdu
          ? "یہ آپ کے لیے پھل کھانے کا وقت ہے! ہماری تجویز ہے کہ آپ آج ایک مزیدار ${currentFruit['ur']} کھائیں۔"
          : "This is your sign to eat a fruit! We suggest you have a fresh ${currentFruit['en']} today.";
      fruitIndex = (fruitIndex + 1) % fruitsList.length;
    }
    else if (index == 1) {
      popupBody = isUrdu
          ? "مبارک ہو! 🎉 آج آپ کو اپنی پسندیدہ چیٹ میل کھانے کی پوری اجازت ہے۔ اپنا پسندیدہ کھانا انجوائے کریں!"
          : "Congratulations! 🎉 You are officially allowed to have your favorite cheat meal today. Enjoy your cravings!";
    }
    else if (index == 2) {
      popupBody = isUrdu
          ? "اپنے جسم کا خیال رکھیں! برائے مہربانی ابھی جا کر ایک بڑا گلاس پانی پی لیں تاکہ آپ ہائیڈریٹڈ رہیں۔"
          : "Take care of your health! Please go grab a fresh glass of water right now to keep yourself properly hydrated.";
    }
    else if (index == 3) {
      popupBody = isUrdu
          ? "کام سے ایک چھوٹا سا بریک لیں! کھڑے ہو جائیں اور اپنے جسم کو سیدھا کرنے کے لیے بس 10 منٹ کی ایک ہلکی واک کریں۔"
          : "Take a quick break from your work! Stand up, stretch your legs, and give yourself a refreshing 10-minute walk.";
    }
    else if (index == 4) {
      popupBody = isUrdu
          ? "ایک گہرا سانس لیں! آپ بہت بہترین کام کر رہے ہیں اور آپ کی محنت رنگ لائے گی۔ آگے بڑھتے رہیں!"
          : "Take a deep breath! You are doing absolutely amazing and making great progress. Keep pushing forward!";
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1B2B34),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.stars, color: Colors.tealAccent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                popupTitle,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          ],
        ),
        content: Text(
          popupBody,
          style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              isUrdu ? "ٹھیک ہے" : "OK",
              style: const TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget buildWheel() {
    return Transform.rotate(
      angle: rotation,
      child: Container(
        width: 300,
        height: 300,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 15,
              spreadRadius: 2,
            )
          ],
          gradient: const SweepGradient(
            colors: [
              Color(0xFF1B5E57),
              Color(0xFF203A43),
              Color(0xFF2C5364),
              Color(0xFF134E5E),
              Color(0xFF1B5E57),
            ],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: List.generate(rewards.length, (index) {
            final angle = (2 * pi / rewards.length) * index;

            return Transform.rotate(
              angle: angle,
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 35, left: 15, right: 15),
                  child: SizedBox(
                    width: 100,
                    child: Text(
                      Get.locale?.languageCode == "ur"
                          ? rewards[index]["ur"]!
                          : rewards[index]["en"]!,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = Get.locale?.languageCode == "ur";

    return Scaffold(
      appBar: AppBar(
        title: Text(isUrdu ? "اسپن وہیل" : "Spin Wheel"),
        titleTextStyle: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold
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
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.topCenter,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 25),
                    child: buildWheel(),
                  ),
                  const Icon(
                    Icons.arrow_drop_down,
                    size: 65,
                    color: Colors.white,
                  ),
                ],
              ),

              const SizedBox(height: 50),

              ButtonTheme(
                child: ElevatedButton(
                  onPressed: isSpinning ? null : spinWheel,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E57),
                    disabledBackgroundColor: Colors.grey.withOpacity(0.2),
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 5,
                  ),
                  child: Text(
                    isSpinning
                        ? (isUrdu ? "گھوم رہا ہے..." : "Spinning...")
                        : (isUrdu ? "اسپن کریں" : "SPIN"),
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}