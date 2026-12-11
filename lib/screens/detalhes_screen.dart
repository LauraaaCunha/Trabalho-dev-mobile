import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/ocorrencia.dart';
import '../widgets/categoria_avatar.dart';
import '../widgets/status_chip.dart';

/// Mostra o registro selecionado e oferece acesso à edição.
class DetalhesScreen extends StatelessWidget {
  const DetalhesScreen({super.key, required this.ocorrencia, this.onEditar});

  final Ocorrencia ocorrencia;
  final Future<void> Function()? onEditar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final data = DateFormat("dd/MM/yyyy 'às' HH:mm").format(ocorrencia.data);
    final localizacao = ocorrencia.temLocalizacao
        ? 'Latitude: ${ocorrencia.latitude}\nLongitude: ${ocorrencia.longitude}'
        : 'Localização não informada.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da ocorrência'),
        actions: [
          if (onEditar != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton.filledTonal(
                tooltip: 'Editar ocorrência',
                onPressed: onEditar,
                icon: const Icon(Icons.edit_outlined),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFE2EAE7)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CategoriaAvatar(
                            categoria: ocorrencia.categoria,
                            raio: 28,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              ocorrencia.categoria.rotulo,
                              style: tema.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      StatusChip(status: ocorrencia.status),
                      const SizedBox(height: 22),
                      _Secao(
                        titulo: 'DESCRIÇÃO',
                        child: Text(
                          ocorrencia.descricao,
                          style: tema.textTheme.bodyLarge?.copyWith(
                            height: 1.5,
                          ),
                        ),
                      ),
                      if (ocorrencia.resumo != null &&
                          ocorrencia.resumo!.isNotEmpty)
                        _Secao(
                          titulo: 'RESUMO SUGERIDO PELA IA',
                          child: Text(
                            ocorrencia.resumo!,
                            style: tema.textTheme.bodyMedium?.copyWith(
                              height: 1.45,
                            ),
                          ),
                        ),
                      if (ocorrencia.prioridade != null)
                        _Secao(
                          titulo: 'PRIORIDADE SUGERIDA',
                          child: Text(ocorrencia.prioridade!.rotulo),
                        ),
                      _Secao(
                        titulo: 'DATA DO REGISTRO',
                        icone: Icons.calendar_today_outlined,
                        child: Text(data),
                      ),

                      _Secao(
                        titulo: 'LOCALIZAÇÃO',
                        icone: Icons.place_outlined,
                        child: Text(localizacao),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF2D9B9)),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, color: Color(0xFF8B5A24)),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Este registro foi compartilhado por um morador e não é uma informação oficial. Em emergência, ligue 199 (Defesa Civil) ou 193 (Bombeiros).',
                          style: TextStyle(
                            color: Color(0xFF754A1C),
                            height: 1.4,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (onEditar != null) ...[
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: onEditar,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Editar este registro'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Secao extends StatelessWidget {
  const _Secao({required this.titulo, required this.child, this.icone});

  final String titulo;
  final Widget child;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icone != null) ...[
                Icon(icone, size: 15, color: const Color(0xFF71817D)),
                const SizedBox(width: 6),
              ],
              Text(
                titulo,
                style: tema.textTheme.labelSmall?.copyWith(
                  color: const Color(0xFF71817D),
                  letterSpacing: 0.9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          child,
        ],
      ),
    );
  }
}
