import 'package:get/get.dart';

class NavigationController extends GetxController {
  RxInt currentIndex = 0.obs;
  RxString currentRoute = '/home'.obs;

  final List<NavigationItem> navigationItems = [
    NavigationItem(
      index: 0,
      route: '/home',
      label: 'Home',
      icon: 'home',
    ),
    NavigationItem(
      index: 1,
      route: '/projects',
      label: 'Projects',
      icon: 'folder',
    ),
    NavigationItem(
      index: 2,
      route: '/templates',
      label: 'Templates',
      icon: 'video_library',
    ),
    NavigationItem(
      index: 3,
      route: '/drafts',
      label: 'Drafts',
      icon: 'drafts',
    ),
  ];

  void changePage(int index) {
    if (index != currentIndex.value && index < navigationItems.length) {
      currentIndex.value = index;
      final route = navigationItems[index].route;
      currentRoute.value = route;
      Get.toNamed(route);
    }
  }

  void navigateToRoute(String route) {
    final item = navigationItems.firstWhereOrNull((item) => item.route == route);
    if (item != null) {
      currentIndex.value = item.index;
      currentRoute.value = route;
      Get.toNamed(route);
    }
  }
}

class NavigationItem {
  final int index;
  final String route;
  final String label;
  final String icon;

  NavigationItem({
    required this.index,
    required this.route,
    required this.label,
    required this.icon,
  });
}
