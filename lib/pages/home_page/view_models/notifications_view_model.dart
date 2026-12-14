import 'package:team3/pages/home_page/models/notification_model.dart';
import 'package:team3/pages/home_page/services/notifications_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

class NotificationsViewModel extends BaseViewModel {
  NotificationsViewModel({NotificationsService? service})
    : _service = service ?? NotificationsService();

  final NotificationsService _service;

  List<NotificationModel> items = [];

  /// Огоҳиҳои нав аз сервер → рӯйхат; баъд ҳама «дидашуда».
  Future<void> load() => run(() async {
    items = await NotificationsStore.items();
    update();
    await NotificationsStore.refresh(_service);
    items = await NotificationsStore.items();
    await NotificationsStore.markSeen();
  });
}
