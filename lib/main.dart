import 'package:flutter/material.dart';

void main() {
  runApp(const CuriePosApp());
}

class CuriePosApp extends StatelessWidget {
  const CuriePosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Curie POS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B5E34),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F6F2),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
        ),
      ),
      home: const PosShell(),
    );
  }
}

enum UserRole { superAdmin, branchManager, cashier, inventoryManager }

enum PaymentMethod { cash, bankTransfer, mobileWallet, card, cheque }

class Branch {
  const Branch({required this.code, required this.name, required this.location});
  final String code;
  final String name;
  final String location;
}

class Product {
  Product({
    required this.name,
    required this.sku,
    required this.category,
    required this.price,
    required this.stock,
    required this.metal,
    required this.purity,
    required this.serialized,
  });

  final String name;
  final String sku;
  final String category;
  final int price;
  int stock;
  final String metal;
  final String purity;
  final bool serialized;
}

class CartLine {
  CartLine(this.product);
  final Product product;
  int quantity = 1;
  int get total => product.price * quantity;
}

class PosShell extends StatefulWidget {
  const PosShell({super.key});

  @override
  State<PosShell> createState() => _PosShellState();
}

class _PosShellState extends State<PosShell> {
  final _searchController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _branches = const [
    Branch(code: 'YGN', name: 'Yangon Branch', location: 'Bogyoke Aung San Road'),
    Branch(code: 'MDY', name: 'Mandalay Branch', location: '78th Street'),
    Branch(code: 'BGO', name: 'Bago Branch', location: 'Main Road'),
  ];
  late final List<Product> _products;
  final List<CartLine> _cart = [];
  int _selectedIndex = 0;
  int _selectedBranch = 0;
  UserRole _role = UserRole.cashier;
  bool _isDark = false;

