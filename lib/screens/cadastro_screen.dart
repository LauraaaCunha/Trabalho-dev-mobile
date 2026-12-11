import 'package:flutter/material.dart';

import '../models/analise_ia.dart';
import '../models/ocorrencia.dart';
import '../services/ia_service.dart';
import '../services/ocorrencia_service.dart';
import '../widgets/sugestao_ia_card.dart';

/// Formulário para registrar uma nova ocorrência.
/// Ao salvar com sucesso, fecha a tela devolvendo "true" para a Home.
class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key, this.service, this.iaService});

  /// Permitem trocar os services (usado nos testes). Se nulos, usa os reais.
  final OcorrenciaService? service;
  final IaService? iaService;

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descricaoController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

  late final OcorrenciaService _service = widget.service ?? OcorrenciaService();
  late final IaService _iaService = widget.iaService ?? IaService();

  CategoriaOcorrencia? _categoria;
  bool _salvando = false;

  // Estado da análise por IA
  bool _analisando = false;
  AnaliseIA? _analise;
  String? _descricaoAnalisada; // texto que foi enviado à IA
  String? _erroIa;
  bool _sugestaoAplicada = false;
  Prioridade? _prioridade; // só preenchida quando o usuário aplica a sugestão
  String? _resumo;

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

  // ---------- Inteligência artificial ----------

  /// Se o texto mudou depois da análise, a sugestão ficou desatualizada.
  void _descricaoMudou(String _) {
    final desatualizada =
        _analise != null &&
        _descricaoController.text.trim() != _descricaoAnalisada;

    setState(() {
      _erroIa = null;
      if (desatualizada) _limparSugestao();
    });
  }

  /// Zera tudo o que veio da IA. Deve ser chamado dentro de um setState.
  void _limparSugestao() {
    _analise = null;
    _descricaoAnalisada = null;
    _sugestaoAplicada = false;
    _prioridade = null;
    _resumo = null;
  }

  Future<void> _analisarComIa() async {
    final texto = _descricaoController.text.trim();

    setState(() {
      _analisando = true;
      _erroIa = null;
      _limparSugestao();
    });

    try {
      final resultado = await _iaService.analisar(texto);
      if (!mounted) return;
      setState(() {
        _analise = resultado;
        _descricaoAnalisada = texto;
        _analisando = false;
      });
    } on IaServiceException catch (e) {
      if (!mounted) return;
      setState(() {
        _erroIa = e.mensagem;
        _analisando = false;
      });
    }
  }

  /// O usuário aceitou: copia a sugestão para o formulário.
  void _aplicarSugestao() {
    final analise = _analise;
    if (analise == null) return;

    setState(() {
      _categoria = analise.categoriaSugerida;
      _prioridade = analise.prioridadeSugerida;
      _resumo = analise.resumo.isEmpty ? null : analise.resumo;
      _sugestaoAplicada = true;
    });
  }

  /// O usuário descartou (ou desfez): nada da IA vai para o registro.
  void _descartarSugestao() {
    setState(_limparSugestao);
  }

  // ---------- Salvamento ----------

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
      prioridade: _prioridade,
      resumo: _resumo,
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

  Widget _construirAvisoErroIa(ColorScheme cores) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cores.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'A análise automática não está disponível agora. $_erroIa\n'
        'Você pode escolher a categoria manualmente e registrar normalmente.',
        style: TextStyle(color: cores.onErrorContainer),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final podeAnalisar =
        !_salvando &&
        !_analisando &&
        _validarDescricao(_descricaoController.text) == null;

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
                    enabled: !_salvando && !_analisando,
                    maxLines: 4,
                    maxLength: 500,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: _descricaoMudou,
                    decoration: const InputDecoration(
                      labelText: 'Descrição',
                      hintText: 'O que está acontecendo? Onde?',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validarDescricao,
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: podeAnalisar ? _analisarComIa : null,
                    icon: _analisando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome),
                    label: Text(
                      _analisando ? 'Analisando...' : 'Analisar com IA',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Opcional. A IA só sugere: você revisa e decide antes de '
                    'registrar. Não inclua dados pessoais na descrição.',
                    style: tema.textTheme.bodySmall,
                  ),
                  if (_erroIa != null) _construirAvisoErroIa(tema.colorScheme),
                  if (_analise != null)
                    SugestaoIaCard(
                      analise: _analise!,
                      aplicada: _sugestaoAplicada,
                      onAplicar: _aplicarSugestao,
                      onDescartar: _descartarSugestao,
                    ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<CategoriaOcorrencia>(
                    // A key muda junto com o valor: assim o campo "enxerga"
                    // quando a categoria é alterada pela sugestão da IA.
                    key: ValueKey(_categoria),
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
                    style: tema.textTheme.titleSmall,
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
