import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cidade.dart';
import '../models/previsao.dart';

class OpenMeteoService {
  static const Duration _tempoLimite = Duration(seconds: 12);

  Future<List<Cidade>> buscarCidades(String nome) async {
    final url = Uri.https(
      'geocoding-api.open-meteo.com',
      '/v1/search',
      {
        'name': nome,
        'count': '10',
        'language': 'pt',
        'format': 'json',
      },
    );

    final resposta = await http.get(url).timeout(_tempoLimite);
    if (resposta.statusCode != 200) {
      throw Exception(
        'Não foi possível pesquisar a cidade (HTTP ${resposta.statusCode}).',
      );
    }

    final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (dados is! Map<String, dynamic>) {
      throw Exception('A resposta da pesquisa veio em um formato inesperado.');
    }

    final resultados = dados['results'];
    if (resultados is! List<dynamic>) return <Cidade>[];

    return resultados
        .whereType<Map<String, dynamic>>()
        .map(Cidade.fromJson)
        .toList();
  }

  Future<Previsao> buscarPrevisao(Cidade cidade) async {
    final url = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': cidade.latitude.toString(),
        'longitude': cidade.longitude.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,precipitation,rain,wind_speed_10m,weather_code',
        'hourly':
            'temperature_2m,precipitation_probability,precipitation,rain',
        'daily':
            'temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,weather_code',
        'timezone': 'America/Sao_Paulo',
      },
    );

    final resposta = await http.get(url).timeout(_tempoLimite);
    if (resposta.statusCode != 200) {
      throw Exception(
        'Não foi possível carregar a previsão (HTTP ${resposta.statusCode}).',
      );
    }

    final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
    if (dados is! Map<String, dynamic> || dados['current'] == null) {
      throw Exception('A API não retornou os dados esperados da previsão.');
    }

    return Previsao.fromJson(dados);
  }
}