  @override
  void initState() {
    super.initState();
    _products = [
      Product(name: 'Classic Gold Ring', sku: 'RNG-24-001', category: 'Rings', price: 850000, stock: 8, metal: 'Gold', purity: '24K', serialized: true),
      Product(name: 'Diamond Necklace', sku: 'NCK-DIA-002', category: 'Necklaces', price: 2400000, stock: 3, metal: 'Gold', purity: '18K', serialized: true),
      Product(name: 'Sapphire Earrings', sku: 'EAR-SAP-003', category: 'Earrings', price: 620000, stock: 12, metal: 'Gold', purity: '18K', serialized: false),
      Product(name: 'Silver Cuff Bracelet', sku: 'BRC-SLV-004', category: 'Bracelets', price: 185000, stock: 2, metal: 'Silver', purity: '925', serialized: false),
      Product(name: 'Ruby Pendant', sku: 'PEN-RBY-005', category: 'Pendants', price: 1250000, stock: 5, metal: 'Gold', purity: '22K', serialized: true),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  int get _subtotal => _cart.fold(0, (sum, line) => sum + line.total);
  String get _branchName => _branches[_selectedBranch].name;

  String _money(int amount) => '${amount.toString().replaceAllMapped(RegExp(r'(?<=\d)(?=(\d{3})+(?!\d))'), (m) => ',')} Ks';

  void _addProduct(Product product) {
    if (product.stock == 0) {
      _showMessage('This product is out of stock');
      return;
    }
    setState(() {
      final existing = _cart.where((line) => line.product == product).firstOrNull;
      if (existing == null) {
        _cart.add(CartLine(product));
      } else if (existing.quantity < product.stock) {
        existing.quantity++;
      }
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  List<Product> get _filteredProducts {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _products;
    return _products.where((p) => p.name.toLowerCase().contains(query) || p.sku.toLowerCase().contains(query)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: _isDark ? ThemeData.dark(useMaterial3: true) : theme,
      child: Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              _buildSidebar(context),
              Expanded(child: _selectedIndex == 0 ? _buildDashboard(context) : _buildModulePage(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebar(BuildContext context) {
    final items = [
      (Icons.space_dashboard_rounded, 'Dashboard'),
      (Icons.point_of_sale_rounded, 'Point of Sale'),
      (Icons.inventory_2_rounded, 'Inventory'),
      (Icons.receipt_long_rounded, 'Transactions'),
      (Icons.bar_chart_rounded, 'Reports'),
      (Icons.people_alt_rounded, 'Customers'),
    ];
    return NavigationRail(
      extended: MediaQuery.sizeOf(context).width > 1000,
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) => setState(() => _selectedIndex = index),
      backgroundColor: const Color(0xFF2B211B),
      unselectedIconTheme: const IconThemeData(color: Color(0xFFB9A99D)),
      selectedIconTheme: const IconThemeData(color: Color(0xFFF8D9A9)),
      unselectedLabelTextStyle: const TextStyle(color: Color(0xFFB9A99D)),
      selectedLabelTextStyle: const TextStyle(color: Color(0xFFF8D9A9), fontWeight: FontWeight.bold),
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(children: [
          CircleAvatar(backgroundColor: const Color(0xFFD5A15E), child: const Icon(Icons.diamond, color: Color(0xFF2B211B))),
          if (MediaQuery.sizeOf(context).width > 1000) ...[
            const SizedBox(height: 10),
            const Text('CURIE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2)),
            const Text('JEWELRY POS', style: TextStyle(color: Color(0xFFD5A15E), fontSize: 9, letterSpacing: 1)),
          ],
        ]),
      ),
      destinations: [for (final item in items) NavigationRailDestination(icon: Icon(item.$1), label: Text(item.$2))],
      trailing: Expanded(child: Align(alignment: Alignment.bottomCenter, child: IconButton(onPressed: () => setState(() => _isDark = !_isDark), icon: Icon(_isDark ? Icons.light_mode : Icons.dark_mode, color: Colors.white70)))),
    );
  }

  Widget _buildDashboard(BuildContext context) {
    return Column(children: [
      _buildTopBar('Good morning, Aung Aung', 'Here is what is happening at $_branchName today'),
      Expanded(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(28, 8, 28, 28), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _buildStats(),
        const SizedBox(height: 28),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 3, child: _buildSalesOverview()),
          const SizedBox(width: 20),
          Expanded(flex: 2, child: _buildLowStock()),
        ]),
        const SizedBox(height: 20),
        _buildRecentTransactions(),
      ]))),
    ]);
  }

  Widget _buildTopBar(String title, String subtitle) {
    return Padding(padding: const EdgeInsets.fromLTRB(28, 24, 28, 18), child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text(subtitle, style: TextStyle(color: Colors.grey.shade600))])),
      DropdownButton<Branch>(value: _branches[_selectedBranch], onChanged: (branch) => setState(() => _selectedBranch = _branches.indexOf(branch!), items: [for (final branch in _branches) DropdownMenuItem(value: branch, child: Text('${branch.code} · ${branch.name}'))]),
      const SizedBox(width: 18),
      const CircleAvatar(backgroundColor: Color(0xFFE8D8C8), child: Text('AA', style: TextStyle(color: Color(0xFF6C4528), fontWeight: FontWeight.bold))),
    ]));
  }

  Widget _buildStats() {
    final stats = [('Today\'s sales', '12,480,000 Ks', '+12.5%', Icons.payments_outlined, const Color(0xFFE8F4E8)), ('Cash received', '7,250,000 Ks', '+8.2%', Icons.account_balance_wallet_outlined, const Color(0xFFFFF0D7)), ('Bank transfers', '5,230,000 Ks', '+18.4%', Icons.account_balance_outlined, const Color(0xFFE8EFF9)), ('Pending payments', '3', 'Needs review', Icons.pending_actions, const Color(0xFFFCE8E8))];
    return GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 4, crossAxisSpacing: 16, childAspectRatio: 1.85, children: [for (final stat in stats) Card(elevation: 0, child: Padding(padding: const EdgeInsets.all(18), child: Row(children: [CircleAvatar(backgroundColor: stat.$5, foregroundColor: const Color(0xFF704A2C), child: Icon(stat.$4)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(stat.$1, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)), const SizedBox(height: 5), Text(stat.$2, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)), const SizedBox(height: 4), Text(stat.$3, style: TextStyle(color: stat.$3 == 'Needs review' ? Colors.red : Colors.green, fontSize: 11, fontWeight: FontWeight.w600))]))]))]);
  }

  Widget _sectionTitle(String title, {String? action}) => Row(children: [Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), const Spacer(), if (action != null) TextButton(onPressed: () {}, child: Text(action))]);

  Widget _buildSalesOverview() => Card(elevation: 0, child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_sectionTitle('Sales overview', action: 'This week'), const SizedBox(height: 20), SizedBox(height: 190, child: CustomPaint(painter: SalesChartPainter(Theme.of(context).colorScheme.primary), child: const SizedBox.expand()))])));

  Widget _buildLowStock() => Card(elevation: 0, child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_sectionTitle('Low stock products', action: 'View all'), const SizedBox(height: 12), for (final product in _products.where((p) => p.stock <= 3)) ListTile(contentPadding: EdgeInsets.zero, leading: CircleAvatar(backgroundColor: const Color(0xFFF1E7DD), child: Icon(Icons.diamond_outlined, color: Colors.brown.shade400)), title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis), subtitle: Text(product.sku), trailing: Text('${product.stock} left', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)))])));

  Widget _buildRecentTransactions() => Card(elevation: 0, child: Padding(padding: const EdgeInsets.all(20), child: Column(children: [_sectionTitle('Recent transactions', action: 'View all'), const SizedBox(height: 8), for (final row in [('INV-YGN-000421', 'Aye Aye · 2 items', '3,250,000 Ks', 'PAID'), ('INV-YGN-000420', 'Ko Min · 1 item', '850,000 Ks', 'PAID'), ('INV-YGN-000419', 'Su Su · 3 items', '1,805,000 Ks', 'PENDING')]) ListTile(contentPadding: EdgeInsets.zero, leading: const CircleAvatar(backgroundColor: Color(0xFFF1E7DD), child: Icon(Icons.receipt_long, color: Color(0xFF8B5E34))), title: Text(row.$1, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Text(row.$2), trailing: Row(mainAxisSize: MainAxisSize.min, children: [Text(row.$3, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(width: 18), Chip(label: Text(row.$4), backgroundColor: row.$4 == 'PAID' ? const Color(0xFFE4F3E8) : const Color(0xFFFFF0D7), labelStyle: TextStyle(fontSize: 10, color: row.$4 == 'PAID' ? Colors.green.shade800 : Colors.orange.shade800))]))])));

  Widget _buildModulePage(BuildContext context) {
    if (_selectedIndex == 1) return _buildPosPage();
    final names = ['Dashboard', 'Point of Sale', 'Inventory', 'Transactions', 'Reports', 'Customers'];
    return Column(children: [_buildTopBar(names[_selectedIndex], 'Manage your jewelry business from one place'), Expanded(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon([Icons.space_dashboard, Icons.point_of_sale, Icons.inventory_2, Icons.receipt_long, Icons.bar_chart, Icons.people_alt][_selectedIndex], size: 64, color: Theme.of(context).colorScheme.primary), const SizedBox(height: 16), Text('${names[_selectedIndex]} module', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), const SizedBox(height: 8), const Text('This module is ready for the next release.', style: TextStyle(color: Colors.grey))]))) ]);
  }

  Widget _buildPosPage() => Column(children: [_buildTopBar('Point of Sale', 'Scan products, manage the cart, and complete a sale'), Expanded(child: Row(children: [_buildProductPanel(), _buildCartPanel()]))]);

  Widget _buildProductPanel() => Expanded(flex: 3, child: Padding(padding: const EdgeInsets.fromLTRB(28, 0, 14, 28), child: Column(children: [TextField(controller: _searchController, onChanged: (_) => setState(() {}), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search by product name or SKU')), const SizedBox(height: 12), Expanded(child: GridView.extent(maxCrossAxisExtent: 230, crossAxisSpacing: 12, mainAxisSpacing: 12, children: [for (final product in _filteredProducts) _productCard(product)]))])));

  Widget _productCard(Product product) => Card(elevation: 0, clipBehavior: Clip.antiAlias, child: InkWell(onTap: () => _addProduct(product), child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: Container(width: double.infinity, decoration: BoxDecoration(color: const Color(0xFFF0E7DD), borderRadius: BorderRadius.circular(10)), child: Icon(Icons.diamond, size: 48, color: Colors.brown.shade300))), const SizedBox(height: 10), Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)), Text('${product.purity} · ${product.metal}', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)), const SizedBox(height: 5), Row(children: [Expanded(child: Text(_money(product.price), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF8B5E34)))), Text('${product.stock} in stock', style: TextStyle(fontSize: 10, color: product.stock <= 3 ? Colors.red : Colors.grey))])])));

  Widget _buildCartPanel() => Container(width: 390, margin: const EdgeInsets.fromLTRB(14, 0, 28, 28), padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [const Text('Current sale', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)), const Spacer(), IconButton(onPressed: () => setState(() => _cart.clear()), icon: const Icon(Icons.delete_outline))]), Text('Invoice: ${_branches[_selectedBranch].code}-20260921-${(_cart.length + 1).toString().padLeft(6, '0')}', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)), const Divider(height: 28), Expanded(child: _cart.isEmpty ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.shopping_bag_outlined, size: 48, color: Colors.grey), SizedBox(height: 12), Text('Your cart is empty'), SizedBox(height: 4), Text('Scan or select a product to begin', style: TextStyle(color: Colors.grey))])) : ListView(children: [for (final line in _cart) _cartLine(line)])), const Divider(height: 24), _totalRow('Subtotal', _money(_subtotal)), _totalRow('Discount', _money(0)), _totalRow('Total', _money(_subtotal), bold: true), const SizedBox(height: 16), SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: _cart.isEmpty ? null : _openPaymentDialog, icon: const Icon(Icons.payments_outlined), label: const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Text('Complete sale'))))]));

  Widget _cartLine(CartLine line) => ListTile(contentPadding: EdgeInsets.zero, title: Text(line.product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Text('${_money(line.product.price)} · ${line.product.sku}'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(onPressed: () => setState(() { if (line.quantity > 1) line.quantity--; }), icon: const Icon(Icons.remove_circle_outline, size: 20)), Text('${line.quantity}'), IconButton(onPressed: () => _addProduct(line.product), icon: const Icon(Icons.add_circle_outline, size: 20))]));
  Widget _totalRow(String label, String value, {bool bold = false}) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)), const Spacer(), Text(value, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, fontSize: bold ? 18 : 14))]));

  Future<void> _openPaymentDialog() async {
    PaymentMethod method = PaymentMethod.cash;
    final reference = TextEditingController();
    final amount = TextEditingController(text: _subtotal.toString());
    final completed = await showDialog<bool>(context: context, builder: (context) => StatefulBuilder(builder: (context, setDialogState) => AlertDialog(title: const Text('Receive payment'), content: SizedBox(width: 420, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Total due', style: TextStyle(color: Colors.grey.shade600)), Text(_money(_subtotal), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)), const SizedBox(height: 18), DropdownButtonFormField<PaymentMethod>(value: method, decoration: const InputDecoration(labelText: 'Payment method'), items: [for (final item in PaymentMethod.values) DropdownMenuItem(value: item, child: Text(_paymentName(item)))], onChanged: (value) => setDialogState(() => method = value!)), const SizedBox(height: 12), TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (MMK)', prefixText: 'Ks ')), const SizedBox(height: 12), TextField(controller: reference, decoration: const InputDecoration(labelText: 'Reference number (optional)'))])), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirm payment'))]));
    reference.dispose();
    amount.dispose();
    if (completed == true && mounted) {
      setState(() {
        for (final line in _cart) line.product.stock -= line.quantity;
        _cart.clear();
      });
      _showMessage('Payment approved and sale completed successfully');
    }
  }

  String _paymentName(PaymentMethod method) => switch (method) { PaymentMethod.cash => 'Cash', PaymentMethod.bankTransfer => 'Bank transfer', PaymentMethod.mobileWallet => 'Mobile wallet', PaymentMethod.card => 'Card terminal', PaymentMethod.cheque => 'Cheque' };
}

