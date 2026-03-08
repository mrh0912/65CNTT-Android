import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/meal.dart';
import '../models/product.dart';

class ApiService {
  static Future<List<Meal>> fetchMeals({bool simulateOffline = false}) async {
    try {
      if (simulateOffline) throw Exception('Kiểm tra lại kết nối');
      final uri =
          Uri.parse('https://www.themealdb.com/api/json/v1/1/search.php?f=a');
      final res = await http.get(uri);
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      final jsonBody = json.decode(res.body) as Map<String, dynamic>;
      final meals = jsonBody['meals'] as List<dynamic>?;
      if (meals == null) return [];
      return meals
          .map((m) => Meal.fromJson(m as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (e.toString().contains('Kiểm tra lại kết nối')) rethrow;
      throw Exception('Lỗi khi tải dữ liệu đồ ăn: $e');
    }
  }

  static Future<List<Product>> fetchProductsByCategory(String category,
      {bool simulateOffline = false}) async {
    try {
      if (simulateOffline) throw Exception('Kiểm tra lại kết nối');
      final encoded = Uri.encodeComponent(category);
      final uri =
          Uri.parse('https://fakestoreapi.com/products/category/$encoded');
      final res = await http.get(uri);
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      final list = json.decode(res.body) as List<dynamic>;
      return list
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (e.toString().contains('Kiểm tra lại kết nối')) rethrow;
      throw Exception('Lỗi khi tải dữ liệu sản phẩm ($category): $e');
    }
  }

  static Future<List<Product>> fetchProductsForCategories(
      List<String> categories,
      {bool simulateOffline = false}) async {
    try {
      if (simulateOffline) throw Exception('Kiểm tra lại kết nối');
      final results = <Product>[];
      for (final c in categories) {
        final page =
            await fetchProductsByCategory(c, simulateOffline: simulateOffline);
        results.addAll(page);
      }
      return results;
    } catch (e) {
      if (e.toString().contains('Kiểm tra lại kết nối')) rethrow;
      throw Exception('Lỗi khi tải nhiều category: $e');
    }
  }

  // Save meals to Firestore under collection `meals`
  static Future<void> saveMealsToFirestore(List<Meal> meals) async {
    try {
      final col = FirebaseFirestore.instance.collection('meals');
      final batch = FirebaseFirestore.instance.batch();
      for (final m in meals) {
        final doc = col.doc();
        batch.set(doc, {
          'name': m.name,
          'thumbnail': m.thumbnail,
          'area': m.area,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      // Debug log
      debugPrint(
          'Saved ${meals.length} meals to Firestore (collection: meals)');
    } catch (e) {
      debugPrint('Error saving meals to Firestore: $e');
      throw Exception('Lỗi khi lưu meals: $e');
    }
  }

  // Save products into provided collection name
  static Future<void> saveProductsToFirestore(
      List<Product> products, String collectionName) async {
    try {
      final col = FirebaseFirestore.instance.collection(collectionName);
      final batch = FirebaseFirestore.instance.batch();
      for (final p in products) {
        final doc = col.doc();
        batch.set(doc, {
          'title': p.title,
          'image': p.image,
          'price': p.price,
          'description': p.description,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      // Debug log
      debugPrint(
          'Saved ${products.length} products to Firestore (collection: $collectionName)');
    } catch (e) {
      debugPrint('Error saving products to Firestore ($collectionName): $e');
      throw Exception('Lỗi khi lưu products: $e');
    }
  }
}
