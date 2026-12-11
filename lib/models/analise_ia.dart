import 'ocorrencia.dart';

/// Resultado da análise da IA sobre a descrição de uma ocorrência.
/// É só uma sugestão: o usuário decide se aplica ou não.
class AnaliseIA {
  const AnaliseIA({
    required this.categoriaSugerida,
    required this.prioridadeSugerida,
    required this.resumo,
    required this.justificativa,
  });

  final CategoriaOcorrencia categoriaSugerida;
  final Prioridade prioridadeSugerida;
  final String resumo;
  final String justificativa;

  factory AnaliseIA.fromJson(Map<String, dynamic> json) {
    return AnaliseIA(
      categoriaSugerida: CategoriaOcorrencia.deNome(
        json['categoriaSugerida'] as String?,
      ),
      prioridadeSugerida: Prioridade.deNome(
        json['prioridadeSugerida'] as String?,
      ),
      resumo: (json['resumo'] as String?) ?? '',
      justificativa: (json['justificativa'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categoriaSugerida': categoriaSugerida.name,
      'prioridadeSugerida': prioridadeSugerida.name,
      'resumo': resumo,
      'justificativa': justificativa,
    };
  }
}
