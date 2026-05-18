import 'package:flutter/material.dart';
import '../models/question.dart';
import 'revisao_screen.dart'; 

class ResultadoScreen extends StatelessWidget {
  final int acertos;
  final int erros;
  final int total;
  final List<Question> questoes; 
  final Map<int, String> respostasDoUsuario; 

  const ResultadoScreen({
    super.key, 
    required this.acertos, 
    required this.erros,
    required this.total,
    required this.questoes,
    required this.respostasDoUsuario,
  });

  @override
  Widget build(BuildContext context) {
    final double porcentagemAcerto = (acertos / total) * 100;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultado do Quiz'),
        automaticallyImplyLeading: false, 
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Parabéns, Quiz Finalizado!',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Text('Total de Questões: $total', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 10),
                      
                      Text('✅ Acertadas: $acertos', style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.bold,
                      )),
                      const SizedBox(height: 10),
                      
                      Text('❌ Erradas: $erros', style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.red.shade700,
                      )),
                      const SizedBox(height: 20),
                      
                      Text(
                        'Aproveitamento: ${porcentagemAcerto.toStringAsFixed(1)}%',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: theme.colorScheme.secondary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 50),
              
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => RevisaoScreen(
                        questoes: questoes,
                        respostasDoUsuario: respostasDoUsuario,
                      ),
                    ),
                  );
                },
                child: const Text('Revisar Questões'),
              ),
              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                   backgroundColor: Colors.grey.shade400,
                   foregroundColor: Colors.black,
                ),
                child: const Text('Voltar ao Início'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}