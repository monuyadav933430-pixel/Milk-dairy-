import 'package:flutter/material.dart';

const adminEmail = 'monuyadav933430@gmail.com';

class DairyOrder {
  DairyOrder({
    required this.id,
    required this.customer,
    required this.phone,
    required this.address,
    required this.items,
    required this.amount,
    this.status = 'नया',
    this.payment = 'भुगतान बाकी',
  });

  final String id;
  final String customer;
  final String phone;
  final String address;
  final String items;
  final int amount;
  String status;
  String payment;
}

class AdminPanelPage extends StatefulWidget {
  const AdminPanelPage({super.key});

  @override
  State<AdminPanelPage> createState() => _AdminPanelPageState();
}

class _AdminPanelPageState extends State<AdminPanelPage> {
  int _tab = 0;
  int cowRate = 60;
  int buffaloRate = 70;

  // Demo records only. Replace with Firestore stream before real use.
  final List<DairyOrder> orders = [
    DairyOrder(
      id: 'MD-1001',
      customer: 'राहुल कुमार',
      phone: '98XXXXXXXX',
      address: 'बसुआचक, रेलवे फाटक के पास',
      items: 'गाय 1 लीटर, भैंस 0.5 लीटर',
      amount: 95,
    ),
    DairyOrder(
      id: 'MD-1002',
      customer: 'सीमा देवी',
      phone: '97XXXXXXXX',
      address: 'मुख्य बाजार',
      items: 'गाय 2 लीटर',
      amount: 120,
      status: 'स्वीकार किया',
      payment: 'ऑनलाइन',
    ),
  ];

  int get todayTotal => orders.fold(0, (sum, o) => sum + o.amount);
  int get pendingCount => orders.where((o) => o.status == 'नया').length;

