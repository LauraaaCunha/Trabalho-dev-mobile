import 'package:flutter/material.dart';

import '../models/ocorrencia.dart';

/// Busca e filtros controlados pela tela que contém a lista.
class FiltroOcorrencias extends StatelessWidget {
  const FiltroOcorrencias({
    super.key,
    required this.categoriaSelecionada,
    required this.statusSelecionado,
    required this.onBuscaAlterada,
    required this.onCategoriaAlterada,
    required this.onStatusAlterado,
  });

  final CategoriaOcorrencia? categoriaSelecionada;
  final StatusOcorrencia? statusSelecionado;
  final ValueChanged<String> onBuscaAlterada;
  final ValueChanged<CategoriaOcorrencia?> onCategoriaAlterada;
  final ValueChanged<StatusOcorrencia?> onStatusAlterado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 18, 16, 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2EAE7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Encontre uma ocorrência',
            style: tema.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            onChanged: onBuscaAlterada,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Buscar por descrição ou categoria',
              isDense: true,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'CATEGORIA',
            style: tema.textTheme.labelSmall?.copyWith(
              letterSpacing: 0.9,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF71817D),
            ),
          ),
          const SizedBox(height: 7),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FiltroChip(
                  rotulo: 'Todas',
                  selecionado: categoriaSelecionada == null,
                  onTap: () => onCategoriaAlterada(null),
                ),
                const SizedBox(width: 7),
                for (final categoria in CategoriaOcorrencia.values) ...[
                  _FiltroChip(
                    rotulo: categoria.rotulo,
                    selecionado: categoriaSelecionada == categoria,
                    onTap: () => onCategoriaAlterada(categoria),
                  ),
                  const SizedBox(width: 7),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'STATUS',
            style: tema.textTheme.labelSmall?.copyWith(
              letterSpacing: 0.9,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF71817D),
            ),
          ),
          const SizedBox(height: 7),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FiltroChip(
                  rotulo: 'Todos',
                  selecionado: statusSelecionado == null,
                  onTap: () => onStatusAlterado(null),
                ),
                const SizedBox(width: 7),
                for (final status in StatusOcorrencia.values) ...[
                  _FiltroChip(
                    rotulo: status.rotulo,
                    selecionado: statusSelecionado == status,
                    onTap: () => onStatusAlterado(status),
                  ),
                  const SizedBox(width: 7),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FiltroChip extends StatelessWidget {
  const _FiltroChip({
    required this.rotulo,
    required this.selecionado,
    required this.onTap,
  });

  final String rotulo;
  final bool selecionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      visualDensity: VisualDensity.compact,
      label: Text(rotulo),
      selected: selecionado,
      onSelected: (_) => onTap(),
      selectedColor: const Color(0xFFDDEEEA),
      backgroundColor: const Color(0xFFF4F7F6),
      side: BorderSide(
        color: selecionado ? const Color(0xFF9CC8BF) : const Color(0xFFE1E8E5),
      ),
      labelStyle: TextStyle(
        color: selecionado ? const Color(0xFF155D55) : const Color(0xFF52625E),
        fontWeight: selecionado ? FontWeight.w700 : FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    );
  }
}
