import 'package:flutter/material.dart';

import '../models/ocorrencia.dart';
import '../services/ocorrencia_service.dart';
import '../widgets/filtro_ocorrencias.dart';
import '../widgets/ocorrencia_card.dart';
import 'cadastro_screen.dart';
import 'detalhes_screen.dart';

/// Tela inicial com resumo, busca, filtros e registros da comunidade.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.service});

  /// Permite substituir o serviço nos testes.
  final OcorrenciaService? service;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final OcorrenciaService _service = widget.service ?? OcorrenciaService();

  List<Ocorrencia> _ocorrencias = [];
  bool _carregando = true;
  String? _erro;

  String _busca = '';
  CategoriaOcorrencia? _categoria;
  StatusOcorrencia? _status;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final lista = await _service.listar();
      if (!mounted) return;
      setState(() {
        _ocorrencias = lista;
        _carregando = false;
      });
    } on OcorrenciaServiceException catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = e.mensagem;
        _carregando = false;
      });
    }
  }

  List<Ocorrencia> get _filtradas {
    final termo = _busca.trim().toLowerCase();

    return _ocorrencias.where((ocorrencia) {
      final bateBusca =
          termo.isEmpty ||
          ocorrencia.descricao.toLowerCase().contains(termo) ||
          ocorrencia.categoria.rotulo.toLowerCase().contains(termo);
      final bateCategoria =
          _categoria == null || ocorrencia.categoria == _categoria;
      final bateStatus = _status == null || ocorrencia.status == _status;
      return bateBusca && bateCategoria && bateStatus;
    }).toList();
  }

  Future<void> _abrirDetalhes(Ocorrencia ocorrencia) async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DetalhesScreen(
          ocorrencia: ocorrencia,
          onEditar: () async {
            final atualizou = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    CadastroScreen(service: _service, ocorrencia: ocorrencia),
              ),
            );

            // Ao editar, fecha também os detalhes e sinaliza a Home para recarregar.
            if (atualizou == true && mounted) {
              Navigator.pop(context, true);
            }
          },
        ),
      ),
    );

    if (resultado == true && mounted) {
      await _carregar();
      if (!mounted) return;
      _mostrarMensagem('Ocorrência atualizada com sucesso.');
    }
  }

  Future<void> _abrirCadastro() async {
    final cadastrou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CadastroScreen(service: _service)),
    );

    if (cadastrou == true && mounted) {
      await _carregar();
      if (!mounted) return;
      _mostrarMensagem('Ocorrência registrada com sucesso.');
    }
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensagem)));
  }

  @override
  Widget build(BuildContext context) {
    final lista = _filtradas;
    final abertas = _ocorrencias
        .where((o) => o.status != StatusOcorrencia.resolvida)
        .length;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFDDEEEA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.near_me_outlined,
                color: Color(0xFF176B65),
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alerta Bairro',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                ),
                Text(
                  'MONITORAMENTO COMUNITÁRIO',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF71817D),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Atualizar ocorrências',
            icon: const Icon(Icons.refresh),
            onPressed: _carregando ? null : _carregar,
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _carregando ? null : _abrirCadastro,
        icon: const Icon(Icons.add),
        label: const Text('Registrar ocorrência'),
      ),
      body: RefreshIndicator(
        onRefresh: _carregar,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 104),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _CabecalhoResumo(
                      total: _ocorrencias.length,
                      abertas: abertas,
                    ),
                    const _AvisoEmergencia(),
                    FiltroOcorrencias(
                      categoriaSelecionada: _categoria,
                      statusSelecionado: _status,
                      onBuscaAlterada: (valor) =>
                          setState(() => _busca = valor),
                      onCategoriaAlterada: (valor) =>
                          setState(() => _categoria = valor),
                      onStatusAlterado: (valor) =>
                          setState(() => _status = valor),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Ocorrências recentes',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          Text(
                            '${lista.length} ${lista.length == 1 ? 'registro' : 'registros'}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: const Color(0xFF71817D)),
                          ),
                        ],
                      ),
                    ),
                    if (_carregando)
                      const SizedBox(
                        height: 170,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_erro != null)
                      _EstadoErro(
                        mensagem: _erro!,
                        onTentarNovamente: _carregar,
                      )
                    else if (_ocorrencias.isEmpty)
                      const _EstadoVazio(
                        icone: Icons.inbox_outlined,
                        titulo: 'Nenhuma ocorrência registrada',
                        detalhe: 'Ainda não há registros. Você pode ser a primeira pessoa a informar um risco na sua região.',
                      )
                    else if (lista.isEmpty)
                      const _EstadoVazio(
                        icone: Icons.search_off,
                        titulo: 'Nenhum resultado',
                        detalhe: 'Tente mudar a busca ou os filtros.',
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            for (final ocorrencia in lista)
                              OcorrenciaCard(
                                ocorrencia: ocorrencia,
                                onTap: () => _abrirDetalhes(ocorrencia),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CabecalhoResumo extends StatelessWidget {
  const _CabecalhoResumo({required this.total, required this.abertas});

  final int total;
  final int abertas;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF176B65), Color(0xFF24564F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.shield_outlined,
                color: Colors.white70,
                size: 19,
              ),
              const SizedBox(width: 8),
              Text(
                'INFORMAÇÃO QUE PROTEGE',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white70,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Sua comunidade,\nmais preparada.',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              height: 1.08,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Consulte e compartilhe informações sobre riscos no bairro.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.86),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _IndicadorResumo(rotulo: 'REGISTROS', valor: '$total'),
              _IndicadorResumo(rotulo: 'EM ACOMPANHAMENTO', valor: '$abertas'),
            ],
          ),
        ],
      ),
    );
  }
}

class _IndicadorResumo extends StatelessWidget {
  const _IndicadorResumo({required this.rotulo, required this.valor});

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.86)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            valor,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            rotulo,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 9,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AvisoEmergencia extends StatelessWidget {
  const _AvisoEmergencia();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF2D9B9)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Color(0xFF8B5A24), size: 19),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Os registros são colaborativos e não oficiais. Em emergência, ligue 199 (Defesa Civil) ou 193 (Bombeiros).',
              style: TextStyle(
                color: Color(0xFF754A1C),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EstadoVazio extends StatelessWidget {
  const _EstadoVazio({
    required this.icone,
    required this.titulo,
    required this.detalhe,
  });

  final IconData icone;
  final String titulo;
  final String detalhe;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 44),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 66,
            height: 66,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F0ED),
              shape: BoxShape.circle,
            ),
            child: Icon(icone, size: 30, color: const Color(0xFF52746D)),
          ),
          const SizedBox(height: 14),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: tema.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            detalhe,
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF71817D),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _EstadoErro extends StatelessWidget {
  const _EstadoErro({required this.mensagem, required this.onTentarNovamente});

  final String mensagem;
  final VoidCallback onTentarNovamente;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 44),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off_outlined, size: 48, color: cores.error),
          const SizedBox(height: 12),
          Text(mensagem, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: onTentarNovamente,
            icon: const Icon(Icons.refresh),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}
