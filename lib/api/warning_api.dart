import 'package:albedo/domain/warning.dart';
import 'package:dio/dio.dart';

class WarningApi {
  final dio = Dio();
  String baseUrl = 'https://fake-db-pi.vercel.app/dbfake/@umo4Ra3KdW97/Math-Soares/fake_api';

  Future<List<Warning>> listWarnings() async {
    try {
      final response = await dio.get('$baseUrl/warnings');

      List<Warning> lista = [];

      if (response.statusCode == 200) {
        for (var json in response.data) {
          Warning warning = Warning.fromJson(json);
          lista.add(warning);
        }
      }

      return lista;
    } catch (e) {
      throw Exception('Erro ao carregar warnings: $e');
    }
  }
}
