class DrugModel {
  const DrugModel({
    required this.id,
    required this.nome,
    required this.classe,
    required this.categoria,
    required this.mecanismoAcao,
    this.alerta,
    this.alertaIcone,
    required this.posologia,
    required this.indicacoes,
    required this.contraindicacoes,
    required this.interacoes,
  });

  final String id;
  final String nome;
  final String classe;
  final String categoria;
  final String mecanismoAcao;
  final String? alerta;
  final String? alertaIcone;
  final String posologia;
  final List<String> indicacoes;
  final List<String> contraindicacoes;
  final List<String> interacoes;

  factory DrugModel.fromJson(Map<String, dynamic> json) {
    return DrugModel(
      id: json['id'] as String,
      nome: json['nome'] as String,
      classe: json['classe'] as String,
      categoria: json['categoria'] as String? ?? 'outros',
      mecanismoAcao: json['mecanismoAcao'] as String,
      alerta: json['alerta'] as String?,
      alertaIcone: json['alertaIcone'] as String?,
      posologia: json['posologia'] as String? ?? '',
      indicacoes: (json['indicacoes'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      contraindicacoes: (json['contraindicacoes'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      interacoes: (json['interacoes'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
