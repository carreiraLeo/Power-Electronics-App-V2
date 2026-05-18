import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/question.dart';

const int NUM_MAX_QUESTOES = 10;

class QuizService {

  Future<List<Question>> carregarEPrepararQuiz(String categoriasDesejadas) async {
    try {
      final String jsonString = await rootBundle.loadString('assets/quiz_data.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      
      List<Question> todasAsQuestoes = jsonList.map((json) => Question.fromJson(json)).toList();

      final List<String> categoriasSelecionadas = categoriasDesejadas
          .split(',')
          .map((c) => c.trim().toLowerCase())
          .toList();

      // Filtra por Múltiplas Categorias
      List<Question> questoesFiltradas = todasAsQuestoes
          .where((q) => categoriasSelecionadas.contains(q.categoria.toLowerCase()))
          .toList();

      // Seleção Aleatória das 10 Questões
      questoesFiltradas.shuffle(); 
      List<Question> questoesDoQuiz = questoesFiltradas.take(NUM_MAX_QUESTOES).toList();

      if (questoesDoQuiz.length < NUM_MAX_QUESTOES) {
        print("Aviso: Apenas ${questoesDoQuiz.length} questões encontradas.");
      }

      // Embaralhar as Alternativas de CADA Questão
      List<Question> quizPronto = questoesDoQuiz.map((questao) {
        return questao.embaralharAlternativas();
      }).toList();
      
      return quizPronto;

    } catch (e) {
      print("Erro ao carregar ou processar o JSON: $e");
      return [];
    }
  }
  Future<List<String>> buscarTodasAsCategorias() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/quiz_data.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      
      Set<String> categoriasUnicas = jsonList
          .map((json) => json['categoria'] as String)
          .where((c) => c.isNotEmpty)
          .toSet();
      
      return categoriasUnicas.toList();
    } catch (e) {
      print("Erro ao carregar categorias do JSON: $e");
      return [];
    }
  }
}