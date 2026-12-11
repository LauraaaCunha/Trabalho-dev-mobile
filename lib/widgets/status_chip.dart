import 'package:flutter/material.dart';

import '../models/ocorrencia.dart';

/// Rótulo compacto de status, com contraste legível e cores consistentes.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final StatusOcorrencia status;

  Color get _cor => switch (status) {
    StatusOcorrencia.aberta => const Color(0xFFB5473C),
    StatusOcorrencia.emVerificacao => const Color(0xFF99651F),
    StatusOcorrencia.resolvida => const Color(0xFF28734F),
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _cor.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: _cor.withValues(alpha: 0.18)),
      ),
      child: Text(
        status.rotulo,
        style: TextStyle(
          color: _cor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
