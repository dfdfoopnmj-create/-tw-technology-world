import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }
  runApp(const TwApp());
}

class TwApp extends StatelessWidget {
  const TwApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'TW Technology World',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFC99A43)),
      scaffoldBackgroundColor: const Color(0xFFF7F4EE),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF171717), foregroundColor: Colors.white),
      fontFamily: 'Arial',
    ),
    home: const Directionality(textDirection: TextDirection.rtl, child: StoreShell()),
  );
}

class Product {
  final String id, name, category, description;
  final int price;
  final String image;
  const Product(this.id, this.name, this.category, this.description, this.price, this.image);
}

const demoProducts = <Product>[
  Product('p1', 'هاتف ذكي', 'هواتف', 'هاتف ذكي بمواصفات مميزة', 650000, 'https://images.unsplash.com/photo-1592899677977-9c10ca588bbd?w=700'),
  Product('p2', 'سماعات لاسلكية', 'إلكترونيات', 'صوت واضح واتصال لاسلكي', 85000, 'https://images.unsplash.com/photo-1505636383429-5f5c1e5b8f8d?w=700'),
  Product('p3', 'ساعة ذكية', 'إكسسوارات', 'ساعة ذكية للاستخدام اليومي', 120000, 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=700'),
  Product('p4', 'حقيبة أنيقة', 'أزياء', 'حقيبة عملية بتصميم أنيق', 55000, 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=700'),
  Product('p5', 'حذاء رياضي', 'أزياء', 'حذاء مريح للاستخدام اليومي', 90000, 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=700'),
  Product('p6', 'مصباح منزلي', 'المنزل', 'إضافة أنيقة للمنزل', 35000, 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=700'),
];

class StoreShell extends StatefulWidget {
  const StoreShell({super.key});
  @override
  State<StoreShell> createState() => _StoreShellState();
}

class _StoreShellState extends State<StoreShell> {
  int tab = 0;
  final Map<String, int> cart = {};
  String search = '';

  int get totalItems => cart.values.fold(0, (a, b) => a + b);
  int get totalPrice => demoProducts.fold(0, (sum, p) => sum + p.price * (cart[p.id] ?? 0));

  void add(Product p) => setState(() => cart[p.id] = (cart[p.id] ?? 0) + 1);
  void remove(Product p) => setState(() {
    final n = (cart[p.id] ?? 0) - 1;
    if (n <= 0) { cart.remove(p.id); } else { cart[p.id] = n; }
  });

  @override
  Widget build(BuildContext context) {
    final pages = [
      home(),
      catalog(),
      cartPage(),
      account(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('TW', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, color: Color(0xFFD6AA55))),
          Text('TECHNOLOGY WORLD', style: TextStyle(fontSize: 10, letterSpacing: 1.2)),
        ]),
        actions: [IconButton(onPressed: () => setState(() => tab = 2), icon: Badge(label: Text('$totalItems'), child: const Icon(Icons.shopping_bag_outlined)))],
      ),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.grid_view), label: 'الأقسام'),
          NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), label: 'السلة'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'حسابي'),
        ],
      ),
    );
  }

  Widget home() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      TextField(
        decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'ابحث عن منتج...', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)),
        onChanged: (v) => setState(() { search = v; tab = 1; }),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [Color(0xFF171717), Color(0xFF393024)])),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('تسوّق بكل سهولة', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('اكتشف منتجاتك المفضلة في TW', style: TextStyle(color: Color(0xFFE3C27D))),
          SizedBox(height: 12),
          Text('الدفع عند الاستلام • توصيل لجميع محافظات العراق', style: TextStyle(color: Colors.white70, fontSize: 12)),
        ]),
      ),
      const SizedBox(height: 20),
      sectionTitle('الأقسام'),
      Wrap(spacing: 8, runSpacing: 8, children: ['هواتف','إلكترونيات','أزياء','المنزل','إكسسوارات','الجمال'].map((c) => ActionChip(label: Text(c), onPressed: () => setState(() { search = c; tab = 1; }))).toList()),
      const SizedBox(height: 20),
      sectionTitle('منتجات مختارة'),
      productGrid(demoProducts.take(4).toList()),
    ],
  );

  Widget catalog() {
    final items = demoProducts.where((p) => search.isEmpty || p.name.contains(search) || p.category.contains(search)).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'ابحث في جميع المنتجات'), onChanged: (v) => setState(() => search = v)),
      const SizedBox(height: 14),
      sectionTitle('كل المنتجات'),
      productGrid(items),
    ]);
  }

  Widget productGrid(List<Product> items) => GridView.builder(
    shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .68, crossAxisSpacing: 12, mainAxisSpacing: 12),
    itemCount: items.length,
    itemBuilder: (_, i) {
      final p = items[i];
      return Card(clipBehavior: Clip.antiAlias, elevation: 1, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: Image.network(p.image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, size: 50))),
        Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(p.category, style: const TextStyle(color: Colors.black54, fontSize: 11)),
          const SizedBox(height: 4),
          Text('${p.price} د.ع', style: const TextStyle(color: Color(0xFF9A6B1F), fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          FilledButton(onPressed: () { add(p); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت الإضافة إلى السلة'))); }, child: const Text('أضف للسلة')),
        ])),
      ]));
    },
  );

  Widget cartPage() {
    final items = demoProducts.where((p) => (cart[p.id] ?? 0) > 0).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      sectionTitle('سلة المشتريات'),
      if (items.isEmpty) const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('السلة فارغة حالياً'))),
      ...items.map((p) => Card(child: ListTile(
        title: Text(p.name), subtitle: Text('${p.price} د.ع × ${cart[p.id]}'),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(onPressed: () => remove(p), icon: const Icon(Icons.remove_circle_outline)),
          Text('${cart[p.id]}'),
          IconButton(onPressed: () => add(p), icon: const Icon(Icons.add_circle_outline)),
        ]),
      ))),
      if (items.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text('المجموع: $totalPrice د.ع', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        FilledButton(onPressed: checkout, child: const Text('إتمام الطلب - الدفع عند الاستلام')),
      ],
    ]);
  }

  Future<void> checkout() async {
    final name = TextEditingController(), phone = TextEditingController(), address = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('معلومات التوصيل'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم الكامل')),
        TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف')),
        TextField(controller: address, maxLines: 2, decoration: const InputDecoration(labelText: 'المحافظة والمنطقة والعنوان')),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('تأكيد'))],
    ));
    if (ok != true) return;
    if (name.text.trim().isEmpty || phone.text.trim().isEmpty || address.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى إكمال معلومات التوصيل')));
      return;
    }
    if (supabaseUrl.isNotEmpty) {
      try {
        final db = Supabase.instance.client;
        final order = await db.from('orders').insert({
          'customer_name': name.text.trim(), 'phone': phone.text.trim(),
          'address': address.text.trim(), 'total_iqd': totalPrice,
          'payment_method': 'cash_on_delivery', 'status': 'new'
        }).select().single();
        await db.from('order_items').insert(itemsForOrder(order['id']));
      } catch (_) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر إرسال الطلب إلى الخادم. تحقق من إعداد قاعدة البيانات.')));
        return;
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('هذه نسخة تجريبية: اربط قاعدة البيانات قبل استقبال طلبات حقيقية.')));
      return;
    }
    setState(() => cart.clear());
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم استلام طلبك بنجاح!')));
  }

  List<Map<String, dynamic>> itemsForOrder(String orderId) => demoProducts.where((p) => (cart[p.id] ?? 0) > 0).map((p) => {
    'order_id': orderId, 'product_id': p.id, 'product_name': p.name,
    'quantity': cart[p.id], 'unit_price_iqd': p.price,
  }).toList();

  Widget account() => ListView(padding: const EdgeInsets.all(16), children: [
    sectionTitle('حسابي'),
    const Card(child: ListTile(leading: Icon(Icons.person_outline), title: Text('حساب الزبون'), subtitle: Text('تسجيل الدخول وإنشاء الحساب سيتم تفعيله في مرحلة الربط'))),
    const Card(child: ListTile(leading: Icon(Icons.local_shipping_outlined), title: Text('طلباتي'), subtitle: Text('متابعة حالة الطلبات'))),
    const Card(child: ListTile(leading: Icon(Icons.support_agent), title: Text('خدمة العملاء'), subtitle: Text('أضف رقم الدعم الخاص بالمتجر قبل النشر'))),
  ]);

  Widget sectionTitle(String s) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(s, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)));
}
