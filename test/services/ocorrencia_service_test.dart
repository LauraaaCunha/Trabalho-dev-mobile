import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:alerta_bairro/models/ocorrencia.dart';
import 'package:alerta_bairro/services/ocorrencia_service.dart';

/// Cria um service cuja "internet" é a função [resposta].
OcorrenciaService _criarService(
  Future<http.Response> Function(http.Request) resposta, {
  Duration tempoLimite = const Duration(seconds: 2),
}) {
  return OcorrenciaService(
    client: MockClient(resposta),
    tempoLimite: tempoLimite,
  );
}

/// Resposta JSON em bytes, sem "charset" (igual à da API real).
http.Response _json(Object corpo, {int status = 200}) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(corpo)),
    status,
    headers: {'content-type': 'application/json'},
  );
}

final Map<String, Object?> _exemplo = {
  'id': 1,
  'descricao': 'Árvore caída na calçada',
  'categoria': 'arvoreCaida',
  'latitude': null,
  'longitude': null,
  'data': '2026-12-05T13:30:00+00:00',
  'status': 'aberta',
};

Matcher _erroComMensagem(String trecho) {
  return throwsA(
    isA<OcorrenciaServiceException>().having(
      (e) => e.mensagem,
      'mensagem',
      contains(trecho),
    ),
  );
}

void main() {
  group('listar (GET)', () {
    test(
      'converte a resposta em objetos e envia os cabeçalhos certos',
      () async {
        late http.Request recebida;
        final service = _criarService((req) async {
          recebida = req;
          return _json([
            _exemplo,
            {..._exemplo, 'id': 2},
          ]);
        });

        final lista = await service.listar();

        expect(lista, hasLength(2));
        expect(lista.first.descricao, 'Árvore caída na calçada'); // acentos ok
        expect(lista.first.categoria, CategoriaOcorrencia.arvoreCaida);
        expect(recebida.method, 'GET');
        expect(recebida.url.path, '/rest/v1/ocorrencias');
        expect(recebida.url.queryParameters['order'], 'data.desc');
        expect(recebida.headers['apikey'], isNotEmpty);
        expect(recebida.headers.containsKey('authorization'), isFalse);
      },
    );

    test('devolve lista vazia quando a API não tem registros', () async {
      final service = _criarService((_) async => _json([]));

      expect(await service.listar(), isEmpty);
    });

    test('acesso negado (401) vira mensagem amigável', () async {
      final service = _criarService(
        (_) async => _json({'message': 'x'}, status: 401),
      );

      await expectLater(service.listar(), _erroComMensagem('401'));
    });

    test('erro do servidor (500) vira mensagem amigável', () async {
      final service = _criarService(
        (_) async => _json({'message': 'x'}, status: 500),
      );

      await expectLater(service.listar(), _erroComMensagem('500'));
    });

    test('falha de rede vira "sem conexão"', () async {
      final service = _criarService((_) async {
        throw http.ClientException('falha de rede');
      });

      await expectLater(service.listar(), _erroComMensagem('Sem conexão'));
    });

    test('demora excessiva vira mensagem de tempo esgotado', () async {
      final service = _criarService((_) async {
        await Future<void>.delayed(const Duration(seconds: 1));
        return _json([]);
      }, tempoLimite: const Duration(milliseconds: 50));

      await expectLater(service.listar(), _erroComMensagem('demorou'));
    });

    test('resposta que não é JSON vira "resposta inesperada"', () async {
      final service = _criarService(
        (_) async => http.Response('isso não é json', 200),
      );

      await expectLater(service.listar(), _erroComMensagem('inesperada'));
    });

    test('JSON no formato errado (objeto em vez de lista) é tratado', () async {
      final service = _criarService((_) async => _json({'erro': 'x'}));

      await expectLater(
        service.listar(),
        _erroComMensagem('formato inesperado'),
      );
    });
  });

  group('cadastrar (POST)', () {
    final nova = Ocorrencia(
      descricao: 'Rua alagada perto da praça',
      categoria: CategoriaOcorrencia.alagamento,
      latitude: -30.03,
      longitude: -51.2,
      data: DateTime.utc(2026, 12, 5, 13, 30),
    );

    test('envia o JSON certo e devolve a ocorrência salva com id', () async {
      late http.Request enviada;
      final service = _criarService((req) async {
        enviada = req;
        return _json([
          {..._exemplo, 'id': 10, 'descricao': 'Rua alagada perto da praça'},
        ], status: 201);
      });

      final salva = await service.cadastrar(nova);

      expect(salva.id, 10);
      expect(enviada.method, 'POST');
      expect(enviada.headers['prefer'], 'return=representation');

      final corpo = jsonDecode(enviada.body) as Map<String, dynamic>;
      expect(corpo['descricao'], 'Rua alagada perto da praça');
      expect(corpo['categoria'], 'alagamento');
      expect(corpo['latitude'], -30.03);
      expect(corpo.containsKey('id'), isFalse);
    });

    test('permissão negada (403) vira mensagem amigável', () async {
      final service = _criarService(
        (_) async => _json({'message': 'x'}, status: 403),
      );

      await expectLater(service.cadastrar(nova), _erroComMensagem('403'));
    });

    test('falha de rede vira "sem conexão"', () async {
      final service = _criarService((_) async {
        throw http.ClientException('falha de rede');
      });

      await expectLater(
        service.cadastrar(nova),
        _erroComMensagem('Sem conexão'),
      );
    });
  });
}
