import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final TextEditingController _searchController = TextEditingController();
  String _searchText = "";

  // --- FEATURE 1: ADD NEW FOOD FUNCTION ---
  void _showAddDialog() {

    TextEditingController nameController = TextEditingController();
    TextEditingController priceController = TextEditingController();
    TextEditingController calController = TextEditingController();
    TextEditingController catController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add New Food Item"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Food Name")),
            TextField(controller: priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Price (Rs.)")),
            TextField(controller: calController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Calories")),
            TextField(controller: catController, decoration: const InputDecoration(labelText: "Category (e.g. Fruit)")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('foods').add({
                'name': nameController.text,
                'price': int.parse(priceController.text),
                'calories': int.parse(calController.text),
                'category': catController.text,
              });
              Navigator.pop(context);
            },
            child: const Text("Add Item"),
          ),
        ],
      ),
    );
  }

  void uploadDailyTipsToFirebase() async {
    final List<Map<String, String>> tipsPool = [
      {'en': 'Drink 2 glasses of warm water after waking up.', 'ur': 'صبح بیدار ہوتے ہی 2 گلاس نیم گرم پانی پییں۔'},
      {'en': 'Never miss breakfast; it is the most important meal.', 'ur': 'ناشتہ کبھی نہ چھوڑیں، یہ دن کا سب سے اہم کھانا ہے۔'},
      {'en': 'Minimize the use of sugar and sweets.', 'ur': 'چینی اور میٹھی چیزوں کا استعمال کم سے کم کریں۔'},
      {'en': 'Drink at least 8-10 glasses of water daily.', 'ur': 'دن میں کم از کم 8-10 گلاس پانی لازمی پییں۔'},
      {'en': 'Chew your food thoroughly for better digestion.', 'ur': 'بہتر ہاضمے کے لیے کھانا اچھی طرح چبا کر کھائیں۔'},
      {'en': 'Eat dinner at least 3 hours before going to bed.', 'ur': 'سونے سے کم از کم 3 گھنٹے پہلے رات کا کھانا کھا لیں۔'},
      {'en': 'Always include a fresh salad with your meals.', 'ur': 'اپنے کھانے کے ساتھ ہمیشہ تازہ سلاد شامل کریں۔'},
      {'en': 'Avoid junk food and sugary sodas.', 'ur': 'جنک فوڈ اور میٹھے مشروبات سے پرہیز کریں۔'},
      {'en': 'Eat at least one fruit every day.', 'ur': 'روزانہ کم از کم ایک پھل لازمی کھائیں۔'},
      {'en': 'Include protein (eggs, lentils, meat) in your diet.', 'ur': 'اپنی غذا میں پروٹین (انڈے، دالیں، گوشت) شامل کریں۔'},
      {'en': 'Use whole grain bread instead of white bread.', 'ur': 'سفید ڈبل روٹی کی جگہ چوکر والی روٹی استعمال کریں۔'},
      {'en': 'Reduce salt intake to avoid bloating.', 'ur': 'سوجن سے بچنے کے لیے نمک کا استعمال کم کریں۔'},
      {'en': 'Walk for 20-30 minutes daily.', 'ur': 'روزانہ 20 سے 30 منٹ تیز چلنے کی عادت ڈالیں۔'},
      {'en': 'Green tea can help boost your metabolism.', 'ur': 'سبز چائے میٹابولزم کو بہتر بنانے میں مدد دیتی ہے۔'},
      {'en': 'Eat nuts and seeds in moderation as snacks.', 'ur': 'سنیکس کے طور پر خشک میوہ جات کا مناسب استعمال کریں۔'},
      {'en': 'Prefer home-cooked meals over restaurant food.', 'ur': 'باہر کے کھانے کے بجائے گھر کے کھانے کو ترجیح دیں۔'},
      {'en': 'Avoid using mobile or TV while eating.', 'ur': 'کھانا کھاتے وقت موبائل یا ٹی وی کا استعمال نہ کریں۔'},
      {'en': 'Get 7-8 hours of sleep for better weight loss.', 'ur': 'بہتر وزن کم کرنے کے لیے 7-8 گھنٹے کی نیند لیں۔'},
      {'en': 'Stay away from processed and packed snacks.', 'ur': 'پراسیس شدہ اور پیک شدہ سنیکس سے دور رہیں۔'},
      {'en': 'Lemon water can help detox your body.', 'ur': 'لیموں پانی آپ کے جسم کو زہریلے مادوں سے پاک کرتا ہے۔'},
      {'en': 'Add more fiber-rich vegetables to your diet.', 'ur': 'اپنی غذا میں ریشے دار سبزیاں زیادہ شامل کریں۔'},
      {'en': 'Manage stress as it can cause weight gain.', 'ur': 'ذہنی تناؤ کو کنٹرول کریں کیونکہ یہ وزن بڑھاتا ہے۔'},
      {'en': 'Milk and yogurt are essential for bone health.', 'ur': 'دودھ اور دہی ہڈیوں کی صحت کے لیے ضروری ہیں۔'},
      {'en': 'Practice portion control for all your meals.', 'ur': 'اپنے تمام کھانوں میں پورشن کنٹرول کی مشق کریں۔'},
      {'en': 'Use olive oil or desi ghee in small amounts.', 'ur': 'زیتون کا تیل یا دیسی گھی کم مقدار میں استعمال کریں۔'},
      {'en': 'Avoid drinking water immediately after a meal.', 'ur': 'کھانے کے فوراً بعد پانی پینے سے پرہیز کریں۔'},
      {'en': 'Consistency is the key to a healthy lifestyle.', 'ur': 'صحت مند طرز زندگی کے لیے مستقل مزاجی ضروری ہے۔'},
      {'en': 'Start your meal with a bowl of soup or salad.', 'ur': 'اپنے کھانے کا آغاز سوپ یا سلاد سے کریں۔'},
      {'en': 'Listen to your body and eat only when hungry.', 'ur': 'اپنے جسم کی سنیں اور صرف بھوک لگنے پر کھائیں۔'},
      {'en': 'Small changes every day lead to big results.', 'ur': 'روزانہ کی چھوٹی تبدیلیاں بڑے نتائج کا باعث بنتی ہیں۔'},
    ];

    for (int i = 0; i < tipsPool.length; i++) {
      await FirebaseFirestore.instance.collection('daily_tips').doc(i.toString()).set({
        'en': tipsPool[i]['en'],
        'ur': tipsPool[i]['ur'],
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("DietBuddy Admin Panel", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF2C5364),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: SizedBox(
              width: 300,
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Search food item...",
                  fillColor: Colors.white,
                  filled: true,
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onChanged: (val) => setState(() => _searchText = val.toLowerCase()),
              ),
            ),
          )
        ],
      ),

      // --- FLOATING ACTION BUTTON TO ADD ---
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('foods').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          var docs = snapshot.data!.docs.where((d) =>
              d['name'].toString().toLowerCase().contains(_searchText)).toList();

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var food = docs[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                child: ListTile(
                  title: Text(food['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Calories: ${food['calories']} | Category: ${food['category']}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("Rs. ${food['price']}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 10),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showEditDialog(food),
                      ),
                      // --- FEATURE 2: DELETE OPTION ---
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await FirebaseFirestore.instance.collection('foods').doc(food.id).delete();
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showEditDialog(DocumentSnapshot doc) {
    TextEditingController priceController = TextEditingController(text: doc['price'].toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Edit Price for ${doc['name']}"),
        content: TextField(
          controller: priceController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: "New Price (Rs.)"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('foods').doc(doc.id).update({
                'price': int.parse(priceController.text),
              });
              Navigator.pop(context);
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }
}