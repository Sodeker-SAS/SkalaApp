import 'package:flutter/foundation.dart';

// Fix: data marca fallback SQLite; presentation solo observa (sin SQL/HTTP).
class OfflineModeStore extends ChangeNotifier {
  bool _showingCachedData = false;

  bool get showingCachedData => _showingCachedData;

  void markCached() {
    if (_showingCachedData) return;
    _showingCachedData = true;
    notifyListeners();
  }

  void markOnline() {
    if (!_showingCachedData) return;
    _showingCachedData = false;
    notifyListeners();
  }
}
