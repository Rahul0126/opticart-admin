import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/product_model.dart';
import '../../services/product_repository.dart';

const _productCategories = [
  'Eyeglasses',
  'Sunglasses',
  'Kids',
  'Footwear',
  'Clothing',
  'Fashion',
  'Electronics',
  'Smartphones',
  'Computers & Laptops',
  'Headphones & Audio',
  'Watches',
  'Bags & Luggage',
  'Jewelry',
  'Beauty & Personal Care',
  'Home & Kitchen',
  'Sports & Outdoors',
  'Toys & Games',
  'Books & Stationery',
  'Health & Wellness',
  'Automotive',
  'Grocery',
  'Accessories',
  'Other',
];

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final repository = ProductRepository();
  final search = TextEditingController();
  String category = 'All';
  String query = '';

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'Products',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _addProduct,
      icon: const Icon(Icons.add),
      label: const Text('Add product'),
    ),
    body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: repository.watchProducts(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _MessageState(
            icon: Icons.cloud_off_outlined,
            message:
                'Could not load products. Check Firestore setup and security rules.',
            detail: snapshot.error.toString(),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final products = snapshot.data!.docs
            .map(Product.fromDocument)
            .where(
              (product) =>
                  (category == 'All' || product.category == category) &&
                  product.name.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 88),
          children: [
            const Text(
              'Shared catalog for Opticart Admin and opti_cart',
              style: TextStyle(color: Color(0xFF75817B)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: search,
              onChanged: (value) => setState(() => query = value),
              decoration: InputDecoration(
                hintText: 'Search products',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final value in const [
                    'All',
                    ..._productCategories,
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(value),
                        selected: category == value,
                        onSelected: (_) => setState(() => category = value),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${products.length} products',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            if (products.isEmpty)
              const Padding(
                padding: EdgeInsets.all(28),
                child: Center(
                  child: Text('No products yet. Add your first product.'),
                ),
              ),
            for (final product in products)
              _ProductTile(
                product: product,
                onDelete: () => _confirmDelete(product),
              ),
          ],
        );
      },
    ),
  );

  Future<void> _addProduct() async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController();
    final brand = TextEditingController();
    final sku = TextEditingController();
    final description = TextEditingController();
    final price = TextEditingController();
    final originalPrice = TextEditingController();
    final stock = TextEditingController();
    final returns = TextEditingController(text: '7');
    Uint8List? imageBytes;
    String? imageName;
    String? imageError;
    var selectedCategory = _productCategories.first;
    var active = true;
    var genuine = true;
    final form = await showDialog<_ProductForm>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Add product'),
          content: SizedBox(
            width: 440,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _textField(name, 'Product name', requiredField: true),
                    _textField(brand, 'Brand', requiredField: true),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: _productCategories
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => refresh(
                        () => selectedCategory = value ?? selectedCategory,
                      ),
                    ),
                    _textField(sku, 'SKU', requiredField: true),
                    _textField(
                      description,
                      'Description',
                      requiredField: true,
                      maxLines: 3,
                    ),
                    _textField(price, 'Selling price (₹)', number: true),
                    _textField(
                      originalPrice,
                      'Original / MRP price (₹)',
                      number: true,
                    ),
                    _textField(stock, 'Stock quantity', integer: true),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 1600,
                          maxHeight: 1600,
                          imageQuality: 85,
                        );
                        if (picked == null) return;
                        final bytes = await picked.readAsBytes();
                        refresh(() {
                          imageBytes = bytes;
                          imageName = picked.name;
                          imageError = null;
                        });
                      },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(imageName ?? 'Select product photo'),
                    ),
                    if (imageBytes != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          imageBytes!,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                    if (imageError != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          imageError!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    _textField(returns, 'Return window (days)', integer: true),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Publish to buyer app'),
                      value: active,
                      onChanged: (value) => refresh(() => active = value),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('100% genuine'),
                      value: genuine,
                      onChanged: (value) => refresh(() => genuine = value),
                    ),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Rating and review count are filled by buyer reviews.',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (imageBytes == null) {
                  refresh(() => imageError = 'Select a product photo');
                  return;
                }
                if (formKey.currentState!.validate()) {
                  Navigator.pop(
                    dialogContext,
                    _ProductForm(
                      category: selectedCategory,
                      active: active,
                      genuine: genuine,
                    ),
                  );
                }
              },
              child: const Text('Save product'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (form != null) {
      try {
        await repository.addProduct(
          name: name.text.trim(),
          brand: brand.text.trim(),
          category: form.category,
          sku: sku.text.trim(),
          description: description.text.trim(),
          price: double.parse(price.text).roundToDouble(),
          originalPrice: double.parse(originalPrice.text).roundToDouble(),
          stock: int.parse(stock.text),
          imageBytes: imageBytes!,
          imageName: imageName!,
          active: form.active,
          returnDays: int.parse(returns.text),
          isGenuine: form.genuine,
        );
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Product saved to the shared catalog.'),
            ),
          );
      } catch (error) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not save product: $error')),
          );
      }
    }
    for (final controller in [
      name,
      brand,
      sku,
      description,
      price,
      originalPrice,
      stock,
      returns,
    ]) {
      controller.dispose();
    }
  }

  Future<void> _confirmDelete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text(
          '“${product.name}” will be removed from your catalog. Its Cloudinary photo will remain in your media library.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await repository.deleteProduct(product.id);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete product: $error')),
        );
      }
    }
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    bool requiredField = false,
    bool number = false,
    bool integer = false,
    int maxLines = 1,
  }) => TextFormField(
    controller: controller,
    maxLines: maxLines,
    keyboardType: number || integer
        ? const TextInputType.numberWithOptions(decimal: true)
        : TextInputType.text,
    decoration: InputDecoration(labelText: label),
    validator: (value) {
      final text = value?.trim() ?? '';
      if (requiredField && text.isEmpty) return 'Required';
      if (number &&
          (double.tryParse(text) == null || double.parse(text) <= 0)) {
        return 'Enter an amount greater than zero';
      }
      if (integer && (int.tryParse(text) == null || int.parse(text) < 0)) {
        return 'Enter a valid whole number';
      }
      return null;
    },
  );
}

class _ProductForm {
  const _ProductForm({
    required this.category,
    required this.active,
    required this.genuine,
  });
  final String category;
  final bool active;
  final bool genuine;
}

class _MessageState extends StatelessWidget {
  const _MessageState({required this.icon, required this.message, this.detail});
  final IconData icon;
  final String message;
  final String? detail;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 42),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          if (detail != null)
            Text(detail!, style: const TextStyle(fontSize: 11)),
        ],
      ),
    ),
  );
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product, required this.onDelete});
  final Product product;
  final VoidCallback onDelete;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
      side: const BorderSide(color: Color(0xFFEAEEEA)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(13),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF3EF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: product.imageUrls.isEmpty
                ? const Icon(
                    Icons.remove_red_eye_outlined,
                    color: Color(0xFF18866B),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      product.imageUrls.first,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.broken_image_outlined),
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${product.brand} · ${product.category} · ${product.sku}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF75817B),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '₹${product.price.toStringAsFixed(0)} · ${product.stock} in stock',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Icon(
                product.active ? Icons.check_circle : Icons.pause_circle,
                color: product.active
                    ? const Color(0xFF18866B)
                    : const Color(0xFFB36A00),
                size: 19,
              ),
              Text(
                product.active ? 'Active' : 'Draft',
                style: const TextStyle(fontSize: 10),
              ),
              IconButton(
                tooltip: 'Delete product',
                visualDensity: VisualDensity.compact,
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, size: 19),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