class SalesChartPainter extends CustomPainter {
  SalesChartPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = Colors.grey.shade200..strokeWidth = 1;
    for (var i = 1; i < 5; i++) canvas.drawLine(Offset(0, size.height * i / 5), Offset(size.width, size.height * i / 5), grid);
    final line = Paint()..color = color..strokeWidth = 3..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final fill = Paint()..color = color.withOpacity(.1)..style = PaintingStyle.fill;
    final points = [Offset(0, size.height * .78), Offset(size.width * .16, size.height * .6), Offset(size.width * .32, size.height * .67), Offset(size.width * .48, size.height * .3), Offset(size.width * .64, size.height * .48), Offset(size.width * .8, size.height * .2), Offset(size.width, size.height * .35)];
    final path = Path()..moveTo(points.first.dx, size.height)..lineTo(points.first.dx, points.first.dy);
    final chart = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) chart.lineTo(point.dx, point.dy);
    path.addPath(chart, Offset.zero); path.lineTo(size.width, size.height); path.close(); canvas.drawPath(path, fill); canvas.drawPath(chart, line);
    final dot = Paint()..color = color;
    for (final point in points) canvas.drawCircle(point, 4, dot);
  }
  @override
  bool shouldRepaint(covariant SalesChartPainter oldDelegate) => oldDelegate.color != color;
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
