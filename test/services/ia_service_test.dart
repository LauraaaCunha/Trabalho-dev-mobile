import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:alerta_bairro/models/ocorrencia.dart';
import 'package:alerta_bairro/services/ia_service.dart';

IaService _criar(
  Future<http.Response> Function(http.Request) resposta, {
  Duration tempoLimite = const Duration(seconds: 2),
}) {
  return IaService(client: MockClient(resposta), tempoLimite: tempoLimite);
}

http.Response _json(Object corpo, {int status = 200}) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(corpo)),
    status,
    headers: {'content-type': 'application/json'},
  );
}

Matcher _erroComMensagem(String trecho) {
  return throwsA(
    isA<IaServiceException>().having(
      (e) => e.mensagem,
      'mensagem',
      contains(trecho),
    ),
  );
}

const _descricao = 'Rua alagada na avenida, carros não conseguem passar';

void main() {
  group('IaService.analisar', () {
    test('envia a descrição e converte a resposta em AnaliseIA', () async {
      late http.Request recebida;
      final service = _criar((req) async {
        recebida = req;
        return _json({
          'categoriaSugerida': 'alagamento',
          'prioridadeSugerida': 'alta',
          'resumo': 'Rua alagada impede a passagem',
          'justificativa': 'O texto cita água na via',
        });
      });

      final analise = await service.analisar(_descricao);

      expect(analise.categoriaSugerida, CategoriaOcorrencia.alagamento);
      expect(analise.prioridadeSugerida, Prioridade.alta);
      expect(analise.resumo, 'Rua alagada impede a passagem');

      expect(recebida.method, 'POST');
      expect(recebida.url.path, '/functions/v1/analisar-ocorrencia');
      expect(recebida.headers['apikey'], isNotEmpty);
      final corpo = jsonDecode(recebida.body) as Map<String, dynamic>;
      expect(corpo['descricao'], _descricao);
    });

    test('valores inválidos viram padrões seguros', () async {
      final service = _criar(
        (_) async => _json({
          'categoriaSugerida': 'terremoto',
          'prioridadeSugerida': 'urgentissima',
          'resumo': 'x',
        }),
      );

      final analise = await service.analisar(_descricao);

      expect(analise.categoriaSugerida, CategoriaOcorrencia.outro);
      expect(analise.prioridadeSugerida, Prioridade.media);
    });

    test('400 vira mensagem sobre a descrição', () async {
      final service = _criar((_) async => _json({'erro': 'x'}, status: 400));

      await expectLater(
        service.analisar(_descricao),
        _erroComMensagem('descrição'),
      );
    });

    test('401 vira acesso negado', () async {
      final service = _criar((_) async => _json({'erro': 'x'}, status: 401));

      await expectLater(
        service.analisar(_descricao),
        _erroComMensagem('negado'),
      );
    });

    test('404 avisa que a função não foi encontrada', () async {
      final service = _criar((_) async => _json({'erro': 'x'}, status: 404));

      await expectLater(
        service.analisar(_descricao),
        _erroComMensagem('não foi encontrado'),
      );
    });

    test('429 avisa que o limite de uso foi atingido', () async {
      final service = _criar((_) async => _json({'erro': 'x'}, status: 429));

      await expectLater(
        service.analisar(_descricao),
        _erroComMensagem('limite'),
      );
    });

    test('502 vira "indisponível"', () async {
      final service = _criar((_) async => _json({'erro': 'x'}, status: 502));

      await expectLater(
        service.analisar(_descricao),
        _erroComMensagem('indisponível'),
      );
    });

    test('falha de rede vira "sem conexão"', () async {
      final service = _criar((_) async {
        throw http.ClientException('sem internet');
      });

      await expectLater(
        service.analisar(_descricao),
        _erroComMensagem('Sem conexão'),
      );
    });

    test('demora excessiva vira mensagem de tempo esgotado', () async {
      final service = _criar((_) async {
        await Future<void>.delayed(const Duration(seconds: 1));
        return _json({});
      }, tempoLimite: const Duration(milliseconds: 50));

      await expectLater(
        service.analisar(_descricao),
        _erroComMensagem('demorou'),
      );
    });

    test('resposta que não é JSON vira "resposta inesperada"', () async {
      final service = _criar(
        (_) async => http.Response('isso não é json', 200),
      );

      await expectLater(
        service.analisar(_descricao),
        _erroComMensagem('inesperada'),
      );
    });

    test('JSON no formato errado (lista em vez de objeto) é tratado', () async {
      final service = _criar((_) async => _json([1, 2, 3]));

      await expectLater(
        service.analisar(_descricao),
        _erroComMensagem('formato inesperado'),
      );
    });
  });
}
