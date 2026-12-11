import 'package:flutter/material.dart';

import '../models/ocorrencia.dart';

/// Ícone da categoria com cor própria, mantendo a identidade visual do app.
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

  Color get _cor => switch (categoria) {
    CategoriaOcorrencia.alagamento => const Color(0xFF2879A8),
    CategoriaOcorrencia.deslizamento => const Color(0xFF987044),
    CategoriaOcorrencia.arvoreCaida => const Color(0xFF477D55),
    CategoriaOcorrencia.viaBloqueada => const Color(0xFF725E9B),
    CategoriaOcorrencia.danoTemporal => const Color(0xFFB96A34),
    CategoriaOcorrencia.outro => const Color(0xFF687A78),
  };

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: raio,
      backgroundColor: _cor.withValues(alpha: 0.12),
      child: Icon(_icone, color: _cor, size: raio),
    );
  }
}
