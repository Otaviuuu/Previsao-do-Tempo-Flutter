class CondicoesAtuais {
  final String horario;
  final double temperatura;
  final int umidade;
  final double precipitacao;
  final double chuva;
  final double velocidadeVento;
  final int codigoClima;

  const CondicoesAtuais({
    required this.horario,
    required this.temperatura,
    required this.umidade,
    required this.precipitacao,
    required this.chuva,
    required this.velocidadeVento,
    required this.codigoClima,
  });

  factory CondicoesAtuais.fromJson(Map<String, dynamic> json) {
    return CondicoesAtuais(
      horario: json['time']?.toString() ?? '',
      temperatura: _numero(json['temperature_2m']),
      umidade: _numero(json['relative_humidity_2m']).round(),
      precipitacao: _numero(json['precipitation']),
      chuva: _numero(json['rain']),
      velocidadeVento: _numero(json['wind_speed_10m']),
      codigoClima: _numero(json['weather_code']).round(),
    );
  }
}

class PrevisaoPorHora {
  final String horario;
  final double temperatura;
  final int probabilidadeChuva;
  final double precipitacao;
  final double chuva;

  const PrevisaoPorHora({
    required this.horario,
    required this.temperatura,
    required this.probabilidadeChuva,
    required this.precipitacao,
    required this.chuva,
  });
}

class PrevisaoPorDia {
  final String data;
  final double temperaturaMaxima;
  final double temperaturaMinima;
  final double precipitacaoTotal;
  final int probabilidadeMaximaChuva;
  final int codigoClima;

  const PrevisaoPorDia({
    required this.data,
    required this.temperaturaMaxima,
    required this.temperaturaMinima,
    required this.precipitacaoTotal,
    required this.probabilidadeMaximaChuva,
    required this.codigoClima,
  });
}

class Previsao {
  final CondicoesAtuais atual;
  final List<PrevisaoPorHora> porHora;
  final List<PrevisaoPorDia> porDia;

  const Previsao({
    required this.atual,
    required this.porHora,
    required this.porDia,
  });

  factory Previsao.fromJson(Map<String, dynamic> json) {
    final atualJson = _mapa(json['current']);
    final hourlyJson = _mapa(json['hourly']);
    final dailyJson = _mapa(json['daily']);

    final horarios = _lista(hourlyJson['time']);
    final horas = List<PrevisaoPorHora>.generate(horarios.length, (index) {
      return PrevisaoPorHora(
        horario: horarios[index].toString(),
        temperatura: _numero(_valorNaPosicao(hourlyJson['temperature_2m'], index)),
        probabilidadeChuva: _numero(
          _valorNaPosicao(hourlyJson['precipitation_probability'], index),
        ).round(),
        precipitacao: _numero(
          _valorNaPosicao(hourlyJson['precipitation'], index),
        ),
        chuva: _numero(_valorNaPosicao(hourlyJson['rain'], index)),
      );
    });

    final dias = _lista(dailyJson['time']);
    final previsoesDiarias = List<PrevisaoPorDia>.generate(dias.length, (index) {
      return PrevisaoPorDia(
        data: dias[index].toString(),
        temperaturaMaxima: _numero(
          _valorNaPosicao(dailyJson['temperature_2m_max'], index),
        ),
        temperaturaMinima: _numero(
          _valorNaPosicao(dailyJson['temperature_2m_min'], index),
        ),
        precipitacaoTotal: _numero(
          _valorNaPosicao(dailyJson['precipitation_sum'], index),
        ),
        probabilidadeMaximaChuva: _numero(
          _valorNaPosicao(dailyJson['precipitation_probability_max'], index),
        ).round(),
        codigoClima: _numero(
          _valorNaPosicao(dailyJson['weather_code'], index),
        ).round(),
      );
    });

    return Previsao(
      atual: CondicoesAtuais.fromJson(atualJson),
      porHora: horas,
      porDia: previsoesDiarias,
    );
  }
}

Map<String, dynamic> _mapa(dynamic valor) {
  if (valor is Map<String, dynamic>) return valor;
  return <String, dynamic>{};
}

List<dynamic> _lista(dynamic valor) {
  if (valor is List<dynamic>) return valor;
  return <dynamic>[];
}

dynamic _valorNaPosicao(dynamic valores, int indice) {
  final lista = _lista(valores);
  if (indice < 0 || indice >= lista.length) return null;
  return lista[indice];
}

double _numero(dynamic valor) {
  if (valor is num) return valor.toDouble();
  return 0;
}
