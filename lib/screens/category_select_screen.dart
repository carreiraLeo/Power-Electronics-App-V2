import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/quiz_controller.dart';
import '../services/quiz_service.dart';
import 'quiz_screen.dart';

extension StringCasingExtension on String {
  String toCapitalized() => length > 0 ?'${this[0].toUpperCase()}${substring(1).toLowerCase()}':'';
}

class CategorySelectScreen extends StatefulWidget {
  const CategorySelectScreen({super.key});

  @override
  State<CategorySelectScreen> createState() => _CategorySelectScreenState();
}

class _CategorySelectScreenState extends State<CategorySelectScreen> {
  final _service = QuizService();
  
  List<String> _categoriasDisponiveis = [];
  Set<String> _selectedCategories = {}; 
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarCategorias();
  }

  Future<void> _carregarCategorias() async {
    final categorias = await _service.buscarTodasAsCategorias();
    if (mounted) {
      setState(() {
        _categoriasDisponiveis = categorias;
        _isLoading = false;
      });
    }
  }

  void _iniciarQuiz() async {
    if (_selectedCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecione pelo menos uma categoria.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    
    final categoriasConcatenadas = _selectedCategories.join(',');
    
    final questoes = await _service.carregarEPrepararQuiz(categoriasConcatenadas);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (questoes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nenhuma questão encontrada com as categorias selecionadas.')),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ChangeNotifierProvider(
          create: (context) => QuizController(questoes),
          child: const QuizScreen(),
        ),
      ),
    );
  }

  void _toggleCategory(String categoria) {
    setState(() {
      if (_selectedCategories.contains(categoria)) {
        _selectedCategories.remove(categoria);
      } else {
        _selectedCategories.add(categoria);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Selecione as Categorias'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Escolha uma ou mais categorias para o quiz:',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Expanded(
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 8.0,
                        runSpacing: 8.0,
                        children: _categoriasDisponiveis.map((categoria) {
                          final nomeExibicao = categoria.toCapitalized();
                          final isSelected = _selectedCategories.contains(categoria);

                          return FilterChip(
                            label: Text(nomeExibicao),
                            selected: isSelected,
                            onSelected: (selected) {
                              _toggleCategory(categoria);
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ),
            
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: _isLoading || _selectedCategories.isEmpty ? null : _iniciarQuiz,
              child: Text(_selectedCategories.isEmpty 
                  ? 'Selecione a(s) Categoria(s)' 
                  : 'Iniciar Quiz de 10 Questões com ${_selectedCategories.length} Categoria(s)'),
            ),
          ],
        ),
      ),
    );
  }
}