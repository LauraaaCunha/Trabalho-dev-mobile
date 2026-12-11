import 'package:flutter/material.dart';

import '../models/analise_ia.dart';
import '../models/ocorrencia.dart';
import '../services/ia_service.dart';
import '../services/ocorrencia_service.dart';
import '../widgets/sugestao_ia_card.dart';

import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// Formulário usado tanto para criar quanto para editar uma ocorrência.
class CadastroScreen extends StatefulWidget {
  const CadastroScreen({
    super.key,
    this.service,
    this.iaService,
    this.ocorrencia,
  });

  final OcorrenciaService? service;
  final IaService? iaService;

  /// Quando preenchido, o formulário abre em modo de edição.
  final Ocorrencia? ocorrencia;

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
  StatusOcorrencia _status = StatusOcorrencia.aberta;
  bool _salvando = false;

  // Estado da análise por IA.
  bool _analisando = false;
  AnaliseIA? _analise;
  String? _descricaoAnalisada;
  String? _erroIa;
  bool _sugestaoAplicada = false;
  Prioridade? _prioridade;
  String? _resumo;

  bool get _modoEdicao => widget.ocorrencia != null;

  bool _obtendoLocalizacao = false;

  Future<void> _obterLocalizacaoAtual() async {
    setState(() => _obtendoLocalizacao = true);

    try {
      bool servicoAtivo = await Geolocator.isLocationServiceEnabled();

      if (!servicoAtivo) {
        throw Exception('Ative a localização do dispositivo.');
      }

      LocationPermission permissao = await Geolocator.checkPermission();

      if (permissao == LocationPermission.denied) {
        permissao = await Geolocator.requestPermission();
      }

      if (permissao == LocationPermission.denied ||
          permissao == LocationPermission.deniedForever) {
        throw Exception('Permissão de localização não concedida.');
      }

      final posicao = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      if (!mounted) return;

      setState(() {
        _latitudeController.text = posicao.latitude.toStringAsFixed(6);

        _longitudeController.text = posicao.longitude.toStringAsFixed(6);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Localização preenchida com sucesso!')),
      );
    } on TimeoutException {
      _mostrarErroLocalizacao('Não foi possível obter a localização a tempo.');
    } catch (e) {
      _mostrarErroLocalizacao(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _obtendoLocalizacao = false);
      }
    }
  }

  void _mostrarErroLocalizacao(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    final existente = widget.ocorrencia;
    if (existente != null) {
      _descricaoController.text = existente.descricao;
      _latitudeController.text = existente.latitude?.toString() ?? '';
      _longitudeController.text = existente.longitude?.toString() ?? '';
      _categoria = existente.categoria;
      _status = existente.status;
      _prioridade = existente.prioridade;
      _resumo = existente.resumo;
    }
  }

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

  void _descricaoMudou(String _) {
    final desatualizada =
        _analise != null &&
        _descricaoController.text.trim() != _descricaoAnalisada;

    setState(() {
      _erroIa = null;
      if (desatualizada) _limparSugestao();
    });
  }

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

  void _descartarSugestao() {
    setState(_limparSugestao);
  }

  // ---------- Confirmação e gravação ----------

