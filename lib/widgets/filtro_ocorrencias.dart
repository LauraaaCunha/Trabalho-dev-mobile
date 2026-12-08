import 'package:flutter/material.dart';

import '../models/ocorrencia.dart';

/// Campo de busca e filtros de categoria e status.
/// Não guarda estado: a tela pai decide o que fazer quando algo muda.
class FiltroOcorrencias extends StatelessWidget {
  const FiltroOcorrencias({
    super.key,
    required this.categoriaSelecionada,
    required this.statusSelecionado,
    required this.onBuscaAlterada,
    required this.onCategoriaAlterada,
    required this.onStatusAlterado,
  });

  /// Nulo significa "todas".
  final CategoriaOcorrencia? categoriaSelecionada;

  /// Nulo significa "todos".
  final StatusOcorrencia? statusSelecionado;

  final ValueChanged<String> onBuscaAlterada;
  final ValueChanged<CategoriaOcorrencia?> onCategoriaAlterada;
  final ValueChanged<StatusOcorrencia?> onStatusAlterado;

  @override
  Widget build(BuildContext context) {
    final rotulo = Theme.of(context).textTheme.labelLarge;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            onChanged: onBuscaAlterada,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Buscar por descrição ou categoria',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 12),
          Text('Categoria', style: rotulo),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                visualDensity: VisualDensity.compact,
                label: const Text('Todas'),
                selected: categoriaSelecionada == null,
                onSelected: (_) => onCategoriaAlterada(null),
              ),
              for (final categoria in CategoriaOcorrencia.values)
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(categoria.rotulo),
                  selected: categoriaSelecionada == categoria,
                  onSelected: (_) => onCategoriaAlterada(categoria),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Status', style: rotulo),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                visualDensity: VisualDensity.compact,
                label: const Text('Todos'),
                selected: statusSelecionado == null,
                onSelected: (_) => onStatusAlterado(null),
              ),
              for (final status in StatusOcorrencia.values)
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(status.rotulo),
                  selected: statusSelecionado == status,
                  onSelected: (_) => onStatusAlterado(status),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
