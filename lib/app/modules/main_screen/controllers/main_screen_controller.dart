import 'package:get/get.dart';

class MainScreenController extends GetxController {
  final _currentIndex = RxInt(0);

  int get currentIndex => _currentIndex.value;

  void changeTab(int index) {
    _currentIndex.value = index;
  }
}
