import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/ocorrencia.dart';
import '../widgets/categoria_avatar.dart';
import '../widgets/status_chip.dart';

/// Mostra todas as informações de uma ocorrência recebida da Home.
class DetalhesScreen extends StatelessWidget {
  const DetalhesScreen({super.key, required this.ocorrencia});

  final Ocorrencia ocorrencia;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final data = DateFormat("dd/MM/yyyy 'às' HH:mm").format(ocorrencia.data);
    final localizacao = ocorrencia.temLocalizacao
        ? 'Latitude ${ocorrencia.latitude}, longitude ${ocorrencia.longitude}'
        : 'Localização não informada.';
    final resumo = ocorrencia.resumo;
    final prioridade = ocorrencia.prioridade;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes da ocorrência')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CategoriaAvatar(categoria: ocorrencia.categoria, raio: 28),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        ocorrencia.categoria.rotulo,
                        style: tema.textTheme.headlineSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                StatusChip(status: ocorrencia.status),
                const SizedBox(height: 24),
                _Secao(
                  titulo: 'Descrição',
                  child: Text(
                    ocorrencia.descricao,
                    style: tema.textTheme.bodyLarge,
                  ),
                ),
                if (resumo != null && resumo.isNotEmpty)
                  _Secao(
                    titulo: 'Resumo (sugerido pela IA e confirmado por quem registrou)',
                    child: Text(resumo),
                  ),
                if (prioridade != null)
                  _Secao(
                    titulo: 'Prioridade (sugerida pela IA e confirmada por quem registrou)',
                    child: Text(prioridade.rotulo),
                  ),
                _Secao(titulo: 'Registrada em', child: Text(data)),
                _Secao(titulo: 'Localização', child: Text(localizacao)),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  'Este registro foi feito por um morador e não é uma '
                  'informação oficial. Em emergência, ligue 199 '
                  '(Defesa Civil) ou 193 (Bombeiros).',
                  style: tema.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bloco com um título pequeno e um conteúdo abaixo.
class _Secao extends StatelessWidget {
  const _Secao({required this.titulo, required this.child});

  final String titulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: tema.textTheme.labelLarge?.copyWith(
              color: tema.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}
