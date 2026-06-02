import 'package:get/get.dart';

class LanguageController extends GetxController {
  var isUrdu = false.obs;

  void toggleLanguage() {
    isUrdu.value = !isUrdu.value;
  }
}