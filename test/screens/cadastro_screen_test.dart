import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:alerta_bairro/models/ocorrencia.dart';
import 'package:alerta_bairro/screens/cadastro_screen.dart';
import 'package:alerta_bairro/services/ocorrencia_service.dart';

// Os três campos de texto, na ordem em que aparecem na tela.
final _campoDescricao = find.byType(TextFormField).at(0);
final _campoLatitude = find.byType(TextFormField).at(1);
final _campoLongitude = find.byType(TextFormField).at(2);
final _botaoSalvar = find.byIcon(Icons.save);

/// Deixa a "tela" do teste grande para tudo caber sem rolar.
void _configurarTela(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Avança o relógio em passos curtos. Não usamos pumpAndSettle quando há
/// SnackBar, porque ele some sozinho depois de 4 segundos.
Future<void> _avancar(WidgetTester tester, {int ms = 1000}) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _escolherCategoria(WidgetTester tester, String rotulo) async {
  await tester.tap(find.byType(DropdownButtonFormField<CategoriaOcorrencia>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(rotulo).last);
  await tester.pumpAndSettle();
}

/// Abre o cadastro a partir de uma tela de apoio e guarda o que ele devolve.
Future<void> _abrirCadastro(
  WidgetTester tester,
  OcorrenciaService service,
  void Function(bool?) aoFechar,
) async {
  _configurarTela(tester);
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                final resultado = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CadastroScreen(service: service),
                  ),
                );
                aoFechar(resultado);
              },
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

Future<void> _preencherFormularioValido(WidgetTester tester) async {
  await tester.enterText(_campoDescricao, 'Rua alagada perto da praça');
  await _escolherCategoria(tester, 'Alagamento');
  await tester.enterText(_campoLatitude, '-30,03'); // vírgula também vale
  await tester.enterText(_campoLongitude, '-51,2');
}

void main() {
  group('Validação do formulário', () {
    testWidgets('mostra erros ao salvar com o formulário vazio', (
      tester,
    ) async {
      _configurarTela(tester);
      await tester.pumpWidget(const MaterialApp(home: CadastroScreen()));

      await tester.tap(_botaoSalvar);
      await tester.pump();

      expect(find.text('Descreva a ocorrência.'), findsOneWidget);
      expect(find.text('Escolha uma categoria.'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('rejeita descrição curta demais', (tester) async {
      _configurarTela(tester);
      await tester.pumpWidget(const MaterialApp(home: CadastroScreen()));

      await tester.enterText(_campoDescricao, 'curta');
      await tester.pump();

      expect(
        find.text('Use pelo menos 10 caracteres para a descrição ser útil.'),
        findsOneWidget,
      );
    });

    testWidgets('rejeita latitude fora da faixa', (tester) async {
      _configurarTela(tester);
      await tester.pumpWidget(const MaterialApp(home: CadastroScreen()));

      await tester.enterText(_campoLatitude, '200');
      await tester.pump();

      expect(
        find.text('A latitude deve estar entre -90 e 90.'),
        findsOneWidget,
      );
    });

    testWidgets('rejeita coordenada que não é número', (tester) async {
      _configurarTela(tester);
      await tester.pumpWidget(const MaterialApp(home: CadastroScreen()));

      await tester.enterText(_campoLongitude, 'abc');
      await tester.pump();

      expect(
        find.text('Digite um número válido (ex.: -30.0346).'),
        findsOneWidget,
      );
    });

    testWidgets('exige a longitude quando só a latitude foi preenchida', (
      tester,
    ) async {
      _configurarTela(tester);
      await tester.pumpWidget(const MaterialApp(home: CadastroScreen()));

      await tester.enterText(_campoLatitude, '-30.03');
      await tester.tap(_botaoSalvar);
      await tester.pump();

      expect(find.text('Informe também a longitude.'), findsOneWidget);
    });
  });

  group('Salvamento', () {
    testWidgets('confirma, envia os dados certos e fecha devolvendo true', (
      tester,
    ) async {
      late http.Request enviada;
      bool? resultado;
      final service = OcorrenciaService(
        client: MockClient((req) async {
          enviada = req;
          return http.Response.bytes(
            utf8.encode(
              jsonEncode([
                {
                  'id': 1,
                  'descricao': 'Rua alagada perto da praça',
                  'categoria': 'alagamento',
                  'latitude': -30.03,
                  'longitude': -51.2,
                  'data': '2026-12-05T13:30:00+00:00',
                  'status': 'aberta',
                },
              ]),
            ),
            201,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      await _abrirCadastro(tester, service, (r) => resultado = r);
      await _preencherFormularioValido(tester);

      await tester.tap(_botaoSalvar);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget); // pede confirmação

      await tester.tap(find.text('Confirmar'));
      await _avancar(tester, ms: 1500);

      expect(resultado, isTrue);
      expect(find.byType(CadastroScreen), findsNothing);

      expect(enviada.method, 'POST');
      final corpo = jsonDecode(enviada.body) as Map<String, dynamic>;
      expect(corpo['descricao'], 'Rua alagada perto da praça');
      expect(corpo['categoria'], 'alagamento');
      expect(corpo['latitude'], -30.03);
      expect(corpo['longitude'], -51.2);
    });

    testWidgets('"Revisar" cancela o envio e mantém o formulário', (
      tester,
    ) async {
      var chamadas = 0;
      final service = OcorrenciaService(
        client: MockClient((_) async {
          chamadas++;
          return http.Response('[]', 201);
        }),
      );

      await _abrirCadastro(tester, service, (_) {});
      await _preencherFormularioValido(tester);

      await tester.tap(_botaoSalvar);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Revisar'));
      await tester.pumpAndSettle();

      expect(chamadas, 0);
      expect(find.byType(CadastroScreen), findsOneWidget);
    });

    testWidgets('mostra erro e continua na tela quando a API falha', (
      tester,
    ) async {
      bool? resultado = false;
      final service = OcorrenciaService(
        client: MockClient((_) async {
          throw http.ClientException('sem internet');
        }),
      );

      await _abrirCadastro(tester, service, (r) => resultado = r);
      await _preencherFormularioValido(tester);

      await tester.tap(_botaoSalvar);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmar'));
      await _avancar(tester, ms: 1000);

      expect(find.textContaining('Não foi possível salvar'), findsOneWidget);
      expect(find.textContaining('Sem conexão'), findsOneWidget);
      expect(find.byType(CadastroScreen), findsOneWidget);
      expect(find.byIcon(Icons.save), findsOneWidget); // botão liberado de novo
      expect(resultado, isFalse); // nada foi devolvido à tela anterior
    });
  });
}
