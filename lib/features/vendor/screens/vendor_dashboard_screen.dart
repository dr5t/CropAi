import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';
import 'package:cropai/core/widgets/animated_button.dart';
class ProductItem {
  String id;
  String name;
  String category;
  double price;
  int stock;
  String unit;
  String description;
  bool isAvailable;
  DateTime addedOn;

  ProductItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.unit,
    required this.description,
    this.isAvailable = true,
    DateTime? addedOn,
  }) : addedOn = addedOn ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'price': price,
        'stock': stock,
        'unit': unit,
        'description': description,
        'isAvailable': isAvailable,
        'addedOn': addedOn.toIso8601String(),
      };

  factory ProductItem.fromMap(Map<String, dynamic> m) => ProductItem(
        id: m['id'],
        name: m['name'],
        category: m['category'],
        price: (m['price'] as num).toDouble(),
        stock: m['stock'] as int,
        unit: m['unit'],
        description: m['description'],
        isAvailable: m['isAvailable'] ?? true,
        addedOn: DateTime.tryParse(m['addedOn'] ?? '') ?? DateTime.now(),
      );
}

class VendorDashboardScreen extends StatefulWidget {
  const VendorDashboardScreen({super.key});
  @override
  State<VendorDashboardScreen> createState() => _VendorDashboardScreenState();
}

