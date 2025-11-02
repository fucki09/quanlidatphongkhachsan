import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/destination.dart';

class DestinationService {
  // Load từ assets (demo data)
  Future<List<Destination>> loadFromAssets() async {
    try {
      final raw = await rootBundle.loadString('assets/destinations.json');
      final list = json.decode(raw) as List<dynamic>;
      return list
          .map((e) => Destination.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error loading destinations from assets: $e');
      return [];
    }
  }
}
