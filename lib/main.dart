import 'package:flutter/material.dart';
import 'package:albedo/provider/favorites_provider.dart';
import 'package:albedo/screens/splash_page.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FavoritesProvider()..load()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()..load()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) => MaterialApp(
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: settings.isDark ? ThemeMode.dark : ThemeMode.light,
          home: SplashPage(),
        ),
      ),
    ),
  );
}