class _VendorDashboardScreenState extends State<VendorDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  String _userRole = 'Vendor';
  String _userName = 'Vendor User';
  String _searchQuery = '';
  String _filterCategory = 'All';

  final List<ProductItem> _products = [];
  bool _isLoading = true;

  static const List<String> _vendorCategories = [
    'All', 'Seeds', 'Fertilizers', 'Pesticides', 'Equipment', 'Tools', 'Other'
  ];

  static const List<String> _govtCategories = [
    'All', 'Seeds (MSP)', 'Fertilizer Subsidy', 'Irrigation', 'Insurance', 'Loan Scheme', 'Equipment Grant'
  ];

  List<String> get _categories =>
      _userRole == 'Govt. Sales' ? _govtCategories : _vendorCategories;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    _userRole = prefs.getString('user_role') ?? 'Vendor';
    _userName = prefs.getString('user_name') ?? 'Vendor User';

    // Load products from shared prefs (JSON key-per-id list)
    final ids = prefs.getStringList('product_ids') ?? [];
    final loaded = <ProductItem>[];
    for (final id in ids) {
      final json = prefs.getString('product_$id');
      if (json != null) {
        try {
          loaded.add(ProductItem.fromMap(_parseSimpleMap(json)));
        } catch (_) {}
      }
    }

    if (loaded.isEmpty) {
      if (_userRole == 'Govt. Sales') {
        loaded.addAll([
          ProductItem(id: const Uuid().v4(), name: 'PM-KISAN Kharif Seeds', category: 'Seeds (MSP)', price: 450, stock: 200, unit: 'kg', description: 'Subsidized high-yield wheat seeds under PM-KISAN scheme'),
          ProductItem(id: const Uuid().v4(), name: 'Urea Subsidy', category: 'Fertilizer Subsidy', price: 266, stock: 500, unit: 'bag (50kg)', description: 'Government subsidized urea at MSP rate for registered farmers'),
          ProductItem(id: const Uuid().v4(), name: 'KCC Loan', category: 'Loan Scheme', price: 0, stock: 100, unit: 'applications', description: 'Kisan Credit Card loan up to ₹3L at 4% interest rate'),
        ]);
      } else {
        loaded.addAll([
          ProductItem(id: const Uuid().v4(), name: 'DRR Dhan-1 Rice Seeds', category: 'Seeds', price: 120, stock: 50, unit: 'kg', description: 'High-yield Kharif rice seed variety, drought-tolerant'),
          ProductItem(id: const Uuid().v4(), name: 'NPK 20:20:0 Fertilizer', category: 'Fertilizers', price: 1250, stock: 30, unit: 'bag (50kg)', description: 'Premium granular NPK fertilizer for all crops'),
          ProductItem(id: const Uuid().v4(), name: 'Sprayer Pump - 16L', category: 'Equipment', price: 2400, stock: 15, unit: 'piece', description: 'Battery-operated agricultural sprayer with 16L tank'),
        ]);
      }
      await _saveAll(loaded, prefs);
    }

    if (mounted) {
      setState(() {
        _products.clear();
        _products.addAll(loaded);
        _isLoading = false;
      });
    }
  }

  Future<void> _saveAll(List<ProductItem> products, [SharedPreferences? prefs]) async {
    prefs ??= await SharedPreferences.getInstance();
    final ids = products.map((p) => p.id).toList();
    await prefs.setStringList('product_ids', ids);
    for (final p in products) {
      await prefs.setString('product_${p.id}', jsonEncode(p.toMap()));
    }
  }
  Map<String, dynamic> _parseSimpleMap(String s) {
    return Map<String, dynamic>.from(jsonDecode(s) as Map);
  }

  List<ProductItem> get _filteredProducts {
    return _products.where((p) {
      final matchSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.description.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchCat = _filterCategory == 'All' || p.category == _filterCategory;
      return matchSearch && matchCat;
    }).toList();
  }

  void _showProductDialog({ProductItem? existing}) {
    final isEdit = existing != null;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final priceCtrl = TextEditingController(text: existing?.price.toString() ?? '');
    final stockCtrl = TextEditingController(text: existing?.stock.toString() ?? '');
    final unitCtrl = TextEditingController(text: existing?.unit ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    String selectedCategory = existing?.category ?? _categories[1];
    bool isAvailable = existing?.isAvailable ?? true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setInner) => AlertDialog(
          backgroundColor: const Color(0xFF1A1F2E),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.largeBR),
          title: Text(
            isEdit ? '✏️ Edit Product' : '➕ Register New Product',
            style: TextStyle(
                fontFamily: 'Poppins',
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w700,
                fontSize: 16),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dialogField(nameCtrl, 'Product Name', Icons.inventory_2_rounded),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  dropdownColor: const Color(0xFF1A1F2E),
                  decoration: InputDecoration(
                    labelText: 'Category',
                    labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12),
                    prefixIcon: const Icon(Icons.category_rounded, color: AppColors.accent, size: 18),
                    border: OutlineInputBorder(borderRadius: AppRadius.mediumBR, borderSide: BorderSide(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24))),
                    enabledBorder: OutlineInputBorder(borderRadius: AppRadius.mediumBR, borderSide: BorderSide(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24))),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Nunito', fontSize: 13),
                  items: _categories.skip(1).map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setInner(() => selectedCategory = v!),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _dialogField(priceCtrl, '₹ Price', Icons.currency_rupee_rounded, isNum: true)),
                    const SizedBox(width: 8),
                    Expanded(child: _dialogField(stockCtrl, 'Stock', Icons.inventory_rounded, isNum: true)),
                  ],
                ),
                const SizedBox(height: 10),
                _dialogField(unitCtrl, 'Unit (kg / piece / bag)', Icons.straighten_rounded),
                const SizedBox(height: 10),
                _dialogField(descCtrl, 'Description', Icons.description_rounded, maxLines: 3),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text('Available for Purchase', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontFamily: 'Nunito', fontSize: 13)),
                    const Spacer(),
                    Switch(
                      value: isAvailable,
                      onChanged: (v) => setInner(() => isAvailable = v),
                      activeThumbColor: AppColors.success,
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty) return;
                final product = ProductItem(
                  id: existing?.id ?? const Uuid().v4(),
                  name: nameCtrl.text.trim(),
                  category: selectedCategory,
                  price: double.tryParse(priceCtrl.text) ?? 0,
                  stock: int.tryParse(stockCtrl.text) ?? 0,
                  unit: unitCtrl.text.trim().isEmpty ? 'piece' : unitCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  isAvailable: isAvailable,
                  addedOn: existing?.addedOn ?? DateTime.now(),
                );
                setState(() {
                  if (isEdit) {
                    final idx = _products.indexWhere((p) => p.id == product.id);
                    if (idx != -1) _products[idx] = product;
                  } else {
                    _products.insert(0, product);
                  }
                });
                await _saveAll(_products);
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(isEdit ? '✅ Product updated' : '✅ Product registered'),
                    backgroundColor: AppColors.success,
                  ));
                }
              },
              icon: Icon(isEdit ? Icons.save_rounded : Icons.add_rounded, size: 16),
              label: Text(isEdit ? 'Update' : 'Register'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Theme.of(context).colorScheme.onSurface,
                textStyle: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dialogField(TextEditingController ctrl, String label, IconData icon,
      {bool isNum = false, int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      keyboardType: isNum ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Nunito', fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 18),
        border: OutlineInputBorder(borderRadius: AppRadius.mediumBR, borderSide: BorderSide(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24))),
        enabledBorder: OutlineInputBorder(borderRadius: AppRadius.mediumBR, borderSide: BorderSide(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24))),
        focusedBorder: OutlineInputBorder(borderRadius: AppRadius.mediumBR, borderSide: const BorderSide(color: AppColors.primary)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }

  Future<void> _deleteProduct(ProductItem p) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F2E),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.largeBR),
        title: Text('Delete Product?', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        content: Text('Remove "${p.name}" from your listings?', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontFamily: 'Nunito')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38)))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: Text('Delete', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Poppins')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('product_${p.id}');
      setState(() => _products.removeWhere((x) => x.id == p.id));
      await _saveAll(_products);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('🗑️ Product deleted'), backgroundColor: AppColors.danger),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGovt = _userRole == 'Govt. Sales';
    final accent = isGovt ? AppColors.accent : AppColors.primary;
    final icon = isGovt ? Icons.account_balance_rounded : Icons.storefront_rounded;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isGovt ? 'Govt. Sales Portal' : 'Vendor Marketplace'),
              Text(_userName, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontFamily: 'Nunito')),
            ],
          ),
          leading: BackButton(onPressed: () => context.go('/home')),
          actions: [
            IconButton(
              icon: const Icon(Icons.add_circle_rounded),
              color: accent,
              onPressed: () => _showProductDialog(),
              tooltip: 'Register Product',
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: accent,
            labelColor: accent,
            unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
            labelStyle: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 11),
            tabs: const [
              Tab(text: 'My Products', icon: Icon(Icons.inventory_2_rounded, size: 16)),
              Tab(text: 'Dashboard', icon: Icon(Icons.bar_chart_rounded, size: 16)),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildProductsTab(accent, icon, isGovt),
                  _buildDashboardTab(accent, isGovt),
                ],
              ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showProductDialog(),
          backgroundColor: accent,
          icon: Icon(Icons.add_rounded, color: Theme.of(context).colorScheme.onSurface),
          label: Text(
            isGovt ? 'Add Scheme' : 'Add Product',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Poppins', fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  Widget _buildProductsTab(Color accent, IconData icon, bool isGovt) {
    final filtered = _filteredProducts;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Nunito', fontSize: 13),
                decoration: InputDecoration(
                  hintText: isGovt ? 'Search schemes...' : 'Search products...',
                  hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38)),
                  prefixIcon: Icon(Icons.search_rounded, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38), size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38), size: 18),
                          onPressed: () => setState(() => _searchQuery = ''),
                        )
                      : null,
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                  border: OutlineInputBorder(borderRadius: AppRadius.mediumBR, borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 8),
              // Category filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((cat) {
                    final sel = _filterCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _filterCategory = cat),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: sel ? accent.withValues(alpha: 0.2) : Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                            borderRadius: AppRadius.chipBR,
                            border: Border.all(color: sel ? accent : Theme.of(context).colorScheme.onSurface.withOpacity(0.24)),
                          ),
                          child: Text(cat,
                              style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                                  color: sel ? accent : Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: [
              Text('${filtered.length} ${isGovt ? 'schemes' : 'products'}',
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7))),
              const Spacer(),
              Text('Tap ✏️ to edit  •  🗑️ to delete',
                  style: TextStyle(fontFamily: 'Nunito', fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
            ],
          ),
        ),
        const SizedBox(height: 8),

        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24), size: 52),
                      const SizedBox(height: 12),
                      Text(
                        _searchQuery.isNotEmpty ? 'No results for "$_searchQuery"' : 'No products yet. Tap + to register one.',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38), fontFamily: 'Nunito', fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) => _buildProductCard(filtered[i], accent, isGovt),
                ),
        ),
      ],
    );
  }

  Widget _buildProductCard(ProductItem p, Color accent, bool isGovt) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.15),
                  borderRadius: AppRadius.smallBR,
                ),
                child: Icon(
                  _categoryIcon(p.category),
                  color: accent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(p.name,
                              style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: Theme.of(context).colorScheme.onSurface)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: (p.isAvailable ? AppColors.success : AppColors.danger).withValues(alpha: 0.15),
                            borderRadius: AppRadius.chipBR,
                          ),
                          child: Text(
                            p.isAvailable ? 'Available' : 'Unavailable',
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: p.isAvailable ? AppColors.success : AppColors.danger),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(p.category,
                        style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: accent.withValues(alpha: 0.8))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(p.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: 'Nunito', fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _statChip('₹${p.price.toStringAsFixed(0)}', 'per ${p.unit}', AppColors.accent),
                    _statChip('${p.stock}', '${p.unit} in stock',
                        p.stock > 10 ? AppColors.success : AppColors.warning),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_rounded, color: AppColors.info, size: 20),
                tooltip: 'Edit',
                onPressed: () => _showProductDialog(existing: p),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              IconButton(
                icon: Icon(
                  p.isAvailable ? Icons.toggle_on_rounded : Icons.toggle_off_rounded,
                  color: p.isAvailable ? AppColors.success : Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                  size: 24,
                ),
                tooltip: p.isAvailable ? 'Mark Unavailable' : 'Mark Available',
                onPressed: () async {
                  setState(() => p.isAvailable = !p.isAvailable);
                  await _saveAll(_products);
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 20),
                tooltip: 'Delete',
                onPressed: () => _deleteProduct(p),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Text('Added: ${_formatDate(p.addedOn)}',
                style: TextStyle(fontFamily: 'Nunito', fontSize: 9, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24))),
          ),
        ],
      ),
    );
  }

  Widget _statChip(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.chipBR,
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w700, color: color)),
          Text(label, style: TextStyle(fontFamily: 'Nunito', fontSize: 9, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38))),
        ],
      ),
    );
  }

  Widget _buildDashboardTab(Color accent, bool isGovt) {
    final totalProducts = _products.length;
    final available = _products.where((p) => p.isAvailable).length;
    final totalValue = _products.fold(0.0, (sum, p) => sum + (p.price * p.stock));
    final lowStock = _products.where((p) => p.stock <= 10).length;
    final Map<String, int> catCount = {};
    for (final p in _products) {
      catCount[p.category] = (catCount[p.category] ?? 0) + 1;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _dashStat(totalProducts.toString(), 'Total ${isGovt ? 'Schemes' : 'Products'}', Icons.inventory_2_rounded, accent),
              const SizedBox(width: 10),
              _dashStat(available.toString(), 'Available', Icons.check_circle_rounded, AppColors.success),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _dashStat('₹${(totalValue / 1000).toStringAsFixed(1)}K', 'Stock Value', Icons.currency_rupee_rounded, AppColors.accent),
              const SizedBox(width: 10),
              _dashStat(lowStock.toString(), 'Low Stock ⚠️', Icons.warning_rounded, AppColors.warning),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Products by Category', icon: Icons.pie_chart_rounded),
                const SizedBox(height: AppSpacing.sm),
                if (catCount.isEmpty)
                  Text('No products yet', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38), fontFamily: 'Nunito'))
                else
                  ...catCount.entries.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Icon(_categoryIcon(e.key), color: accent, size: 16),
                            const SizedBox(width: 8),
                            Expanded(child: Text(e.key, style: TextStyle(fontFamily: 'Nunito', fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)))),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: accent.withValues(alpha: 0.15), borderRadius: AppRadius.chipBR),
                              child: Text('${e.value} items',
                                  style: TextStyle(fontFamily: 'Poppins', fontSize: 10, fontWeight: FontWeight.w600, color: accent)),
                            ),
                          ],
                        ),
                      )),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (lowStock > 0)
            GlassCard(
              gradient: LinearGradient(
                colors: [AppColors.warning.withValues(alpha: 0.15), Colors.transparent],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Low Stock Alerts',
                    subtitle: 'Items needing restock',
                    icon: Icons.warning_amber_rounded,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ..._products
                      .where((p) => p.stock <= 10)
                      .map((p) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.inventory_rounded, color: AppColors.warning, size: 20),
                            title: Text(p.name, style: TextStyle(fontFamily: 'Poppins', fontSize: 12, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600)),
                            subtitle: Text('${p.stock} ${p.unit} remaining', style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
                            trailing: TextButton(
                              onPressed: () => _showProductDialog(existing: p),
                              child: const Text('Update', style: TextStyle(color: AppColors.info, fontSize: 11)),
                            ),
                          )),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Quick Actions', icon: Icons.bolt_rounded),
                const SizedBox(height: AppSpacing.sm),
                AnimatedGlassButton(
                  label: isGovt ? 'Add New Scheme' : 'Register New Product',
                  icon: Icons.add_rounded,
                  height: 44,
                  onPressed: () => _showProductDialog(),
                ),
                const SizedBox(height: 10),
                AnimatedGlassButton(
                  label: 'Mark All Available',
                  icon: Icons.check_circle_rounded,
                  height: 44,
                  onPressed: () async {
                    setState(() {
                      for (final p in _products) {
                        p.isAvailable = true;
                      }
                    });
                    await _saveAll(_products);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('All products marked available'), backgroundColor: AppColors.success));
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dashStat(String value, String label, IconData icon, Color color) {
    return Expanded(
      child: GlassCard(
        child: Row(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(fontFamily: 'Poppins', fontSize: 18, fontWeight: FontWeight.w800, color: color)),
                Text(label, style: TextStyle(fontFamily: 'Nunito', fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String cat) {
    switch (cat) {
      case 'Seeds':
      case 'Seeds (MSP)': return Icons.spa_rounded;
      case 'Fertilizers':
      case 'Fertilizer Subsidy': return Icons.science_rounded;
      case 'Pesticides': return Icons.bug_report_rounded;
      case 'Equipment':
      case 'Equipment Grant': return Icons.agriculture_rounded;
      case 'Tools': return Icons.build_rounded;
      case 'Irrigation': return Icons.water_rounded;
      case 'Insurance': return Icons.shield_rounded;
      case 'Loan Scheme': return Icons.account_balance_rounded;
      default: return Icons.category_rounded;
    }
  }

  String _formatDate(DateTime dt) =>
      '${dt.day} ${['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][dt.month-1]} ${dt.year}';
}
