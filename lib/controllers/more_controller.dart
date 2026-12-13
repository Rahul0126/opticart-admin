import 'package:flutter/foundation.dart';

class MoreController extends ChangeNotifier {
  bool _notificationsEnabled = true;
  bool _storeOnline = true;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get storeOnline => _storeOnline;
  void toggleNotifications(bool value) { _notificationsEnabled = value; notifyListeners(); }
  void toggleStore(bool value) { _storeOnline = value; notifyListeners(); }
}
