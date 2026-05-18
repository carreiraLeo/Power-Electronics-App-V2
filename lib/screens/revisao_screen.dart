import 'package:flutter/material.dart';
import '../models/question.dart'; 

class RevisaoScreen extends StatefulWidget {
  final List<Question> questoes;
  final Map<int, String> respostasDoUsuario;

  const RevisaoScreen({
    super.key,
    required this.questoes,
    required this.respostasDoUsuario,
  });

  @override
  State<RevisaoScreen> createState() => _RevisaoScreenState();
}

class _RevisaoScreenState extends State<RevisaoScreen> {
  int _questaoAtualIndex = 0;

  void _mudarQuestao(int delta) {
    setState(() {
      _questaoAtualIndex = (_questaoAtualIndex + delta).clamp(0, widget.questoes.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    if (widget.questoes.isEmpty) {
      return Scaffold(appBar: AppBar(title: const Text('Revisão')), body: const Center(child: Text('Nenhuma questão para revisar.')));
    }
    
    final questao = widget.questoes[_questaoAtualIndex];
    final respostaUsuario = widget.respostasDoUsuario[questao.id];
    final isCorreta = respostaUsuario == questao.respostaCorreta;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Revisão de Respostas'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Questão ${_questaoAtualIndex + 1} de ${widget.questoes.length}',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(height: 20),

            Card(
              color: isCorreta ? Colors.green.shade50 : Colors.red.shade50,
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
              final isRespostaCorreta = alternativa == questao.respostaCorreta;
              final isRespostaUsuario = alternativa == respostaUsuario;

              Color? corFundo;
              if (isRespostaCorreta) {
                corFundo = Colors.green.shade100;
              } else if (isRespostaUsuario) {
                corFundo = Colors.red.shade100;
              }

              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: corFundo ?? Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isRespostaCorreta ? Colors.green.shade700 : (isRespostaUsuario ? Colors.red.shade700 : Colors.grey.shade300),
                    width: isRespostaCorreta || isRespostaUsuario ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(alternativa, style: const TextStyle(fontSize: 16))),
                    
                    if (isRespostaCorreta) const Icon(Icons.check_circle, color: Colors.green),
                    
                    if (isRespostaUsuario && !isRespostaCorreta) Icon(Icons.cancel, color: Colors.red),
                  ],
                ),
              );
            }).toList(),

            const Spacer(),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _questaoAtualIndex > 0 ? () => _mudarQuestao(-1) : null,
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
                    onPressed: _questaoAtualIndex < widget.questoes.length - 1 ? () => _mudarQuestao(1) : null,
                    child: const Text('Próxima'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}