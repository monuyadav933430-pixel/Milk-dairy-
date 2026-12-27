
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MilkDairyApp());
}

class MilkDairyApp extends StatelessWidget {
  const MilkDairyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'मिल्क डेयरी',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF16834C),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7FAF8),
      ),
      home: const OrderPage(),
    );
  }
}

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  double cowQty = 0;
  double buffaloQty = 0;

  String orderType = 'एक बार का ऑर्डर';

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  bool isSubmitting = false;

  int get total => (cowQty * 60 + buffaloQty * 70).round();

  double get totalLitres => cowQty + buffaloQty;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  void changeQty(bool cow, double delta) {
    setState(() {
      if (cow) {
        cowQty = (cowQty + delta).clamp(0, 50).toDouble();
      } else {
        buffaloQty = (buffaloQty + delta).clamp(0, 50).toDouble();
      }
    });
  }

  Future<void> submitOrder() async {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final address = addressController.text.trim();

    if (total <= 0 ||
        name.isEmpty ||
        !RegExp(r'^[0-9]{10}$').hasMatch(phone) ||
        address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('कृपया दूध की मात्रा और सही ग्राहक जानकारी भरें।'),
        ),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      // ग्राहक को Anonymous Authentication देना
      final credential =
          await FirebaseAuth.instance.signInAnonymously();

      final user = credential.user;

      if (user == null) {
        throw Exception('ग्राहक Authentication नहीं हुआ।');
      }

      // Firestore में वास्तविक ऑर्डर सेव करना
      final doc = await FirebaseFirestore.instance
          .collection('orders')
          .add({
        'customerId': user.uid,
        'customerName': name,
        'phone': phone,
        'address': address,
        'cowMilkLitres': cowQty,
        'buffaloMilkLitres': buffaloQty,
        'totalLitres': totalLitres,
        'cowMilkPrice': 60,
        'buffaloMilkPrice': 70,
        'totalAmount': total,
        'orderType': orderType,
        'status': 'pending',
        'paymentStatus': 'unpaid',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('ऑर्डर सफलतापूर्वक सेव हुआ'),
          content: Text(
            'आपका ऑर्डर Firebase में सेव हो गया है।\n\n'
            'ऑर्डर नंबर:\n${doc.id}\n\n'
            'कुल मात्रा: $totalLitres लीटर\n'
            'कुल राशि: ₹$total\n'
            'स्थिति: Pending\n'
            'भुगतान: अभी बाकी',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('ठीक है'),
            ),
          ],
        ),
      );

      if (!mounted) return;

      setState(() {
        cowQty = 0;
        buffaloQty = 0;
        nameController.clear();
        phoneController.clear();
        addressController.clear();
        orderType = 'एक बार का ऑर्डर';
      });
    } on FirebaseException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Firebase Error: ${e.message ?? e.code}'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ऑर्डर सेव नहीं हुआ: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  Widget quantityCard({
    required String title,
    required String subtitle,
    required int price,
    required double quantity,
    required bool isCow,
    required IconData icon,
  }) {
    return Card(
      elevation: 0,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: const Color(0xFFE8F5EE),
              child: Icon(
                icon,
                color: const Color(0xFF16834C),
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  Text(
                    '₹$price / लीटर',
                    style: const TextStyle(
                      color: Color(0xFF16834C),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => changeQty(isCow, -0.5),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text(
              '$quantity L',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            IconButton(
              onPressed: () => changeQty(isCow, 0.5),
              icon: const Icon(
                Icons.add_circle,
                color: Color(0xFF16834C),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '🥛 मिल्क डेयरी',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFE8F5EE),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5EE),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ताजा दूध, सीधे आपके घर',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text('मननपुर में दूध की होम डिलीवरी'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'अपना दूध चुनें',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          quantityCard(
            title: 'गाय का दूध',
            subtitle: 'ताजा दूध',
            price: 60,
            quantity: cowQty,
            isCow: true,
            icon: Icons.local_drink,
          ),
          quantityCard(
            title: 'भैंस का दूध',
            subtitle: 'ताजा दूध',
            price: 70,
            quantity: buffaloQty,
            isCow: false,
            icon: Icons.water_drop,
          ),
          const SizedBox(height: 12),
          const Text(
            'डिलीवरी का प्रकार',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          DropdownButtonFormField<String>(
            value: orderType,
            items: const [
              DropdownMenuItem(
                value: 'एक बार का ऑर्डर',
                child: Text('एक बार का ऑर्डर'),
              ),
              DropdownMenuItem(
                value: 'रोजाना दूध',
                child: Text('रोजाना दूध'),
              ),
            ],
            onChanged: (value) {
              setState(() => orderType = value ?? orderType);
            },
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'ग्राहक की जानकारी',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'पूरा नाम',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            decoration: const InputDecoration(
              labelText: 'मोबाइल नंबर',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: addressController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'पूरा पता, गांव/मोहल्ला',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: const Color(0xFFE8F5EE),
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('गाय का दूध'),
                      Text('₹${(cowQty * 60).round()}'),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('भैंस का दूध'),
                      Text('₹${(buffaloQty * 70).round()}'),
                    ],
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'कुल राशि',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        '₹$total',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                          color: Color(0xFF16834C),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: isSubmitting ? null : submitOrder,
            icon: isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_upload),
            label: Padding(
              padding: const EdgeInsets.all(13),
              child: Text(
                isSubmitting
                    ? 'ऑर्डर सेव हो रहा है...'
                    : 'ऑर्डर Firebase में सेव करें',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'ऑर्डर सेव होने के बाद भुगतान की पुष्टि अलग से होगी।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
