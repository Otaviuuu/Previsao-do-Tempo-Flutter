import 'package:flutter_test/flutter_test.dart';
import 'package:previsao_tempo/models/previsao.dart';

void main() {
  test('converte as condicoes atuais e as previsoes por hora e por dia', () {
    final previsao = Previsao.fromJson({
      'current': {
        'time': '2026-11-30T15:00',
        'temperature_2m': 25.5,
        'relative_humidity_2m': 68,
        'precipitation': 0.2,
        'rain': 0.0,
        'wind_speed_10m': 12.4,
        'weather_code': 2,
      },
      'hourly': {
        'time': ['2026-11-30T15:00', '2026-11-30T16:00'],
        'temperature_2m': [25.5, 24.8],
        'precipitation_probability': [10, 30],
        'precipitation': [0.2, 0.5],
        'rain': [0.0, 0.5],
      },
      'daily': {
        'time': ['2026-11-30'],
        'temperature_2m_max': [28.0],
        'temperature_2m_min': [18.0],
        'precipitation_sum': [2.5],
        'precipitation_probability_max': [40],
        'weather_code': [61],
      },
    });

    expect(previsao.atual.temperatura, 25.5);
    expect(previsao.atual.umidade, 68);
    expect(previsao.porHora, hasLength(2));
    expect(previsao.porHora[1].probabilidadeChuva, 30);
    expect(previsao.porDia, hasLength(1));
    expect(previsao.porDia.first.temperaturaMaxima, 28.0);
    expect(previsao.porDia.first.codigoClima, 61);
  });
}
