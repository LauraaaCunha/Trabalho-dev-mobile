import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/analise_ia.dart';
import 'api_config.dart';

/// Erro com mensagem amigável, pronta para mostrar ao usuário.
class IaServiceException implements Exception {
  const IaServiceException(this.mensagem);

  final String mensagem;

  @override
  String toString() => mensagem;
}

/// Pede à função do Supabase uma sugestão de classificação para a descrição.
/// A chave da IA fica só no servidor: aqui usamos apenas a publishable key.
class IaService {
  IaService({
    http.Client? client,
    Duration tempoLimite = const Duration(seconds: 25),
  }) : _client = client ?? http.Client(),
       _tempoLimite = tempoLimite;

  final http.Client _client;
  final Duration _tempoLimite;

  Uri get _url =>
      Uri.parse('${ApiConfig.supabaseUrl}/functions/v1/analisar-ocorrencia');

  Future<AnaliseIA> analisar(String descricao) async {
    if (!ApiConfig.configurada) {
      throw const IaServiceException(
        'API não configurada. Preencha a URL e a chave em '
        'lib/services/api_config.dart.',
      );
    }

    try {
      final resposta = await _client
          .post(
            _url,
            headers: {
              'apikey': ApiConfig.chavePublica,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'descricao': descricao}),
          )
          .timeout(_tempoLimite);

      if (resposta.statusCode != 200) {
        throw IaServiceException(_mensagemParaStatus(resposta.statusCode));
      }

      final dados =
          jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;
      return AnaliseIA.fromJson(dados);
    } on IaServiceException {
      rethrow;
    } on TimeoutException {
      throw const IaServiceException(
        'A IA demorou demais para responder. Tente novamente.',
      );
    } on http.ClientException {
      throw const IaServiceException(
        'Sem conexão com o serviço de IA. Verifique sua internet.',
      );
    } on FormatException {
      throw const IaServiceException('Resposta inesperada do serviço de IA.');
    } on TypeError {
      throw const IaServiceException(
        'Os dados recebidos da IA estão em um formato inesperado.',
      );
    }
  }

  String _mensagemParaStatus(int status) => switch (status) {
    400 =>
      'A descrição não pôde ser analisada. '
          'Revise o texto e tente de novo.',
    401 || 403 =>
      'Acesso ao serviço de IA negado ($status). '
          'Confira a configuração da função no Supabase.',
    404 =>
      'O serviço de IA não foi encontrado. '
          'Confira se a função foi publicada no Supabase.',
    429 =>
      'O limite de uso da IA foi atingido. '
          'Tente de novo em alguns minutos.',
    _ => 'O serviço de IA está indisponível no momento.',
  };
}
