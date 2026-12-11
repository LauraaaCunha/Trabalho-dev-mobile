import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:alerta_bairro/models/ocorrencia.dart';
import 'package:alerta_bairro/screens/cadastro_screen.dart';
import 'package:alerta_bairro/services/ia_service.dart';

const _descricao = 'Rua alagada na avenida, carros não conseguem passar';
final _campoDescricao = find.byType(TextFormField).at(0);
final _dropdown = find.byType(DropdownButtonFormField<CategoriaOcorrencia>);

http.Response _json(Object corpo, {int status = 200}) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(corpo)),
    status,
    headers: {'content-type': 'application/json'},
  );
}

IaService _iaComSugestao({void Function(http.Request)? aoReceber}) {
  return IaService(
    client: MockClient((req) async {
      aoReceber?.call(req);
      return _json({
        'categoriaSugerida': 'alagamento',
        'prioridadeSugerida': 'alta',
        'resumo': 'Rua alagada impede a passagem de carros',
        'justificativa': 'O texto cita água na via',
      });
    }),
  );
}

Future<void> _abrir(WidgetTester tester, IaService ia) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(MaterialApp(home: CadastroScreen(iaService: ia)));
}

CategoriaOcorrencia? _categoriaSelecionada(WidgetTester tester) {
  return tester
      .widget<DropdownButtonFormField<CategoriaOcorrencia>>(_dropdown)
      .initialValue;
}

void main() {
  testWidgets('analisa a descrição, mostra a sugestão e aplica no formulário', (
    tester,
  ) async {
    late http.Request recebida;
    await _abrir(tester, _iaComSugestao(aoReceber: (r) => recebida = r));

    await tester.enterText(_campoDescricao, _descricao);
    await tester.pump();
    await tester.tap(find.text('Analisar com IA'));
    await tester.pumpAndSettle();

    expect(find.text('Sugestão da IA'), findsOneWidget);
    expect(
      find.text('Rua alagada impede a passagem de carros'),
      findsOneWidget,
    );
    expect(recebida.url.path, '/functions/v1/analisar-ocorrencia');
    final corpo = jsonDecode(recebida.body) as Map<String, dynamic>;
    expect(corpo['descricao'], _descricao);

    // Antes de aplicar, a categoria do formulário continua vazia.
    expect(_categoriaSelecionada(tester), isNull);

    await tester.tap(find.text('Aplicar sugestão'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Sugestão aplicada'), findsOneWidget);
    expect(_categoriaSelecionada(tester), CategoriaOcorrencia.alagamento);
  });

  testWidgets('descartar remove a sugestão sem mexer na categoria', (
    tester,
  ) async {
    await _abrir(tester, _iaComSugestao());

    await tester.enterText(_campoDescricao, _descricao);
    await tester.pump();
    await tester.tap(find.text('Analisar com IA'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();

    expect(find.text('Sugestão da IA'), findsNothing);
    expect(_categoriaSelecionada(tester), isNull);
  });

  testWidgets('editar a descrição depois da análise remove a sugestão', (
    tester,
  ) async {
    await _abrir(tester, _iaComSugestao());

    await tester.enterText(_campoDescricao, _descricao);
    await tester.pump();
    await tester.tap(find.text('Analisar com IA'));
    await tester.pumpAndSettle();
    expect(find.text('Sugestão da IA'), findsOneWidget);

    await tester.enterText(_campoDescricao, '$_descricao e a água sobe');
    await tester.pump();

    expect(find.text('Sugestão da IA'), findsNothing);
  });

  testWidgets('não chama a IA com descrição curta demais', (tester) async {
    var chamadas = 0;
    await _abrir(tester, _iaComSugestao(aoReceber: (_) => chamadas++));

    await tester.enterText(_campoDescricao, 'curta');
    await tester.pump();
    await tester.tap(find.text('Analisar com IA'));
    await tester.pumpAndSettle();

    expect(chamadas, 0);
    expect(find.text('Sugestão da IA'), findsNothing);
  });

  testWidgets('se a IA falhar, avisa e o formulário continua utilizável', (
    tester,
  ) async {
    final iaComFalha = IaService(
      client: MockClient((_) async {
        throw http.ClientException('sem internet');
      }),
    );
    await _abrir(tester, iaComFalha);

    await tester.enterText(_campoDescricao, _descricao);
    await tester.pump();
    await tester.tap(find.text('Analisar com IA'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('análise automática não está disponível'),
      findsOneWidget,
    );
    expect(find.text('Sugestão da IA'), findsNothing);

    // A categoria ainda pode ser escolhida à mão.
    await tester.tap(_dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Via bloqueada').last);
    await tester.pumpAndSettle();

    expect(_categoriaSelecionada(tester), CategoriaOcorrencia.viaBloqueada);
  });
}
