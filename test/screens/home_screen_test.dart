import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:alerta_bairro/screens/detalhes_screen.dart';
import 'package:alerta_bairro/screens/home_screen.dart';
import 'package:alerta_bairro/services/ocorrencia_service.dart';
import 'package:alerta_bairro/widgets/ocorrencia_card.dart';

final Map<String, Object?> _alagamento = {
  'id': 1,
  'descricao': 'Rua alagada na avenida principal',
  'categoria': 'alagamento',
  'latitude': -30.03,
  'longitude': -51.21,
  'data': '2026-12-05T13:30:00+00:00',
  'status': 'aberta',
};

final Map<String, Object?> _arvore = {
  'id': 2,
  'descricao': 'Árvore caiu e bloqueia a calçada',
  'categoria': 'arvoreCaida',
  'latitude': null,
  'longitude': null,
  'data': '2026-12-04T10:00:00+00:00',
  'status': 'emVerificacao',
};

final Map<String, Object?> _deslizamento = {
  'id': 3,
  'descricao': 'Deslizamento de terra na encosta',
  'categoria': 'deslizamento',
  'latitude': -29.68,
  'longitude': -53.8,
  'data': '2026-12-03T08:15:00+00:00',
  'status': 'resolvida',
};

final _textoAlagamento = find.text('Rua alagada na avenida principal');
final _textoArvore = find.text('Árvore caiu e bloqueia a calçada');
final _textoDeslizamento = find.text('Deslizamento de terra na encosta');

http.Response _json(Object corpo, {int status = 200}) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(corpo)),
    status,
    headers: {'content-type': 'application/json'},
  );
}

OcorrenciaService _servicoComLista(List<Object?> itens) {
  return OcorrenciaService(client: MockClient((_) async => _json(itens)));
}

Future<void> _abrirHome(WidgetTester tester, OcorrenciaService service) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(MaterialApp(home: HomeScreen(service: service)));
}

Future<void> _tocarFiltro(WidgetTester tester, String rotulo) async {
  await tester.tap(find.widgetWithText(ChoiceChip, rotulo));
  await tester.pump();
}

void main() {
  group('Estados da Home', () {
    testWidgets('mostra o carregamento e depois a lista', (tester) async {
      await _abrirHome(
        tester,
        _servicoComLista([_alagamento, _arvore, _deslizamento]),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(OcorrenciaCard), findsNWidgets(3));
      expect(_textoAlagamento, findsOneWidget);
    });

    testWidgets('mostra mensagem quando não há nenhuma ocorrência', (
      tester,
    ) async {
      await _abrirHome(tester, _servicoComLista([]));
      await tester.pumpAndSettle();

      expect(find.text('Nenhuma ocorrência registrada'), findsOneWidget);
      expect(find.byType(OcorrenciaCard), findsNothing);
    });

    testWidgets('mostra o erro e permite tentar novamente', (tester) async {
      var chamadas = 0;
      final service = OcorrenciaService(
        client: MockClient((_) async {
          chamadas++;
          return chamadas == 1
              ? _json({'message': 'falha'}, status: 500)
              : _json([_alagamento]);
        }),
      );

      await _abrirHome(tester, service);
      await tester.pumpAndSettle();

      expect(find.textContaining('erro (500)'), findsOneWidget);
      expect(find.text('Tentar novamente'), findsOneWidget);

      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();

      expect(find.text('Tentar novamente'), findsNothing);
      expect(_textoAlagamento, findsOneWidget);
    });

    testWidgets('mostra a mensagem de falta de conexão', (tester) async {
      final service = OcorrenciaService(
        client: MockClient((_) async {
          throw http.ClientException('sem internet');
        }),
      );

      await _abrirHome(tester, service);
      await tester.pumpAndSettle();

      expect(
        find.text('Sem conexão com o servidor. Verifique sua internet.'),
        findsOneWidget,
      );
    });
  });

  group('Busca e filtros', () {
    testWidgets('a busca por texto filtra a lista', (tester) async {
      await _abrirHome(
        tester,
        _servicoComLista([_alagamento, _arvore, _deslizamento]),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'árvore');
      await tester.pump();

      expect(_textoArvore, findsOneWidget);
      expect(_textoAlagamento, findsNothing);
      expect(_textoDeslizamento, findsNothing);
    });

    testWidgets('busca sem resultado mostra "Nenhum resultado"', (
      tester,
    ) async {
      await _abrirHome(tester, _servicoComLista([_alagamento, _arvore]));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'xyz');
      await tester.pump();

      expect(find.text('Nenhum resultado'), findsOneWidget);
      expect(find.byType(OcorrenciaCard), findsNothing);
    });

    testWidgets('filtro de categoria mostra só a categoria escolhida', (
      tester,
    ) async {
      await _abrirHome(
        tester,
        _servicoComLista([_alagamento, _arvore, _deslizamento]),
      );
      await tester.pumpAndSettle();

      await _tocarFiltro(tester, 'Deslizamento');

      expect(_textoDeslizamento, findsOneWidget);
      expect(_textoAlagamento, findsNothing);
      expect(_textoArvore, findsNothing);

      await _tocarFiltro(tester, 'Todas');

      expect(find.byType(OcorrenciaCard), findsNWidgets(3));
    });

    testWidgets('filtro de status e combinação com categoria', (tester) async {
      await _abrirHome(
        tester,
        _servicoComLista([_alagamento, _arvore, _deslizamento]),
      );
      await tester.pumpAndSettle();

      await _tocarFiltro(tester, 'Resolvida');
      expect(_textoDeslizamento, findsOneWidget);
      expect(find.byType(OcorrenciaCard), findsNWidgets(1));

      // Alagamento + Resolvida: nenhuma ocorrência atende às duas condições.
      await _tocarFiltro(tester, 'Alagamento');
      expect(find.text('Nenhum resultado'), findsOneWidget);
    });
  });

  group('Navegação', () {
    testWidgets('tocar em um card abre a tela de detalhes', (tester) async {
      await _abrirHome(tester, _servicoComLista([_alagamento, _arvore]));
      await tester.pumpAndSettle();

      await tester.tap(_textoAlagamento);
      await tester.pumpAndSettle();

      expect(find.byType(DetalhesScreen), findsOneWidget);
      expect(find.text('Detalhes da ocorrência'), findsOneWidget);
      expect(_textoAlagamento, findsOneWidget);
    });
  });
}
