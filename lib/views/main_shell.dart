import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/nav_controller.dart';
import 'beranda_page.dart';
import 'diary_page.dart';
import 'explore_page.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const _pages = [BerandaPage(), ExplorePage(), DiaryPage()];

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavController>();
    return Obx(() => Scaffold(
      body: IndexedStack(index: nav.index.value, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: nav.index.value,
        onTap: nav.goTo,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), label: 'Beranda'),
          BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined), label: 'Jelajah'),
          BottomNavigationBarItem(
              icon: Icon(Icons.article_outlined), label: 'Diary'),
        ],
      ),
    ));
  }
}