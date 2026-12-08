import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/ocorrencia.dart';
import 'categoria_avatar.dart';
import 'status_chip.dart';

/// Card de uma ocorrência na lista. Ao tocar, avisa a tela pai via [onTap].
class OcorrenciaCard extends StatelessWidget {
  const OcorrenciaCard({
    super.key,
    required this.ocorrencia,
    required this.onTap,
  });

  final Ocorrencia ocorrencia;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final data = DateFormat('dd/MM/yyyy HH:mm').format(ocorrencia.data);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CategoriaAvatar(categoria: ocorrencia.categoria),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ocorrencia.categoria.rotulo,
                      style: tema.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ocorrencia.descricao,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusChip(status: ocorrencia.status),
                        Text(data, style: tema.textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
