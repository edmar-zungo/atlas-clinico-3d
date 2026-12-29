class FlashcardModel {
  const FlashcardModel({
    required this.id,
    required this.categoria,
    required this.contexto,
    this.doencaId,
    this.farmacoId,
    required this.pergunta,
    required this.resposta,
  });

  final String id;
  final String categoria;
  final String contexto; // 'doenca', 'farmaco', 'alarme'
  final String? doencaId;
  final String? farmacoId;
  final String pergunta;
  final String resposta;

  factory FlashcardModel.fromJson(Map<String, dynamic> json) {
    return FlashcardModel(
      id: json['id'] as String,
      categoria: json['categoria'] as String,
      contexto: json['contexto'] as String? ?? 'doenca',
      doencaId: json['doencaId'] as String?,
      farmacoId: json['farmacoId'] as String?,
      pergunta: json['pergunta'] as String,
      resposta: json['resposta'] as String,
    );
  }
}
