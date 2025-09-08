// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'app/routes/app_pages.dart';
// import 'app/utils/constants/app_constants.dart';
// import 'app/utils/constants/color_constants.dart';
// import 'app/bindings/initial_binding.dart';
// import 'app/services/notification_service.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
  
//   // Initialize Hive
//   await Hive.initFlutter();
  
//   // Initialize services
//   await Get.putAsync(() => NotificationService().init());
  
//   // Set preferred orientations
//   await SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//     DeviceOrientation.landscapeLeft,
//     DeviceOrientation.landscapeRight,
//   ]);
  
//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return ScreenUtilInit(
//       designSize: const Size(390, 844), // Design size for responsive
//       minTextAdapt: true,
//       splitScreenMode: true,
//       useInheritedMediaQuery: true,
//       builder: (context, child) {
//         return GetMaterialApp(
//           title: AppConstants.appName,
//           debugShowCheckedModeBanner: false,
//           initialRoute: AppPages.INITIAL,
//           getPages: AppPages.routes,
//           initialBinding: InitialBinding(),
//           theme: ThemeData(
//             useMaterial3: true,
//             colorScheme: ColorScheme.fromSeed(
//               seedColor: ColorConstants.primaryColor,
//               brightness: Brightness.light,
//             ),
//             fontFamily: 'Roboto',
//             appBarTheme: AppBarTheme(
//               backgroundColor: ColorConstants.backgroundColor,
//               elevation: 0,
//               centerTitle: true,
//               titleTextStyle: TextStyle(
//                 color: ColorConstants.textPrimaryColor,
//                 fontSize: 18.sp,
//                 fontWeight: FontWeight.bold,
//               ),
//               iconTheme: IconThemeData(
//                 color: ColorConstants.textPrimaryColor,
//               ),
//             ),
//             elevatedButtonTheme: ElevatedButtonThemeData(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: ColorConstants.primaryColor,
//                 foregroundColor: Colors.white,
//                 elevation: 2,
//                 padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8.r),
//                 ),
//                 textStyle: TextStyle(
//                   fontSize: 16.sp,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//             inputDecorationTheme: InputDecorationTheme(
//               filled: true,
//               fillColor: ColorConstants.surfaceColor,
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8.r),
//                 borderSide: BorderSide(color: ColorConstants.borderColor),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8.r),
//                 borderSide: BorderSide(color: ColorConstants.borderColor),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8.r),
//                 borderSide: BorderSide(color: ColorConstants.primaryColor, width: 2),
//               ),
//               errorBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8.r),
//                 borderSide: BorderSide(color: ColorConstants.errorColor),
//               ),
//             ),
//           ),
//           darkTheme: ThemeData(
//             useMaterial3: true,
//             colorScheme: ColorScheme.fromSeed(
//               seedColor: ColorConstants.primaryColor,
//               brightness: Brightness.dark,
//             ),
//             fontFamily: 'Roboto',
//             scaffoldBackgroundColor: ColorConstants.darkBackgroundColor,
//             appBarTheme: AppBarTheme(
//               backgroundColor: ColorConstants.darkSurfaceColor,
//               elevation: 0,
//               centerTitle: true,
//               titleTextStyle: TextStyle(
//                 color: ColorConstants.darkTextPrimaryColor,
//                 fontSize: 18.sp,
//                 fontWeight: FontWeight.bold,
//               ),
//               iconTheme: IconThemeData(
//                 color: ColorConstants.darkTextPrimaryColor,
//               ),
//             ),
//           ),
//           themeMode: ThemeMode.system,
//           defaultTransition: Transition.cupertino,
//           transitionDuration: const Duration(milliseconds: 300),
//         );
//       },
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'app/routes/app_pages.dart';
import 'app/bindings/initial_binding.dart';
import 'app/utils/constants/color_constants.dart';
import 'app/utils/constants/app_constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: ColorConstants.darkBackgroundColor,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: Size(375, 812), // iPhone 12 design size
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: 'Nyota Video Editor',
          debugShowCheckedModeBanner: false,
          initialBinding: InitialBinding(),
          initialRoute: AppPages.INITIAL,
          getPages: AppPages.routes,
          theme: _buildLightTheme(),
          darkTheme: _buildDarkTheme(),
          themeMode: ThemeMode.dark,
          defaultTransition: Transition.cupertino,
          transitionDuration: Duration(milliseconds: 300),
          locale: Get.deviceLocale,
          fallbackLocale: Locale('en', 'US'),
          builder: (context, widget) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
              child: widget!,
            );
          },
        );
      },
    );
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: ColorConstants.primaryColor,
      scaffoldBackgroundColor: ColorConstants.backgroundColor,
      fontFamily: AppConstants.fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: ColorConstants.surfaceColor,
        elevation: 0,
        iconTheme: IconThemeData(color: ColorConstants.textPrimaryColor),
        titleTextStyle: TextStyle(
          color: ColorConstants.textPrimaryColor,
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorConstants.primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ColorConstants.primaryColor,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ColorConstants.surfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      ),
      cardTheme: CardThemeData(
        color: ColorConstants.surfaceColor,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: ColorConstants.primaryColor,
      scaffoldBackgroundColor: ColorConstants.darkBackgroundColor,
      fontFamily: AppConstants.fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: ColorConstants.darkSurfaceColor,
        elevation: 0,
        iconTheme: IconThemeData(color: ColorConstants.darkTextPrimaryColor),
        titleTextStyle: TextStyle(
          color: ColorConstants.darkTextPrimaryColor,
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorConstants.primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ColorConstants.primaryColor,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ColorConstants.darkSurfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      ),
      cardTheme: CardThemeData(
        color: ColorConstants.darkSurfaceColor,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
    );
  }
}
