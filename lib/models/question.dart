class Question {
  final int id;
  final String categoria;
  final String pergunta;
  final List<String> alternativas;
  final String respostaCorreta;

  Question({
    required this.id,
    required this.categoria,
    required this.pergunta,
    required this.alternativas,
    required this.respostaCorreta,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as int,
      categoria: json['categoria'] as String,
      pergunta: json['pergunta'] as String,
      alternativas: List<String>.from(json['alternativas']),
      respostaCorreta: json['respostaCorreta'] as String,
    );
  }

  // Método para embaralhar as alternativas
  Question embaralharAlternativas() {
    // Cria uma cópia mutável da lista de alternativas para não alterar o original
    List<String> alternativasEmbaralhadas = List.from(alternativas);
    alternativasEmbaralhadas.shuffle();
    return Question(
      id: id,
      categoria: categoria,
      pergunta: pergunta,
      alternativas: alternativasEmbaralhadas,
      respostaCorreta: respostaCorreta,
    );
  }
}