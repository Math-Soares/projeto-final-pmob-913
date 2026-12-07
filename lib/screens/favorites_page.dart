import 'package:albedo/api/city_api.dart';
import 'package:albedo/provider/favorites_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:albedo/domain/city.dart';
import 'package:provider/provider.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  // Cada item guarda a chave do favorito ("Cidade - UF") e o clima da cidade
  late Future<List<MapEntry<String, City>>> listFavoritesCities;

  // Lista de chaves para a qual o Future acima foi carregado
  List<String>? _loadedKeys;

  // Cidades já buscadas: evita chamar a API de novo quando só um favorito muda
  final Map<String, City> _cache = {};

  void _reload() {
    setState(() {
      listFavoritesCities = _loadFavorites(_loadedKeys ?? []);
    });
  }

  Future<List<MapEntry<String, City>>> _loadFavorites(
      List<String> keys,
      ) async {
    List<MapEntry<String, City>> favorites = [];

    for (var key in keys) {
      City? city = _cache[key];

      if (city == null) {
        final name = key.split(' - ').first.trim();
        try {
          city = await CityApi().fetchWeatherData(name);
        } catch (_) {
          // ignora cidade com erro e continua as outras
        }

        if (city != null) _cache[key] = city;
      }

      if (city != null) favorites.add(MapEntry(key, city));
    }

    return favorites;
  }

  @override
  Widget build(BuildContext context) {
    // Provider: esta tela é reconstruída sempre que os favoritos mudarem
    final favoritesProvider = context.watch<FavoritesProvider>();

    if (!favoritesProvider.loaded) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.blue)),
      );
    }

    // Se a lista de favoritos mudou, busca de novo (só o que falta no cache)
    final keys = favoritesProvider.favorites;
    if (!listEquals(keys, _loadedKeys)) {
      _loadedKeys = keys;
      listFavoritesCities = _loadFavorites(keys);
    }

    return Scaffold(
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ListView(
          children: [
            Padding(
              padding: EdgeInsetsGeometry.only(bottom: 6),
              child: Text(
                'Favoritos',
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            FutureBuilder(
              future: listFavoritesCities,
              builder: (context, snapshot) {
                // Só mostra o loading na primeira carga: ao remover um favorito
                // a lista antiga continua na tela até a nova ficar pronta
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return Center(
                    child: CircularProgressIndicator(color: Colors.blue),
                  );
                }

                if (snapshot.hasError) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      children: [
                        Text('Erro ao carregar favoritos'),
                        SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _reload,
                          child: Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  );
                }

                if (snapshot.hasData) {
                  List<MapEntry<String, City>> list = snapshot.requireData;
                  if (list.isEmpty) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Column(
                        children: [
                          Icon(Icons.star_border, size: 48, color: Colors.grey),
                          SizedBox(height: 8),
                          Text(
                            'Você ainda não tem favoritos',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Busque uma cidade e toque na estrela',
                            style: GoogleFonts.inter(color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }
                  return buildListView(list);
                }

                return Center(
                  child: CircularProgressIndicator(color: Colors.blue),
                );
              },
            ),

            //_adicionarCidadeCard(),
          ],
        ),
      ),
    );
  }

  ListView buildListView(List<MapEntry<String, City>> listFavoritesCities) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: listFavoritesCities.length,
      itemBuilder: (context, i) {
        City city = listFavoritesCities[i].value;

        return _cidadeFavoritaCard(
          favoriteKey: listFavoritesCities[i].key,
          cidade: '${city.name}, ${city.state}',
          clima: city.condition,
          temperatura: '${city.degrees}°',
          isLocalizacaoAtual: city.isMyLocation,
        );
      },
    );
  }

  Widget _cidadeFavoritaCard({
    required String favoriteKey,
    required String cidade,
    required String clima,
    required String temperatura,
    bool isLocalizacaoAtual = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cidade,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(clima, style: GoogleFonts.inter()),
              if (isLocalizacaoAtual) ...[
                const SizedBox(height: 2),
                Text(
                  'Localização atual',
                  style: GoogleFonts.inter(fontSize: 12),
                ),
              ],
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                temperatura,
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: Icon(Icons.star, color: Colors.amber),
                tooltip: 'Remover dos favoritos',
                onPressed: () {
                  // A lista some daqui sozinha: o Provider avisa a tela
                  context.read<FavoritesProvider>().removeFavorite(favoriteKey);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget adicionarCidadeCard() {
    final colorScheme = Theme.of(context).colorScheme;

    return ElevatedButton(
      onPressed: () => {},
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: EdgeInsetsGeometry.all(15),
        foregroundColor: colorScheme.onSurface,
      ),
      child: Text('+ Adicionar cidade', style: GoogleFonts.inter()),
    );
  }
}
