import 'package:flutter/material.dart';

import '../models/ocorrencia.dart';
import '../services/ocorrencia_service.dart';

/// Formulário para registrar uma nova ocorrência.
/// Ao salvar com sucesso, fecha a tela devolvendo "true" para a Home.
class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descricaoController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final OcorrenciaService _service = OcorrenciaService();

  CategoriaOcorrencia? _categoria;
  bool _salvando = false;

  @override
  void dispose() {
    _descricaoController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  // ---------- Validações ----------

  String? _validarDescricao(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) return 'Descreva a ocorrência.';
    if (texto.length < 10) {
      return 'Use pelo menos 10 caracteres para a descrição ser útil.';
    }
    return null;
  }

  String? _validarCategoria(CategoriaOcorrencia? valor) {
    if (valor == null) return 'Escolha uma categoria.';
    return null;
  }

  String? _validarLatitude(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) {
      // Campo opcional, mas se a longitude foi preenchida, a latitude também deve ser.
      return _longitudeController.text.trim().isEmpty
          ? null
          : 'Informe também a latitude.';
    }
    return _validarFaixa(texto, 90, 'A latitude');
  }

  String? _validarLongitude(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) {
      return _latitudeController.text.trim().isEmpty
          ? null
          : 'Informe também a longitude.';
    }
    return _validarFaixa(texto, 180, 'A longitude');
  }

  String? _validarFaixa(String texto, double limite, String nome) {
    final numero = _lerNumero(texto);
    if (numero == null) return 'Digite um número válido (ex.: -30.0346).';
    if (numero < -limite || numero > limite) {
      return '$nome deve estar entre -${limite.toInt()} e ${limite.toInt()}.';
    }
    return null;
  }

  /// Aceita vírgula ou ponto como separador decimal.
  double? _lerNumero(String? texto) {
    return double.tryParse((texto ?? '').trim().replaceAll(',', '.'));
  }

  // ---------- Ações ----------

  Future<bool?> _confirmarCadastro() {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Registrar ocorrência?'),
        content: const Text(
          'Ela ficará visível para toda a comunidade. '
          'Confira se as informações estão corretas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Revisar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  Future<void> _salvar() async {
    // 1. Valida todos os campos. Se algum falhar, mostra os erros e para.
    if (!_formKey.currentState!.validate()) return;

    // 2. Pede confirmação.
    final confirmou = await _confirmarCadastro();
    if (confirmou != true || !mounted) return;

    // 3. Monta o objeto. Os campos opcionais vazios viram null.
    final ocorrencia = Ocorrencia(
      descricao: _descricaoController.text.trim(),
      categoria: _categoria!, // o validator garante que não é nulo aqui
      latitude: _lerNumero(_latitudeController.text),
      longitude: _lerNumero(_longitudeController.text),
      data: DateTime.now(),
    );

    // 4. Envia para a API.
    setState(() => _salvando = true);
    try {
      await _service.cadastrar(ocorrencia);
      if (!mounted) return;
      Navigator.pop(context, true); // avisa a Home que deu certo
    } on OcorrenciaServiceException catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      final cores = Theme.of(context).colorScheme;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: cores.error,
          content: Text(
            'Não foi possível salvar: ${e.mensagem}',
            style: TextStyle(color: cores.onError),
          ),
        ),
      );
    }
  }

  // ---------- Interface ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar ocorrência')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _descricaoController,
                    enabled: !_salvando,
                    maxLines: 4,
                    maxLength: 500,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Descrição',
                      hintText: 'O que está acontecendo? Onde?',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validarDescricao,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<CategoriaOcorrencia>(
                    initialValue: _categoria,
                    decoration: const InputDecoration(
                      labelText: 'Categoria',
                      border: OutlineInputBorder(),
                    ),
                    items: CategoriaOcorrencia.values
                        .map(
                          (c) =>
                              DropdownMenuItem(value: c, child: Text(c.rotulo)),
                        )
                        .toList(),
                    onChanged: _salvando
                        ? null
                        : (valor) => setState(() => _categoria = valor),
                    validator: _validarCategoria,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Localização (opcional)',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  const Text('Se souber, informe as coordenadas do local.'),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _latitudeController,
                          enabled: !_salvando,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Latitude',
                            border: OutlineInputBorder(),
                          ),
                          validator: _validarLatitude,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _longitudeController,
                          enabled: !_salvando,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Longitude',
                            border: OutlineInputBorder(),
                          ),
                          validator: _validarLongitude,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _salvando ? null : _salvar,
                    icon: _salvando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      _salvando ? 'Salvando...' : 'Registrar ocorrência',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
