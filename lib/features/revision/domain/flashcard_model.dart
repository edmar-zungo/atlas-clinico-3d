class FlashcardModel {
  const FlashcardModel({
    required this.id,
    required this.categoria,
    required this.doencaId,
    required this.pergunta,
    required this.resposta,
  });

  final String id;
  final String categoria;
  final String doencaId;
  final String pergunta;
  final String resposta;

  factory FlashcardModel.fromJson(Map<String, dynamic> json) {
    return FlashcardModel(
      id: json['id'] as String,
      categoria: json['categoria'] as String,
      doencaId: json['doencaId'] as String,
      pergunta: json['pergunta'] as String,
      resposta: json['resposta'] as String,
    );
  }
}
