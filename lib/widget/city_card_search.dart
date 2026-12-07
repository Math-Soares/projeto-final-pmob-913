import 'package:albedo/api/city_api.dart';
import 'package:albedo/provider/favorites_provider.dart';
import 'package:albedo/screens/citydetails_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CityCardSearch extends StatelessWidget {
  final String name;
  final String state;

  const CityCardSearch({super.key, required this.name, required this.state});

  @override
  Widget build(BuildContext context) {
    final key = '$name - $state';

    // watch: o card é reconstruído quando os favoritos mudam
    final isFav = context.watch<FavoritesProvider>().isFavorite(key);

    return Card(
      margin: EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(key),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(isFav ? Icons.star : Icons.star_border),
              color: isFav ? Colors.amber : null,
              onPressed: () {
                // read: só chama o método, não precisa reconstruir por isso
                context.read<FavoritesProvider>().toggleFavorite(key);
              },
            ),
            Icon(Icons.arrow_outward_rounded),
          ],
        ),
        onTap: () async {
          final city = await CityApi().fetchWeatherData(name);
          if (!context.mounted) return;
          if (city == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Não foi possivel carregar "$name"')),
            );
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => CityDetailsPage(city: city)),
          );
        },
      ),
    );
  }
}