  Future<bool?> _confirmarSalvamento() {
    final titulo = _modoEdicao ? 'Salvar alterações?' : 'Registrar ocorrência?';
    final conteudo = _modoEdicao
        ? 'As informações atualizadas ficarão disponíveis para a comunidade.'
        : 'Ela ficará visível para toda a comunidade. Confira se as informações estão corretas.';
    final acao = _modoEdicao ? 'Salvar alterações' : 'Confirmar';

    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(titulo),
        content: Text(conteudo),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_modoEdicao ? 'Continuar editando' : 'Revisar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(acao),
          ),
        ],
      ),
    );
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final confirmou = await _confirmarSalvamento();
    if (confirmou != true || !mounted) return;

    final existente = widget.ocorrencia;
    final ocorrencia = Ocorrencia(
      id: existente?.id,
      descricao: _descricaoController.text.trim(),
      categoria: _categoria!,
      latitude: _lerNumero(_latitudeController.text),
      longitude: _lerNumero(_longitudeController.text),
      data: existente?.data ?? DateTime.now(),
      status: _status,
      prioridade: _prioridade,
      resumo: _resumo,
    );

    setState(() => _salvando = true);
    try {
      if (_modoEdicao) {
        await _service.atualizar(ocorrencia);
      } else {
        await _service.cadastrar(ocorrencia);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } on OcorrenciaServiceException catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      final cores = Theme.of(context).colorScheme;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: cores.error,
          content: Text(
            'Não foi possível ${_modoEdicao ? 'atualizar' : 'salvar'}: ${e.mensagem}',
            style: TextStyle(color: cores.onError),
          ),
        ),
      );
    }
  }

  // ---------- Componentes visuais ----------

  Widget _construirAvisoErroIa(ColorScheme cores) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: cores.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        'A análise automática não está disponível agora. $_erroIa\n'
        'Você pode escolher a categoria manualmente e continuar.',
        style: TextStyle(color: cores.onErrorContainer, height: 1.4),
      ),
    );
  }

  Widget _tituloSecao(String titulo, String descricao) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 3),
          Text(
            descricao,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: const Color(0xFF71817D), height: 1.4),
          ),
        ],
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
      appBar: AppBar(
        title: Text(_modoEdicao ? 'Editar ocorrência' : 'Nova ocorrência'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF176B65),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.campaign_outlined,
                          color: Colors.white70,
                          size: 25,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _modoEdicao
                              ? 'Mantenha a comunidade informada.'
                              : 'Compartilhe o que está acontecendo.',
                          style: tema.textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _modoEdicao
                              ? 'Revise os dados e salve as informações atualizadas.'
                              : 'Descreva o risco com clareza. Evite informar dados pessoais.',
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.86),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _CartaoFormulario(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _tituloSecao(
                          'Descrição',
                          'Explique o que aconteceu e, se possível, indique o local.',
                        ),
                        TextFormField(
                          controller: _descricaoController,
                          enabled: !_salvando && !_analisando,
                          maxLines: 4,
                          maxLength: 500,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: _descricaoMudou,
                          decoration: const InputDecoration(
                            hintText: 'Ex.: rua alagada perto da escola...',
                            alignLabelWithHint: true,
                          ),
                          validator: _validarDescricao,
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            onPressed: podeAnalisar ? _analisarComIa : null,
                            icon: _analisando
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.auto_awesome_outlined),
                            label: Text(
                              _analisando ? 'Analisando...' : 'Analisar com IA',
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Opcional. A IA apenas sugere uma classificação; você revisa e decide se aplica.',
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF71817D),
                            height: 1.4,
                          ),
                        ),
                        if (_erroIa != null)
                          _construirAvisoErroIa(tema.colorScheme),
                        if (_analise != null)
                          SugestaoIaCard(
                            analise: _analise!,
                            aplicada: _sugestaoAplicada,
                            onAplicar: _aplicarSugestao,
                            onDescartar: _descartarSugestao,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _CartaoFormulario(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _tituloSecao(
                          'Classificação',
                          'Selecione o tipo de ocorrência.',
                        ),
                        DropdownButtonFormField<CategoriaOcorrencia>(
                          key: ValueKey(_categoria),
                          initialValue: _categoria,
                          decoration: const InputDecoration(
                            labelText: 'Categoria',
                          ),
                          items: CategoriaOcorrencia.values
                              .map(
                                (categoria) => DropdownMenuItem(
                                  value: categoria,
                                  child: Text(categoria.rotulo),
                                ),
                              )
                              .toList(),
                          onChanged: _salvando || _analisando
                              ? null
                              : (valor) => setState(() => _categoria = valor),
                          validator: _validarCategoria,
                        ),
                        if (_modoEdicao) ...[
                          const SizedBox(height: 16),
                          DropdownButtonFormField<StatusOcorrencia>(
                            key: ValueKey(_status),
                            initialValue: _status,
                            decoration: const InputDecoration(
                              labelText: 'Situação do registro',
                            ),
                            items: StatusOcorrencia.values
                                .map(
                                  (status) => DropdownMenuItem(
                                    value: status,
                                    child: Text(status.rotulo),
                                  ),
                                )
                                .toList(),
                            onChanged: _salvando
                                ? null
                                : (valor) {
                                    if (valor != null) {
                                      setState(() => _status = valor);
                                    }
                                  },
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _CartaoFormulario(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _tituloSecao(
                          'Localização',
                          'Opcional. Informe as coordenadas se souber onde ocorreu.',
                        ),

                        OutlinedButton.icon(
                          onPressed: _salvando || _obtendoLocalizacao
                              ? null
                              : _obterLocalizacaoAtual,
                          icon: _obtendoLocalizacao
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.my_location),
                          label: Text(
                            _obtendoLocalizacao
                                ? 'Obtendo localização...'
                                : 'Usar minha localização atual',
                          ),
                        ),
                        const SizedBox(height: 16),

                        LayoutBuilder(
                          builder: (context, constraints) {
                            final latitude = TextFormField(
                              controller: _latitudeController,
                              enabled: !_salvando,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                    signed: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: 'Latitude',
                                hintText: '-30.0346',
                              ),
                              validator: _validarLatitude,
                            );
                            final longitude = TextFormField(
                              controller: _longitudeController,
                              enabled: !_salvando,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                    signed: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: 'Longitude',
                                hintText: '-51.2177',
                              ),
                              validator: _validarLongitude,
                            );

                            if (constraints.maxWidth < 420) {
                              return Column(
                                children: [
                                  latitude,
                                  const SizedBox(height: 12),
                                  longitude,
                                ],
                              );
                            }
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: latitude),
                                const SizedBox(width: 12),
                                Expanded(child: longitude),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _salvando || _analisando ? null : _salvar,
                    icon: _salvando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      _salvando
                          ? (_modoEdicao ? 'Atualizando...' : 'Salvando...')
                          : (_modoEdicao
                                ? 'Salvar alterações'
                                : 'Registrar ocorrência'),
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

class _CartaoFormulario extends StatelessWidget {
  const _CartaoFormulario({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2EAE7)),
      ),
      child: child,
    );
  }
}
