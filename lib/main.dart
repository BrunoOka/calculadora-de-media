import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora de Média',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const MediaPage(),
    );
  }
}

class MediaPage extends StatefulWidget {
  const MediaPage({super.key});

  @override
  State<MediaPage> createState() => _MediaPageState();
}

class _MediaPageState extends State<MediaPage> {
  final _formKey = GlobalKey<FormState>();

  // Quatro controladores, um para cada nota
  final List<TextEditingController> _controllers =
      List.generate(4, (_) => TextEditingController());

  double? _media;
  String _conceito = '';
  String _mensagem = '';
  Color _cor = Colors.indigo;

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  // Validação de cada campo
  String? _validarNota(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Informe a nota';
    }
    final nota = double.tryParse(valor.replaceAll(',', '.'));
    if (nota == null) {
      return 'Digite apenas números';
    }
    if (nota < 0 || nota > 10) {
      return 'A nota deve estar entre 0 e 10';
    }
    return null;
  }

  void _calcularMedia() {
    // Valida todos os campos antes de calcular
    if (!_formKey.currentState!.validate()) {
      setState(() {
        _media = null;
        _conceito = '';
        _mensagem = '';
      });
      return;
    }

    final notas = _controllers
        .map((c) => double.parse(c.text.replaceAll(',', '.')))
        .toList();

    final media = notas.reduce((a, b) => a + b) / notas.length;

    String conceito;
    String mensagem;
    Color cor;

    if (media == 5) {
      conceito = 'R';
      mensagem = 'Você ficou com R. Precisa estudar muito!';
      cor = Colors.red;
    } else if (media >= 6 && media <= 8) {
      conceito = 'B';
      mensagem = 'Você ficou com B. Precisa estudar um pouco mais!';
      cor = Colors.orange;
    } else if (media >= 9 && media <= 10) {
      conceito = 'MB';
      mensagem = 'Você ficou com MB. Foi aprovado com excelência!';
      cor = Colors.green;
    } else {
      // Média abaixo de 5 ou entre 5 e 6 (faixas não previstas na tabela)
      conceito = 'I';
      mensagem = 'Você ficou com I. Precisa estudar muito mais';
      cor = Colors.grey;
    }

    setState(() {
      _media = media;
      _conceito = conceito;
      _mensagem = mensagem;
      _cor = cor;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora de Média'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Informe as quatro notas (0 a 10)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                for (int i = 0; i < 4; i++) ...[
                  TextFormField(
                    controller: _controllers[i],
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction:
                        i == 3 ? TextInputAction.done : TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Nota ${i + 1}',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.edit_note),
                    ),
                    validator: _validarNota,
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _calcularMedia,
                  icon: const Icon(Icons.calculate),
                  label: const Text('Calcular Média'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
                const SizedBox(height: 24),
                if (_media != null) _buildResultado(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultado() {
    return Card(
      color: _cor.withAlpha(30),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Média: ${_media!.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Conceito: $_conceito',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _cor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _mensagem,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}