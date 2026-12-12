import 'package:flutter/foundation.dart';
import 'package:team3/shared/api/api_exception.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Падари ҳамаи ViewModel-ҳо.
/// View танҳо [isLoading], [error] ва майдонҳои ViewModel-ро мехонад
/// ва методҳои ViewModel-ро даъват мекунад. View ҳеҷ гоҳ Service-ро намебинад.
abstract class BaseViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  bool _disposed = false;

  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Амалро бо loading/error иҷро мекунад. `true` — агар бе хато гузашт.
  @protected
  Future<bool> run(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    update();
    try {
      await action();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = tr('Error: $e', 'Ошибка: $e');
      return false;
    } finally {
      _isLoading = false;
      update();
    }
  }

  /// Ба View мегӯяд, ки аз нав кашад.
  @protected
  void update() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
