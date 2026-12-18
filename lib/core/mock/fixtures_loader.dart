import 'dart:convert';

import 'package:flutter/services.dart';

/// Loads JSON fixtures from `assets/mock/`. Each file contains a JSON array
/// shaped exactly like the future REST API payloads.
class FixturesLoader {
  const FixturesLoader({this.bundle});

  final AssetBundle? bundle;

  Future<List<Map<String, dynamic>>> load(String table) async {
    final raw = await (bundle ?? rootBundle).loadString('assets/mock/$table.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }
}
