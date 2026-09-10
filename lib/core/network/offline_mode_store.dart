import 'package:flutter/foundation.dart';
import 'package:skala/core/network/connection_link_status.dart';

// Fix: data marca fallback SQLite; presentation solo observa (sin SQL/HTTP).
class OfflineModeStore extends ChangeNotifier {
  bool _showingCachedData = false;
  ConnectionLinkStatus _linkStatus = ConnectionLinkStatus.online;
  int _pendingLocalCount = 0;

  bool get showingCachedData => _showingCachedData;

  ConnectionLinkStatus get linkStatus => _linkStatus;

  int get pendingLocalCount => _pendingLocalCount;

  /// Fix: banner visible si no hay red buena, hay cache o hay envíos locales.
  bool get shouldShowBanner =>
      _linkStatus != ConnectionLinkStatus.online ||
      _showingCachedData ||
      _pendingLocalCount > 0;

  void setLinkStatus(ConnectionLinkStatus status) {
    final next = _resolveStatus(status);
    if (_linkStatus == next) return;
    _linkStatus = next;
    notifyListeners();
  }

  void markCached() {
    if (_showingCachedData) {
      _refreshDegradedIfNeeded();
      return;
    }
    _showingCachedData = true;
    _linkStatus = _resolveStatus(_linkStatus);
    notifyListeners();
  }

  void markOnline() {
    if (!_showingCachedData) return;
    _showingCachedData = false;
    _linkStatus = _resolveStatus(_linkStatus);
    notifyListeners();
  }

  void setPendingLocalCount(int count) {
    final safe = count < 0 ? 0 : count;
    if (_pendingLocalCount == safe) return;
    _pendingLocalCount = safe;
    _linkStatus = _resolveStatus(_linkStatus);
    notifyListeners();
  }

  ConnectionLinkStatus _resolveStatus(ConnectionLinkStatus raw) {
    if (raw == ConnectionLinkStatus.offline) return ConnectionLinkStatus.offline;
    // Fix: con Wi‑Fi pero sirviendo cache o con cola local → “regular”.
    if (_showingCachedData || _pendingLocalCount > 0) {
      return ConnectionLinkStatus.degraded;
    }
    return ConnectionLinkStatus.online;
  }

  void _refreshDegradedIfNeeded() {
    final next = _resolveStatus(_linkStatus);
    if (_linkStatus == next) return;
    _linkStatus = next;
    notifyListeners();
  }
}
