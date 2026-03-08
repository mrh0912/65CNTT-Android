import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/product_card.dart';
import '../widgets/error_view.dart';

class FoodTab extends StatefulWidget {
  final bool simulateOffline;
  final String searchQuery;
  const FoodTab({
    super.key,
    this.simulateOffline = false,
    this.searchQuery = '',
  });

  @override
  State<FoodTab> createState() => _FoodTabState();
}

class _FoodTabState extends State<FoodTab> {
  late Future<List<Meal>> _future;

  Future<List<Meal>> fetchMeals() =>
      ApiService.fetchMeals(simulateOffline: widget.simulateOffline);

  @override
  void initState() {
    super.initState();
    _future = fetchMeals();
  }

  @override
  void didUpdateWidget(covariant FoodTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.simulateOffline != widget.simulateOffline) {
      setState(() => _future = fetchMeals());
    }
  }

  void _retry() => setState(() => _future = fetchMeals());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Meal>>(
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
              .where((m) =>
                  m.name.toLowerCase().contains(widget.searchQuery.toLowerCase()))
              .toList();
        }

        if (items.isEmpty) {
          return const Center(child: Text('Không tìm thấy đồ ăn phù hợp'));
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
            final m = items[index];
            return ProductCard(
              title: m.name,
              subtitle: m.area ?? '',
              imageUrl: m.thumbnail,
              description: '',
            );
          },
        );
      },
    );
  }
}
