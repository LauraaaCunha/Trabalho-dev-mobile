import 'package:flutter_test/flutter_test.dart';

import 'package:alerta_bairro/models/analise_ia.dart';
import 'package:alerta_bairro/models/ocorrencia.dart';

void main() {
  group('Ocorrencia.fromJson', () {
    test('converte um JSON completo', () {
      final o = Ocorrencia.fromJson({
        'id': 7,
        'descricao': 'Rua alagada',
        'categoria': 'alagamento',
        'latitude': -30.0346,
        'longitude': -51.2177,
        'data': '2026-12-05T13:30:00+00:00',
        'status': 'emVerificacao',
      });

      expect(o.id, 7);
      expect(o.descricao, 'Rua alagada');
      expect(o.categoria, CategoriaOcorrencia.alagamento);
      expect(o.latitude, -30.0346);
      expect(o.longitude, -51.2177);
      expect(o.status, StatusOcorrencia.emVerificacao);
      expect(o.temLocalizacao, isTrue);
      expect(
        o.data.isAtSameMomentAs(DateTime.utc(2026, 12, 5, 13, 30)),
        isTrue,
      );
    });

    test('aceita números inteiros nas coordenadas e converte para double', () {
      final o = Ocorrencia.fromJson({
        'descricao': 'x',
        'categoria': 'outro',
        'latitude': -30,
        'longitude': -51,
        'data': '2026-12-05T13:30:00Z',
        'status': 'aberta',
      });

      expect(o.latitude, -30.0);
      expect(o.latitude, isA<double>());
    });

    test('trata campos ausentes sem quebrar', () {
      final o = Ocorrencia.fromJson({});

      expect(o.id, isNull);
      expect(o.descricao, '');
      expect(o.categoria, CategoriaOcorrencia.outro);
      expect(o.status, StatusOcorrencia.aberta);
      expect(o.latitude, isNull);
      expect(o.longitude, isNull);
      expect(o.temLocalizacao, isFalse);
    });

    test('categoria e status desconhecidos viram valores padrão', () {
      final o = Ocorrencia.fromJson({
        'descricao': 'x',
        'categoria': 'terremoto',
        'status': 'inexistente',
        'data': '2026-12-05T13:30:00Z',
      });

      expect(o.categoria, CategoriaOcorrencia.outro);
      expect(o.status, StatusOcorrencia.aberta);
    });

    test('temLocalizacao é falso quando só um dos valores existe', () {
      final o = Ocorrencia.fromJson({
        'descricao': 'x',
        'categoria': 'outro',
        'latitude': -30.0,
        'data': '2026-12-05T13:30:00Z',
      });

      expect(o.temLocalizacao, isFalse);
    });
  });

  group('Ocorrencia.toJson', () {
    test('não inclui o id quando ele é nulo e usa o nome dos enums', () {
      final o = Ocorrencia(
        descricao: 'Árvore na rua',
        categoria: CategoriaOcorrencia.arvoreCaida,
        data: DateTime.utc(2026, 12, 5, 13, 30),
      );

      final json = o.toJson();

      expect(json.containsKey('id'), isFalse);
      expect(json['categoria'], 'arvoreCaida');
      expect(json['status'], 'aberta');
      expect(json['latitude'], isNull);
      expect(json['data'], '2026-12-05T13:30:00.000Z');
    });

    test('ida e volta (toJson e fromJson) preserva os dados', () {
      final original = Ocorrencia(
        id: 3,
        descricao: 'Deslizamento na encosta',
        categoria: CategoriaOcorrencia.deslizamento,
        latitude: -29.68,
        longitude: -53.8,
        data: DateTime.utc(2026, 12, 5, 13, 30),
        status: StatusOcorrencia.resolvida,
      );

      final copia = Ocorrencia.fromJson(original.toJson());

      expect(copia.id, original.id);
      expect(copia.descricao, original.descricao);
      expect(copia.categoria, original.categoria);
      expect(copia.latitude, original.latitude);
      expect(copia.longitude, original.longitude);
      expect(copia.status, original.status);
      expect(copia.data.isAtSameMomentAs(original.data), isTrue);
    });
  });

  group('AnaliseIA', () {
    test('fromJson converte os campos', () {
      final a = AnaliseIA.fromJson({
        'categoriaSugerida': 'alagamento',
        'prioridadeSugerida': 'alta',
        'resumo': 'Rua alagada',
        'justificativa': 'Menciona água na via',
      });

      expect(a.categoriaSugerida, CategoriaOcorrencia.alagamento);
      expect(a.prioridadeSugerida, Prioridade.alta);
      expect(a.resumo, 'Rua alagada');
      expect(a.justificativa, 'Menciona água na via');
    });

    test('valores ausentes ou inválidos viram padrões seguros', () {
      final a = AnaliseIA.fromJson({'prioridadeSugerida': 'urgentissima'});

      expect(a.categoriaSugerida, CategoriaOcorrencia.outro);
      expect(a.prioridadeSugerida, Prioridade.media);
      expect(a.resumo, '');
    });

    test('toJson usa os nomes dos enums', () {
      const a = AnaliseIA(
        categoriaSugerida: CategoriaOcorrencia.viaBloqueada,
        prioridadeSugerida: Prioridade.baixa,
        resumo: 'r',
        justificativa: 'j',
      );

      expect(a.toJson()['categoriaSugerida'], 'viaBloqueada');
      expect(a.toJson()['prioridadeSugerida'], 'baixa');
    });
  });
  group('Ocorrencia com dados da IA', () {
    test('fromJson lê prioridade e resumo', () {
      final o = Ocorrencia.fromJson({
        'descricao': 'x',
        'categoria': 'alagamento',
        'data': '2026-12-05T13:30:00Z',
        'prioridade': 'alta',
        'resumo': 'Rua alagada',
      });

      expect(o.prioridade, Prioridade.alta);
      expect(o.resumo, 'Rua alagada');
    });

    test('sem prioridade e resumo, os campos ficam nulos', () {
      final o = Ocorrencia.fromJson({
        'descricao': 'x',
        'categoria': 'alagamento',
        'data': '2026-12-05T13:30:00Z',
      });

      expect(o.prioridade, isNull);
      expect(o.resumo, isNull);
    });

    test('toJson envia prioridade e resumo', () {
      final o = Ocorrencia(
        descricao: 'x',
        categoria: CategoriaOcorrencia.alagamento,
        data: DateTime.utc(2026, 12, 5),
        prioridade: Prioridade.baixa,
        resumo: 'Resumo',
      );

      expect(o.toJson()['prioridade'], 'baixa');
      expect(o.toJson()['resumo'], 'Resumo');
    });
  });
}
