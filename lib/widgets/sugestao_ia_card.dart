import 'package:flutter/material.dart';

import '../models/analise_ia.dart';

/// Mostra a sugestão da IA e deixa o usuário aplicar ou descartar.
/// Não guarda estado: avisa a tela pai pelos callbacks.
class SugestaoIaCard extends StatelessWidget {
  const SugestaoIaCard({
    super.key,
    required this.analise,
    required this.aplicada,
    required this.onAplicar,
    required this.onDescartar,
  });

  final AnaliseIA analise;

  /// Verdadeiro depois que o usuário aplicou a sugestão ao formulário.
  final bool aplicada;

  final VoidCallback onAplicar;
  final VoidCallback onDescartar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;

    return Card(
      color: cores.secondaryContainer,
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: cores.onSecondaryContainer),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.auto_awesome,
                    size: 18,
                    color: cores.onSecondaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Sugestão da IA',
                    style: tema.textTheme.titleSmall?.copyWith(
                      color: cores.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Gerada automaticamente: pode conter erros e não é uma '
                'avaliação oficial.',
              ),
              const SizedBox(height: 12),
              _Linha(
                rotulo: 'Categoria',
                valor: analise.categoriaSugerida.rotulo,
              ),
              _Linha(
                rotulo: 'Prioridade',
                valor: analise.prioridadeSugerida.rotulo,
              ),
              _Linha(rotulo: 'Resumo', valor: analise.resumo),
              _Linha(rotulo: 'Justificativa', valor: analise.justificativa),
              const SizedBox(height: 4),
              if (aplicada)
                Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 18,
                      color: cores.onSecondaryContainer,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Sugestão aplicada ao formulário. '
                        'Você ainda pode ajustar a categoria.',
                      ),
                    ),
                    TextButton(
                      onPressed: onDescartar,
                      child: const Text('Desfazer'),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    FilledButton.tonal(
                      onPressed: onAplicar,
                      child: const Text('Aplicar sugestão'),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: onDescartar,
                      child: const Text('Descartar'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Um rótulo pequeno com o valor logo abaixo. Some se o valor for vazio.
class _Linha extends StatelessWidget {
  const _Linha({required this.rotulo, required this.valor});

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    if (valor.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rotulo,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(valor),
        ],
      ),
    );
  }
}
