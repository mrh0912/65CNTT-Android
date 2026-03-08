import 'package:flutter/material.dart';
import '../tabs/food_tab.dart';
import '../tabs/home_goods_tab.dart';
import '../tabs/clothing_tab.dart';
import '../tabs/jewelry_tab.dart';
import '../services/api_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  bool simulateOffline = false;
  late TabController _tabController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _syncCurrentTab() async {
    final idx = _tabController.index;
    try {
      if (idx == 0) {
        final meals =
            await ApiService.fetchMeals(simulateOffline: simulateOffline);
        await ApiService.saveMealsToFirestore(meals);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đồng bộ Đồ ăn thành công')));
      } else if (idx == 1) {
        final items = await ApiService.fetchProductsByCategory('electronics',
            simulateOffline: simulateOffline);
        await ApiService.saveProductsToFirestore(items, 'home_goods');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đồng bộ Đồ gia dụng thành công')));
      } else if (idx == 2) {
        final items = await ApiService.fetchProductsForCategories(
            ["men's clothing", "women's clothing"],
            simulateOffline: simulateOffline);
        await ApiService.saveProductsToFirestore(items, 'clothing');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đồng bộ Quần áo thành công')));
      } else if (idx == 3) {
        final items = await ApiService.fetchProductsByCategory('jewelery',
            simulateOffline: simulateOffline);
        await ApiService.saveProductsToFirestore(items, 'jewelry');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đồng bộ Trang sức thành công')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Lỗi khi đồng bộ: $e')));
    }
  }

  Future<void> _debugFetchCurrentCollection() async {
    final idx = _tabController.index;
    String collection;
    if (idx == 0) {
      collection = 'meals';
    } else if (idx == 1) {
      collection = 'home_goods';
    } else if (idx == 2) {
      collection = 'clothing';
    } else {
      collection = 'jewelry';
    }

    try {
      final snap = await FirebaseFirestore.instance
          .collection(collection)
          .limit(5)
          .get();
      final count = snap.docs.length;
      final preview = snap.docs.map((d) => d.data()).toList();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              'Found $count documents in $collection (preview in console)')));
      // print preview to console for debugging
      debugPrint('Firestore preview ($collection): $preview');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Lỗi khi đọc Firestore: $e')));
      debugPrint('Error reading Firestore ($collection): $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TH3 - Đào Dương Hưng - 2151123376'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Đồ ăn'),
            Tab(text: 'Đồ gia dụng'),
            Tab(text: 'Quần áo'),
            Tab(text: 'Trang sức'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Đồng bộ lên Firebase',
            onPressed: _syncCurrentTab,
            icon: const Icon(Icons.cloud_upload),
          ),
          IconButton(
            tooltip: 'Kiểm tra Firestore',
            onPressed: _debugFetchCurrentCollection,
            icon: const Icon(Icons.search),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(children: [
              const Text('Mất mạng'),
              Switch(
                value: simulateOffline,
                onChanged: (v) => setState(() => simulateOffline = v),
              ),
            ]),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Tìm kiếm sản phẩm...',
                prefixIcon: const Icon(Icons.search),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                FoodTab(
                  simulateOffline: simulateOffline,
                  searchQuery: _searchQuery,
                ),
                HomeGoodsTab(
                  simulateOffline: simulateOffline,
                  searchQuery: _searchQuery,
                ),
                ClothingTab(
                  simulateOffline: simulateOffline,
                  searchQuery: _searchQuery,
                ),
                JewelryTab(
                  simulateOffline: simulateOffline,
                  searchQuery: _searchQuery,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
