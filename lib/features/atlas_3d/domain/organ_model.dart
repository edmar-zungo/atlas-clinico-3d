class OrganHotspot {
  const OrganHotspot({
    required this.x,
    required this.y,
    required this.model,
    required this.position,
    required this.normal,
  });

  final double x;
  final double y;
  final String model;
  final String position;
  final String normal;

  factory OrganHotspot.fromJson(Map<String, dynamic> json) {
    return OrganHotspot(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      model: json['model'] as String? ?? 'body_base.glb',
      position: json['position'] as String? ?? '0m 1.2m 0.1m',
      normal: json['normal'] as String? ?? '0m 0m 1m',
    );
  }
}

class OrganModel {
  const OrganModel({
    required this.id,
    required this.nome,
    required this.nomeCompleto,
    required this.sistema,
    required this.sistemaLabel,
    required this.sexo,
    required this.icone,
    required this.resumo,
    required this.hotspot,
    required this.totalDoencas,
    required this.totalFarmacos,
    required this.doencasIds,
  });

  final String id;
  final String nome;
  final String nomeCompleto;
  final String sistema;
  final String sistemaLabel;
  final String sexo; // 'ambos', 'masculino', 'feminino'
  final String icone;
  final String resumo;
  final OrganHotspot hotspot;
  final int totalDoencas;
  final int totalFarmacos;
  final List<String> doencasIds;

  bool matchesSex(String activeSex) => sexo == 'ambos' || sexo == activeSex;

  factory OrganModel.fromJson(Map<String, dynamic> json) {
    return OrganModel(
      id: json['id'] as String,
      nome: json['nome'] as String,
      nomeCompleto: json['nomeCompleto'] as String? ?? json['nome'] as String,
      sistema: json['sistema'] as String,
      sistemaLabel: json['sistemaLabel'] as String,
      sexo: json['sexo'] as String? ?? 'ambos',
      icone: json['icone'] as String? ?? 'cardiology',
      resumo: json['resumo'] as String? ?? '',
      hotspot: OrganHotspot.fromJson(json['hotspot'] as Map<String, dynamic>),
      totalDoencas: (json['totalDoencas'] as num?)?.toInt() ?? 0,
      totalFarmacos: (json['totalFarmacos'] as num?)?.toInt() ?? 0,
      doencasIds: (json['doencasIds'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
