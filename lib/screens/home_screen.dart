import 'package:flutter/material.dart';

import '../models/ocorrencia.dart';
import '../services/ocorrencia_service.dart';
import '../widgets/filtro_ocorrencias.dart';
import '../widgets/ocorrencia_card.dart';
import 'cadastro_screen.dart';
import 'detalhes_screen.dart';

/// Tela inicial: lista as ocorrências, com busca e filtros.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.service});

  /// Permite trocar o service (usado nos testes). Se nulo, usa o real.
  final OcorrenciaService? service;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final OcorrenciaService _service = widget.service ?? OcorrenciaService();

  // Estado dos dados
  List<Ocorrencia> _ocorrencias = [];
  bool _carregando = true;
  String? _erro;

  // Estado da busca e dos filtros
  String _busca = '';
  CategoriaOcorrencia? _categoria;
  StatusOcorrencia? _status;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  /// Busca as ocorrências na API e atualiza a tela.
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

  /// Aplica a busca e os filtros sobre a lista completa.
  List<Ocorrencia> get _filtradas {
    final termo = _busca.trim().toLowerCase();

    return _ocorrencias.where((o) {
      final bateBusca =
          termo.isEmpty ||
          o.descricao.toLowerCase().contains(termo) ||
          o.categoria.rotulo.toLowerCase().contains(termo);
      final bateCategoria = _categoria == null || o.categoria == _categoria;
      final bateStatus = _status == null || o.status == _status;
      return bateBusca && bateCategoria && bateStatus;
    }).toList();
  }

  void _abrirDetalhes(Ocorrencia ocorrencia) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetalhesScreen(ocorrencia: ocorrencia)),
    );
  }

  Future<void> _abrirCadastro() async {
    // A tela de cadastro devolve "true" quando uma ocorrência foi salva.
    final cadastrou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CadastroScreen(service: _service)),
    );

    if (cadastrou == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ocorrência registrada com sucesso!')),
      );
      _carregar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerta Bairro'),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            icon: const Icon(Icons.refresh),
            onPressed: _carregando ? null : _carregar,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirCadastro,
        icon: const Icon(Icons.add),
        label: const Text('Registrar'),
      ),
      body: Column(
        children: [
          const _AvisoNaoOficial(),
          FiltroOcorrencias(
            categoriaSelecionada: _categoria,
            statusSelecionado: _status,
            onBuscaAlterada: (valor) => setState(() => _busca = valor),
            onCategoriaAlterada: (valor) => setState(() => _categoria = valor),
            onStatusAlterado: (valor) => setState(() => _status = valor),
          ),
          Expanded(child: _construirCorpo()),
        ],
      ),
    );
  }

  /// Escolhe o que mostrar: carregando, erro, lista vazia ou a lista.
  Widget _construirCorpo() {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_erro != null) {
      return _EstadoErro(mensagem: _erro!, onTentarNovamente: _carregar);
    }

    if (_ocorrencias.isEmpty) {
      return const _EstadoVazio(
        icone: Icons.inbox_outlined,
        titulo: 'Nenhuma ocorrência registrada',
        detalhe: 'Seja o primeiro a registrar uma ocorrência no seu bairro.',
      );
    }

    final lista = _filtradas;
    if (lista.isEmpty) {
      return const _EstadoVazio(
        icone: Icons.search_off,
        titulo: 'Nenhum resultado',
        detalhe: 'Tente mudar a busca ou os filtros.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88), // espaço para o botão
      itemCount: lista.length,
      itemBuilder: (context, indice) {
        final ocorrencia = lista[indice];
        return OcorrenciaCard(
          ocorrencia: ocorrencia,
          onTap: () => _abrirDetalhes(ocorrencia),
        );
      },
    );
  }
}

/// Faixa fixa lembrando que o app não substitui a Defesa Civil.
class _AvisoNaoOficial extends StatelessWidget {
  const _AvisoNaoOficial();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.amber.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 18, color: Colors.brown.shade800),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Registros colaborativos e não oficiais. '
              'Em emergência, ligue 199 (Defesa Civil) ou 193 (Bombeiros).',
              style: TextStyle(fontSize: 12, color: Colors.brown.shade900),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mensagem para lista vazia ou busca sem resultado.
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            Text(titulo, style: tema.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(detalhe, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

/// Mensagem de erro com botão para tentar de novo.
class _EstadoErro extends StatelessWidget {
  const _EstadoErro({required this.mensagem, required this.onTentarNovamente});

  final String mensagem;
  final VoidCallback onTentarNovamente;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            Text(mensagem, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onTentarNovamente,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