  void _changeStatus(DairyOrder order, String status) {
    setState(() => order.status = status);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${order.id}: $status')),
    );
  }

  void _editRates() {
    final cow = TextEditingController(text: '$cowRate');
    final buffalo = TextEditingController(text: '$buffaloRate');
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('दूध के रेट बदलें'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: cow,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'गाय का दूध (₹/लीटर)',
              ),
            ),
            TextField(
              controller: buffalo,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'भैंस का दूध (₹/लीटर)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('रद्द करें'),
          ),
          FilledButton(
            onPressed: () {
              final c = int.tryParse(cow.text);
              final b = int.tryParse(buffalo.text);
              if (c == null || b == null || c <= 0 || b <= 0) return;
              setState(() {
                cowRate = c;
                buffaloRate = b;
              });
              Navigator.pop(context);
            },
            child: const Text('सेव करें'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_dashboard(), _ordersPage(), _customersPage(), _settingsPage()];
    return Scaffold(
      appBar: AppBar(
        title: const Text('मिल्क डेयरी • Admin'),
        backgroundColor: const Color(0xFF145C3A),
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF145C3A)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.local_drink, color: Colors.white, size: 38),
                  SizedBox(height: 8),
                  Text('मिल्क डेयरी', style: TextStyle(color: Colors.white, fontSize: 20)),
                  Text(adminEmail, style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            _drawerItem(Icons.dashboard, 'डैशबोर्ड', 0),
            _drawerItem(Icons.receipt_long, 'ऑर्डर', 1),
            _drawerItem(Icons.people, 'ग्राहक', 2),
            _drawerItem(Icons.settings, 'सेटिंग और रेट', 3),
          ],
        ),
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'होम'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'ऑर्डर'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'ग्राहक'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'सेटिंग'),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, int index) => ListTile(
        leading: Icon(icon),
        title: Text(title),
        selected: _tab == index,
        onTap: () {
          setState(() => _tab = index);
          Navigator.pop(context);
        },
      );

  Widget _dashboard() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('नमस्ते, एडमिन 👋',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('आज की डेयरी रिपोर्ट'),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _statCard('कुल ऑर्डर', '${orders.length}', Icons.shopping_bag, Colors.blue),
              _statCard('नए ऑर्डर', '$pendingCount', Icons.notifications_active, Colors.orange),
              _statCard('कुल बिक्री*', '₹$todayTotal', Icons.currency_rupee, Colors.green),
              _statCard('ग्राहक', '${orders.map((o) => o.phone).toSet().length}', Icons.people, Colors.purple),
            ],
          ),
          const SizedBox(height: 18),
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.local_drink)),
              title: const Text('आज के दूध के रेट'),
              subtitle: Text('गाय ₹$cowRate/लीटर • भैंस ₹$buffaloRate/लीटर'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _editRates,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('हाल के ऑर्डर', style: Theme.of(context).textTheme.titleLarge),
              TextButton(onPressed: () => setState(() => _tab = 1), child: const Text('सभी देखें')),
            ],
          ),
          ...orders.take(3).map(_orderTile),
          const SizedBox(height: 12),
          const Text(
            '*यह डेमो डेटा है। वास्तविक बिक्री/ऑर्डर तभी दिखेंगे जब Firebase डेटाबेस जोड़ा जाएगा।',
            style: TextStyle(color: Colors.deepOrange, fontSize: 12),
          ),
        ],
      );

  Widget _statCard(String label, String value, IconData icon, Color color) => SizedBox(
        width: (MediaQuery.of(context).size.width - 42) / 2,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, color: color),
              const SizedBox(height: 10),
              Text(value, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
              Text(label, style: const TextStyle(color: Colors.black54)),
            ]),
          ),
        ),
      );

  Widget _ordersPage() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('ऑर्डर प्रबंधन', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          if (orders.isEmpty) const Center(child: Text('अभी कोई ऑर्डर नहीं है')),
          ...orders.map(_orderTile),
        ],
      );

  Widget _orderTile(DairyOrder order) => Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('${order.id} • ${order.customer}', style: const TextStyle(fontWeight: FontWeight.bold))),
              Chip(label: Text(order.status)),
            ]),
            Text('${order.items}  |  ₹${order.amount}'),
            Text('मोबाइल: ${order.phone}'),
            Text('पता: ${order.address}'),
            Text('पेमेंट: ${order.payment}'),
            const SizedBox(height: 8),
            Wrap(spacing: 6, children: [
              OutlinedButton(
                onPressed: order.status == 'नया' ? () => _changeStatus(order, 'स्वीकार किया') : null,
                child: const Text('स्वीकार करें'),
              ),
              OutlinedButton(
                onPressed: order.status == 'नया' ? () => _changeStatus(order, 'रद्द किया') : null,
                child: const Text('रद्द करें'),
              ),
              FilledButton.tonal(
                onPressed: order.status == 'स्वीकार किया' ? () => _changeStatus(order, 'डिलीवर हुआ') : null,
                child: const Text('डिलीवर'),
              ),
            ]),
          ]),
        ),
      );

  Widget _customersPage() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('ग्राहक', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          ...orders.map((o) => Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(o.customer),
                  subtitle: Text('${o.phone}\n${o.address}'),
                  isThreeLine: true,
                ),
              )),
          const Text('ग्राहकों की वास्तविक सूची Firebase जोड़ने के बाद अपने-आप आएगी.',
              style: TextStyle(color: Colors.deepOrange, fontSize: 12)),
        ],
      );

  Widget _settingsPage() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('सेटिंग', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.currency_rupee, color: Color(0xFF145C3A)),
              title: const Text('दूध के रेट'),
              subtitle: Text('गाय ₹$cowRate/लीटर • भैंस ₹$buffaloRate/लीटर'),
              trailing: const Icon(Icons.edit),
              onTap: _editRates,
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.email_outlined),
              title: Text('Admin ईमेल'),
              subtitle: Text(adminEmail),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.security),
              title: Text('सुरक्षा'),
              subtitle: Text('लाइव उपयोग से पहले Firebase Authentication और Firestore Rules जोड़ना जरूरी है।'),
            ),
          ),
        ],
      );
}
