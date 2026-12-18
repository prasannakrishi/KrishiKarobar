import 'package:get/get.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': {
          'app_name': 'KrishiKarobar',
          'welcome_title': 'Welcome to KrishiKarobar',
          'welcome_subtitle': 'Digital Farm Management & Agriculture Business Platform',
          'get_started': 'Get Started',
          'language': 'Language',
          'english': 'English',
          'nepali': 'Nepali',
        },
        'ne_NP': {
          'app_name': 'कृषि कारोबार',
          'welcome_title': 'कृषि कारोबारमा स्वागत छ',
          'welcome_subtitle': 'डिजिटल कृषि व्यवस्थापन तथा कृषि व्यवसाय प्रणाली',
          'get_started': 'सुरु गर्नुहोस्',
          'language': 'भाषा',
          'english': 'अंग्रेजी',
          'nepali': 'नेपाली',
        },
      };
}
