import 'package:flutter/foundation.dart';

class DashboardController extends ChangeNotifier {
  String selectedPeriod = 'This week';
  int selectedNavigation = 0;

  void setPeriod(String value) {
    if (value == selectedPeriod) return;
    selectedPeriod = value;
    notifyListeners();
  }

  void navigateTo(int index) {
    if (index == selectedNavigation) return;
    selectedNavigation = index;
    notifyListeners();
  }
}
