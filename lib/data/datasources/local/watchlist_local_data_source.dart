
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../model/watchlist_model.dart';


class WatchlistLocalDataSource {
  static const String _storageKey = 'trading_watchlists';

  Future<List<WatchlistModel>> getWatchlists() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(jsonString);

    return decoded
        .map(
          (item) => WatchlistModel.fromJson(
        Map<String, dynamic>.from(item),
      ),
    )
        .toList();
  }

  Future<void> saveWatchlists(
      List<WatchlistModel> watchlists,
      ) async {
    final prefs = await SharedPreferences.getInstance();

    final jsonString = jsonEncode(
      watchlists.map((item) => item.toJson()).toList(),
    );

    await prefs.setString(_storageKey, jsonString);
  }
}
