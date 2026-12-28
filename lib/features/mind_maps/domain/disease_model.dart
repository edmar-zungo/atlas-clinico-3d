class MindMapBranch {
  const MindMapBranch({
    required this.titulo,
    required this.descricao,
    required this.cor,
    required this.icone,
  });

  final String titulo;
  final String descricao;
  final String cor; // teal, amber, coral, indigo
  final String icone;

  factory MindMapBranch.fromJson(Map<String, dynamic> json) {
    return MindMapBranch(
      titulo: json['titulo'] as String,
      descricao: json['descricao'] as String,
      cor: json['cor'] as String? ?? 'teal',
      icone: json['icone'] as String? ?? 'hub',
    );
  }
}

class DiseaseSymptom {
  const DiseaseSymptom({
    required this.titulo,
    required this.descricao,
    required this.alarme,
  });

  final String titulo;
  final String descricao;
  final bool alarme;

  factory DiseaseSymptom.fromJson(Map<String, dynamic> json) {
    return DiseaseSymptom(
      titulo: json['titulo'] as String,
      descricao: json['descricao'] as String,
      alarme: json['alarme'] as bool? ?? false,
    );
  }
}

class DiseaseDiagnosis {
  const DiseaseDiagnosis({
    required this.titulo,
    required this.descricao,
  });

  final String titulo;
  final String descricao;

  factory DiseaseDiagnosis.fromJson(Map<String, dynamic> json) {
    return DiseaseDiagnosis(
      titulo: json['titulo'] as String,
      descricao: json['descricao'] as String,
    );
  }
}

class DiseaseTreatment {
  const DiseaseTreatment({
    required this.classe,
    required this.farmaco,
    this.farmacoId,
    required this.nota,
  });

  final String classe;
  final String farmaco;
  final String? farmacoId;
  final String nota;

  factory DiseaseTreatment.fromJson(Map<String, dynamic> json) {
    return DiseaseTreatment(
      classe: json['classe'] as String,
      farmaco: json['farmaco'] as String,
      farmacoId: json['farmacoId'] as String?,
      nota: json['nota'] as String,
    );
  }
}

class DiseaseModel {
  const DiseaseModel({
    required this.id,
    required this.nome,
    required this.nomeCompleto,
    required this.noPrincipal,
    required this.sistema,
    required this.sistemaLabel,
    required this.subtitulo,
    this.imagemAsset,
    required this.icone,
    required this.urgencia,
    required this.severidade,
    required this.orgaosRelacionados,
    required this.resumo,
    required this.ramos,
    required this.sintomas,
    required this.diagnostico,
    required this.tratamento,
    required this.sinaisAlarme,
  });

  final String id;
  final String nome;
  final String nomeCompleto;
  final String noPrincipal;
  final String sistema;
  final String sistemaLabel;
  final String subtitulo;
  final String? imagemAsset;
  final String icone;
  final bool urgencia;
  final String severidade; // leve, moderada, critica
  final List<String> orgaosRelacionados;
  final String resumo;
  final List<MindMapBranch> ramos;
  final List<DiseaseSymptom> sintomas;
  final List<DiseaseDiagnosis> diagnostico;
  final List<DiseaseTreatment> tratamento;
  final List<String> sinaisAlarme;

  factory DiseaseModel.fromJson(Map<String, dynamic> json) {
    return DiseaseModel(
      id: json['id'] as String,
      nome: json['nome'] as String,
      nomeCompleto: json['nomeCompleto'] as String? ?? json['nome'] as String,
      noPrincipal: json['noPrincipal'] as String? ?? json['nome'] as String,
      sistema: json['sistema'] as String,
      sistemaLabel: json['sistemaLabel'] as String,
      subtitulo: json['subtitulo'] as String? ?? '',
      imagemAsset: json['imagemAsset'] as String?,
      icone: json['icone'] as String? ?? 'hub',
      urgencia: json['urgencia'] as bool? ?? false,
      severidade: json['severidade'] as String? ?? 'moderada',
      orgaosRelacionados: (json['orgaosRelacionados'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      resumo: json['resumo'] as String? ?? '',
      ramos: (json['ramos'] as List<dynamic>? ?? const [])
          .map((e) => MindMapBranch.fromJson(e as Map<String, dynamic>))
          .toList(),
      sintomas: (json['sintomas'] as List<dynamic>? ?? const [])
          .map((e) => DiseaseSymptom.fromJson(e as Map<String, dynamic>))
          .toList(),
      diagnostico: (json['diagnostico'] as List<dynamic>? ?? const [])
          .map((e) => DiseaseDiagnosis.fromJson(e as Map<String, dynamic>))
          .toList(),
      tratamento: (json['tratamento'] as List<dynamic>? ?? const [])
          .map((e) => DiseaseTreatment.fromJson(e as Map<String, dynamic>))
          .toList(),
      sinaisAlarme: (json['sinaisAlarme'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
