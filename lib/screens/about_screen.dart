import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sobre o Projeto'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Card sobre o Aplicativo
            _buildInfoCard(
              context: context,
              title: 'O Aplicativo',
              children: [
                Text(
                  'Este aplicativo didático multiplataforma foi desenvolvido para auxiliar nos estudos de Eletrônica de Potência. O projeto consiste na migração, modernização e expansão de um trabalho predecessor, adicionando novas funcionalidades e tornando-o acessível em múltiplas plataformas.',
                  style: textTheme.bodyLarge,
                  textAlign: TextAlign.justify,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Card de Desenvolvimento
            _buildInfoCard(
              context: context,
              title: 'Desenvolvimento',
              children: [
                // Seção para o Leonardo
                Text(
                  'Versão Atual (Flutter)',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text('Leonardo Carreira Costa', style: textTheme.bodyLarge),
                Text(
                  'Responsável pela migração para Flutter, reengenharia da interface e implementação do quiz, como parte de seu Trabalho de Conclusão de Curso em 2025.',
                  style: textTheme.bodyMedium,
                ),
                
                const Divider(height: 24, thickness: 0.5),

                // Seção para o Gustavo
                Text(
                  'Versão Original (Java/Android)',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text('Gustavo Henrique Tostes', style: textTheme.bodyLarge),
                Text(
                  'Desenvolvedor da base conceitual e da primeira versão do aplicativo, como parte de seu Trabalho de Conclusão de Curso em 2024.',
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Card sobre a Orientação
            _buildInfoCard(
              context: context,
              title: 'Orientação',
              children: [
                Text('Profa. Dra. Silvia Costa Ferreira', style: textTheme.titleMedium),
                Text('Departamento de Automática - UFLA', style: textTheme.bodyMedium),
              ],
            ),
            const SizedBox(height: 32),
            
            // Logo da UFLA no final
            Center(
              child: Image.asset(
                'assets/logo_ufla_transparente.png',
                height: 50,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({required BuildContext context, required String title, required List<Widget> children}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const Divider(height: 16, thickness: 1),
            ...children,
          ],
        ),
      ),
    );
  }
}