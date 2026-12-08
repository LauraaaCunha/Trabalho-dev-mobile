import 'package:flutter/material.dart';

import '../models/ocorrencia.dart';

/// Círculo com o ícone da categoria da ocorrência.
class CategoriaAvatar extends StatelessWidget {
  const CategoriaAvatar({super.key, required this.categoria, this.raio = 22});

  final CategoriaOcorrencia categoria;
  final double raio;

  IconData get _icone => switch (categoria) {
    CategoriaOcorrencia.alagamento => Icons.water_drop,
    CategoriaOcorrencia.deslizamento => Icons.terrain,
    CategoriaOcorrencia.arvoreCaida => Icons.park,
    CategoriaOcorrencia.viaBloqueada => Icons.block,
    CategoriaOcorrencia.danoTemporal => Icons.thunderstorm,
    CategoriaOcorrencia.outro => Icons.report_problem,
  };

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: raio,
      backgroundColor: cores.primaryContainer,
      child: Icon(_icone, color: cores.onPrimaryContainer, size: raio),
    );
  }
}
