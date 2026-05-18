import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/quiz_controller.dart';
import 'resultado_screen.dart';
import '../models/question.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<QuizController>(
      builder: (context, controller, child) {
        final theme = Theme.of(context);
        final questao = controller.questaoAtual;
        final alternativaSelecionada = controller.respostaSelecionadaAtual;
        
        return Scaffold(
          appBar: AppBar(
            title: const Text('Quiz Didático'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Questão ${controller.numeroQuestaoAtual} de ${controller.totalQuestoes}',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const Divider(height: 20),
                
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      questao.pergunta,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                ...questao.alternativas.map((alternativa) {
                  bool isSelected = alternativa == alternativaSelecionada;
                  
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: ElevatedButton(
                      onPressed: () => controller.responderQuestao(alternativa),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSelected ? theme.colorScheme.primary.withOpacity(0.8) : theme.colorScheme.surface,
                        foregroundColor: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
                        elevation: isSelected ? 8 : 2,
                      ),
                      child: Text(alternativa, textAlign: TextAlign.center),
                    ),
                  );
                }).toList(),

                const Spacer(),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: controller.podeVoltar ? controller.voltarQuestao : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade400,
                          foregroundColor: Colors.black,
                        ),
                        child: const Text('Anterior'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (controller.podeFinalizar) {
  final resultado = controller.finalizarQuiz();

  Navigator.of(context).pushReplacement(
    MaterialPageRoute(
      builder: (context) => ResultadoScreen(
        acertos: resultado['acertos']!,
        erros: resultado['erros']!,
        total: controller.totalQuestoes,
        questoes: resultado['questoes'] as List<Question>,
        respostasDoUsuario: resultado['respostasDoUsuario'] as Map<int, String>,
      ),
    ),
  );
} else if (controller.podeAvancar) {
                            controller.avancarQuestao();
                          }
                        },
                        child: Text(
                          controller.numeroQuestaoAtual == controller.totalQuestoes ? 'Finalizar Quiz' : 'Próxima',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }
}