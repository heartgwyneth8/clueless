import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/clothing_item.dart';
import '../models/outfit.dart';

class StorageService {
  static const String _closetKey = 'closet_items_v2';
  static const String _outfitsKey = 'all_outfits_v2';
  static const String _firstRunKey = 'first_run_done';
  static const String _onboardingKey = 'onboarding_completed';

  static Future<void> saveClosetItems(List<ClothingItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList =
    items.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList(_closetKey, jsonList);
  }

  static Future<List<ClothingItem>> loadClosetItems() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_closetKey);
    if (jsonList == null) return [];
    try {
      return jsonList
          .map((str) => ClothingItem.fromJson(
          jsonDecode(str) as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> saveOutfits(List<Outfit> outfits) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList =
    outfits.map((o) => jsonEncode(o.toJson())).toList();
    await prefs.setStringList(_outfitsKey, jsonList);
  }

  static Future<List<Outfit>> loadOutfits() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_outfitsKey);
    if (jsonList == null) return [];
    try {
      return jsonList
          .map((str) =>
          Outfit.fromJson(jsonDecode(str) as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  static Future<bool> isFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(_firstRunKey) ?? false);
  }

  static Future<void> markFirstRunDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_firstRunKey, true);
  }

  // ── ONBOARDING ──
  static Future<bool> hasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  static Future<void> markOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_closetKey);
    await prefs.remove(_outfitsKey);
    await prefs.remove(_firstRunKey);
    await prefs.remove(_onboardingKey);
  }
}