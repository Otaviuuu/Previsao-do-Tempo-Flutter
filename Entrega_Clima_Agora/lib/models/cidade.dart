class Cidade {
  final String nome;
  final String? estado;
  final String? pais;
  final double latitude;
  final double longitude;
  final String? fusoHorario;

  const Cidade({
    required this.nome,
    required this.latitude,
    required this.longitude,
    this.estado,
    this.pais,
    this.fusoHorario,
  });

  factory Cidade.fromJson(Map<String, dynamic> json) {
    return Cidade(
      nome: json['name']?.toString() ?? 'Cidade sem nome',
      estado: json['admin1']?.toString(),
      pais: json['country']?.toString(),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      fusoHorario: json['timezone']?.toString(),
    );
  }

  String get descricaoLocal {
    final partes = [estado, pais]
        .where((parte) => parte != null && parte.trim().isNotEmpty)
        .toList();
    return partes.join(' • ');
  }
}
