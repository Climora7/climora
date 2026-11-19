import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// عدّاد طلبات لوضع التطوير فقط (قاعدة الباقة المجانية).
/// ضع اسم الشاشة بـ RequestCounter.instance.screen = 'patients' عند دخولها،
/// واطبع الملخص بـ RequestCounter.instance.dump().
class RequestCounter {
  RequestCounter._();
  static final instance = RequestCounter._();

  String screen = '(none)';
  final Map<String, int> _perScreen = {};
  int get total => _perScreen.values.fold(0, (a, b) => a + b);

  void record(String method, Uri url) {
    if (!kDebugMode) return;
    _perScreen.update(screen, (v) => v + 1, ifAbsent: () => 1);
    debugPrint('[REQ] $screen $method ${url.path}');
  }

  Map<String, int> get perScreen => Map.unmodifiable(_perScreen);

  void dump() {
    if (!kDebugMode) return;
    debugPrint('[REQ] total=$total perScreen=$_perScreen');
  }

  void reset() => _perScreen.clear();
}

class CountingHttpClient extends http.BaseClient {
  CountingHttpClient([http.Client? inner]) : _inner = inner ?? http.Client();
  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    RequestCounter.instance.record(request.method, request.url);
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}
