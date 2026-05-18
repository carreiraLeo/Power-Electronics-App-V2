import 'package:flutter/material.dart';
import '../models/question.dart';

class QuizController extends ChangeNotifier {
  final List<Question> _questoesDoQuiz;
  
  // Mapa para armazenar as respostas: Key(ID da Questão), Value(Alternativa Selecionada)
  final Map<int, String> _respostasDoUsuario = {};

  int _questaoAtualIndex = 0;
  bool _quizFinalizado = false;

  QuizController(this._questoesDoQuiz);

  // Getters Públicos
  int get totalQuestoes => _questoesDoQuiz.length;
  Question get questaoAtual => _questoesDoQuiz[_questaoAtualIndex];
  int get numeroQuestaoAtual => _questaoAtualIndex + 1;
  bool get quizFinalizado => _quizFinalizado;
  
  // Verifica qual alternativa o usuário selecionou para a questão atual
  String? get respostaSelecionadaAtual => _respostasDoUsuario[questaoAtual.id];

  // Regras de Navegação
  bool get podeVoltar => _questaoAtualIndex > 0;
  bool get podeAvancar {
    // Só pode avançar se a questão atual tiver sido respondida
    bool respondida = _respostasDoUsuario.containsKey(questaoAtual.id);
    
    // E se não for a última questão
    return respondida && (_questaoAtualIndex < totalQuestoes - 1);
  }
  
  // Regra para Finalizar
  bool get podeFinalizar {
    bool respondida = _respostasDoUsuario.containsKey(questaoAtual.id);
    return respondida && (_questaoAtualIndex == totalQuestoes - 1);
  }

  void responderQuestao(String alternativaSelecionada) {
    _respostasDoUsuario[questaoAtual.id] = alternativaSelecionada;
    notifyListeners(); 
  }

  void avancarQuestao() {
    if (podeAvancar) {
      _questaoAtualIndex++;
      notifyListeners();
    }
  }

  void voltarQuestao() {
    if (podeVoltar) {
      _questaoAtualIndex--;
      notifyListeners();
    }
  }

  Map<String, int> calcularResultado() {
    int acertos = 0;
    int erros = 0;

    for (final questao in _questoesDoQuiz) {
      final respostaDoUsuario = _respostasDoUsuario[questao.id];

      // Se a resposta está no mapa, verifica se está correta
      if (respostaDoUsuario != null) {
        if (respostaDoUsuario == questao.respostaCorreta) {
          acertos++;
        } else {
          erros++;
        }
      } else {
        // Questão não respondida, conta como erro
        erros++;
      }
    }
    _quizFinalizado = true;
    return {'acertos': acertos, 'erros': erros};
  }
  Map<String, dynamic> finalizarQuiz() {
  int acertos = 0;
  int erros = 0;

  for (final questao in _questoesDoQuiz) {
    final respostaDoUsuario = _respostasDoUsuario[questao.id];

    if (respostaDoUsuario != null) {
      if (respostaDoUsuario == questao.respostaCorreta) {
        acertos++;
      } else {
        erros++;
      }
    } else {
      erros++;
    }
  }

  _quizFinalizado = true;
  return {
    'acertos': acertos,
    'erros': erros,
    'questoes': List<Question>.from(_questoesDoQuiz),
    'respostasDoUsuario': _respostasDoUsuario, 
  };
}
}