import 'package:flutter/material.dart';
import 'package:albedo/provider/favorites_provider.dart';
import 'package:albedo/screens/splash_page.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FavoritesProvider()..load()),
      ],
      child: MaterialApp(home: SplashPage()),
    ),
  );
}
