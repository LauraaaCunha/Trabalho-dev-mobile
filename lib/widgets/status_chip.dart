import 'package:flutter/material.dart';

import '../models/ocorrencia.dart';

/// Selo colorido com o status da ocorrência.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final StatusOcorrencia status;

  Color get _cor => switch (status) {
    StatusOcorrencia.aberta => Colors.red.shade700,
    StatusOcorrencia.emVerificacao => Colors.orange.shade800,
    StatusOcorrencia.resolvida => Colors.green.shade700,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _cor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.rotulo,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
