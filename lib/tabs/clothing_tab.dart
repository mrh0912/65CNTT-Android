import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../widgets/product_card.dart';
import '../widgets/error_view.dart';

class ClothingTab extends StatefulWidget {
  final bool simulateOffline;
  final String searchQuery;
  const ClothingTab({
    super.key,
    this.simulateOffline = false,
    this.searchQuery = '',
  });

  @override
  State<ClothingTab> createState() => _ClothingTabState();
}

class _ClothingTabState extends State<ClothingTab> {
  late Future<List<Product>> _future;

  Future<List<Product>> fetchClothing() =>
      ApiService.fetchProductsForCategories([
        "men's clothing",
        "women's clothing",
      ], simulateOffline: widget.simulateOffline);

  @override
  void initState() {
    super.initState();
    _future = fetchClothing();
  }

  @override
  void didUpdateWidget(covariant ClothingTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.simulateOffline != widget.simulateOffline) {
      setState(() => _future = fetchClothing());
    }
  }

  void _retry() => setState(() => _future = fetchClothing());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return ErrorView(message: snapshot.error.toString(), onRetry: _retry);
        }

        var items = snapshot.data ?? [];
        if (widget.searchQuery.isNotEmpty) {
          items = items
              .where((p) =>
                  p.title.toLowerCase().contains(widget.searchQuery.toLowerCase()))
              .toList();
        }

        if (items.isEmpty) {
          return const Center(child: Text('Không tìm thấy quần áo phù hợp'));
        }
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 3 / 2,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final p = items[index];
            return ProductCard(
              title: p.title,
              subtitle: '\$${p.price}',
              imageUrl: p.image,
              description: p.description,
            );
          },
        );
      },
    );
  }
}
