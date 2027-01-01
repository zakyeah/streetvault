import 'package:flutter/material.dart';

class NavigationProvider extends ChangeNotifier {
  int _tabIndex = 0;
  String? _exploreCategory;

  int get tabIndex => _tabIndex;
  String? get exploreCategory => _exploreCategory;

  void setTab(int index) {
    _tabIndex = index;
    notifyListeners();
  }

  void openExplore({String? category}) {
    _tabIndex = 1;
    _exploreCategory = category;
    notifyListeners();
  }

  void clearExploreCategory() {
    _exploreCategory = null;
  }
}