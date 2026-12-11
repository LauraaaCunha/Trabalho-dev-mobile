import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ocorrencia.dart';
import 'api_config.dart';

/// Erro com mensagem amigável, pronta para mostrar ao usuário.
class OcorrenciaServiceException implements Exception {
  const OcorrenciaServiceException(this.mensagem);

  final String mensagem;

  @override
  String toString() => mensagem;
}

/// Camada responsável pelas chamadas REST de ocorrências no Supabase.
class OcorrenciaService {
  OcorrenciaService({
    http.Client? client,
    Duration tempoLimite = const Duration(seconds: 10),
  }) : _client = client ?? http.Client(),
       _tempoLimite = tempoLimite;

  final http.Client _client;
  final Duration _tempoLimite;

  Uri get _urlBase => Uri.parse('${ApiConfig.supabaseUrl}/rest/v1/ocorrencias');

  Map<String, String> get _cabecalhos => {
    'apikey': ApiConfig.chavePublica,
    'Content-Type': 'application/json',
  };

  /// GET: lista as ocorrências da mais recente para a mais antiga.
  Future<List<Ocorrencia>> listar() {
    return _executar(() async {
      final url = _urlBase.replace(
        queryParameters: {'select': '*', 'order': 'data.desc'},
      );
      final resposta = await _client.get(url, headers: _cabecalhos);
      _verificarStatus(resposta, esperado: 200);
      return _lerLista(resposta).map(Ocorrencia.fromJson).toList();
    });
  }

  /// POST: cadastra uma ocorrência e devolve a versão salva, com id.
  Future<Ocorrencia> cadastrar(Ocorrencia ocorrencia) {
    return _executar(() async {
      final resposta = await _client.post(
        _urlBase,
        headers: {..._cabecalhos, 'Prefer': 'return=representation'},
        body: jsonEncode(ocorrencia.toJson()),
      );
      _verificarStatus(resposta, esperado: 201);
      final lista = _lerLista(resposta);
      if (lista.isEmpty) {
        throw const OcorrenciaServiceException(
          'O servidor não devolveu o registro cadastrado.',
        );
      }
      return Ocorrencia.fromJson(lista.first);
    });
  }

  /// PATCH: atualiza todos os campos editáveis de uma ocorrência existente.
  Future<Ocorrencia> atualizar(Ocorrencia ocorrencia) {
    return _executar(() async {
      final id = ocorrencia.id;
      if (id == null) {
        throw const OcorrenciaServiceException(
          'Não foi possível editar: o registro não possui identificador.',
        );
      }

      final url = _urlBase.replace(
        queryParameters: {'id': 'eq.$id', 'select': '*'},
      );
      final dados = ocorrencia.toJson()..remove('id');
      final resposta = await _client.patch(
        url,
        headers: {..._cabecalhos, 'Prefer': 'return=representation'},
        body: jsonEncode(dados),
      );
      _verificarStatus(resposta, esperado: 200);

      final lista = _lerLista(resposta);
      if (lista.isEmpty) {
        throw const OcorrenciaServiceException(
          'O registro não foi encontrado ou você não tem permissão para editá-lo.',
        );
      }
      return Ocorrencia.fromJson(lista.first);
    });
  }

  List<Map<String, dynamic>> _lerLista(http.Response resposta) {
    final dados = jsonDecode(utf8.decode(resposta.bodyBytes)) as List<dynamic>;
    return dados.cast<Map<String, dynamic>>();
  }

  void _verificarStatus(http.Response resposta, {required int esperado}) {
    if (resposta.statusCode == esperado) return;

    if (resposta.statusCode == 401 || resposta.statusCode == 403) {
      throw OcorrenciaServiceException(
        'Acesso negado pela API (${resposta.statusCode}). '
        'Confira a chave em api_config.dart e as permissões da tabela '
        'no Supabase. Para editar, verifique também a política UPDATE.',
      );
    }
    throw OcorrenciaServiceException(
      'O servidor respondeu com erro (${resposta.statusCode}).',
    );
  }

  /// Converte falhas técnicas em mensagens compreensíveis na interface.
  Future<T> _executar<T>(Future<T> Function() chamada) async {
    if (!ApiConfig.configurada) {
      throw const OcorrenciaServiceException(
        'API não configurada. Preencha a URL e a chave em '
        'lib/services/api_config.dart.',
      );
    }

    try {
      return await chamada().timeout(_tempoLimite);
    } on OcorrenciaServiceException {
      rethrow;
    } on TimeoutException {
      throw const OcorrenciaServiceException(
        'O servidor demorou demais para responder. Tente novamente.',
      );
    } on http.ClientException {
      throw const OcorrenciaServiceException(
        'Sem conexão com o servidor. Verifique sua internet.',
      );
    } on FormatException {
      throw const OcorrenciaServiceException(
        'Resposta inesperada do servidor.',
      );
    } on TypeError {
      throw const OcorrenciaServiceException(
        'Os dados recebidos estão em um formato inesperado.',
      );
    }
  }
}
