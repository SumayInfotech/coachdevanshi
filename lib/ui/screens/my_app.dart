// ignore_for_file: deprecated_member_use

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/blocs/bloc_list.dart';
import '../../core/constants/utils.dart';
import '../../main.dart';
import 'splash/splash_screen.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    height = MediaQuery.of(context).size.height;
    width = MediaQuery.of(context).size.width;

    return MultiProvider(
      providers: blocProviders(),
      child: MaterialApp(
        title: appName,
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: fontFamilyPlusJakartaSans,
          colorScheme: .fromSeed(seedColor: appColors.primary),
          scaffoldBackgroundColor: appColors.white,
          textSelectionTheme: TextSelectionThemeData(
            cursorColor: appColors.primary,
            selectionColor: appColors.primary.withValues(alpha: 0.25),
            selectionHandleColor: appColors.primary,
          ),
        ),
        home: SplashScreen(),
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: .linear(1.0)),
            child: MaterialUiCompatibilityBridge(
              child: KeyboardDismissOnTap(
                child: child!,
              ),
            ),
          );
        },
      ),
    );
  }
}