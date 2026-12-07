import 'package:albedo/domain/city_summary.dart';
import 'package:dio/dio.dart';

class CitiesApi {
  final dio = Dio();
  String baseUrl = 'https://fake-db-pi.vercel.app/dbfake/@umo4Ra3KdW97/Math-Soares/fake_api';

  Future<List<CitySummary>> listCities() async {
    try {
      final response = await dio.get('$baseUrl/cities');

      List<CitySummary> lista = [];

      if (response.statusCode == 200) {
        for (var json in response.data) {
          CitySummary citySummary = CitySummary.fromJson(json);
          lista.add(citySummary);
        }
      }

      return lista;
    } catch (e) {
      throw Exception('Erro ao carregar cidades: $e');
    }
  }
}
