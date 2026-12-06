import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'core/app_theme.dart';
import 'views/main_shell.dart';
import 'controllers/movie_controller.dart';
import 'controllers/review_controller.dart';
import 'controllers/nav_controller.dart';
import 'package:flutter/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await dotenv.load(fileName: '.env');
  runApp(const CineLogApp());
}

class CineLogApp extends StatelessWidget {
  const CineLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'CineLog',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      initialBinding: BindingsBuilder(() {
        Get.put(NavController());
        Get.put(MovieController());
        Get.put(ReviewController());
      }),
      home: const MainShell(),
    );
  }
}