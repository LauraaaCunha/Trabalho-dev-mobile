/// Categorias possíveis de uma ocorrência.
enum CategoriaOcorrencia {
  alagamento('Alagamento'),
  deslizamento('Deslizamento'),
  arvoreCaida('Árvore caída'),
  viaBloqueada('Via bloqueada'),
  danoTemporal('Dano de temporal'),
  outro('Outro');

  const CategoriaOcorrencia(this.rotulo);

  /// Texto bonito para mostrar na tela.
  final String rotulo;

  /// Converte o texto vindo da API (ex.: "arvoreCaida") em enum.
  /// Se vier algo desconhecido ou nulo, devolve [outro] em vez de quebrar.
  static CategoriaOcorrencia deNome(String? nome) {
    for (final categoria in values) {
      if (categoria.name == nome) return categoria;
    }
    return CategoriaOcorrencia.outro;
  }
}

/// Situação de uma ocorrência.
enum StatusOcorrencia {
  aberta('Aberta'),
  emVerificacao('Em verificação'),
  resolvida('Resolvida');

  const StatusOcorrencia(this.rotulo);

  final String rotulo;

  static StatusOcorrencia deNome(String? nome) {
    for (final status in values) {
      if (status.name == nome) return status;
    }
    return StatusOcorrencia.aberta;
  }
}

/// Prioridade sugerida pela IA (apenas uma sugestão, nunca uma avaliação oficial).
enum Prioridade {
  baixa('Baixa'),
  media('Média'),
  alta('Alta');

  const Prioridade(this.rotulo);

  final String rotulo;

  static Prioridade deNome(String? nome) {
    for (final prioridade in values) {
      if (prioridade.name == nome) return prioridade;
    }
    return Prioridade.media;
  }
}

/// Uma ocorrência registrada pela comunidade.
class Ocorrencia {
  const Ocorrencia({
    this.id,
    required this.descricao,
    required this.categoria,
    this.latitude,
    this.longitude,
    required this.data,
    this.status = StatusOcorrencia.aberta,
    this.prioridade,
    this.resumo,
  });

  /// É nulo enquanto a ocorrência ainda não foi salva (quem gera o id é o banco).
  final int? id;
  final String descricao;
  final CategoriaOcorrencia categoria;

  /// Podem ser nulos: nem toda ocorrência terá localização.
  final double? latitude;
  final double? longitude;

  final DateTime data;
  final StatusOcorrencia status;

  /// Preenchidos só quando o usuário aceitou a sugestão da IA.
  final Prioridade? prioridade;
  final String? resumo;

  bool get temLocalizacao => latitude != null && longitude != null;

  /// Cria um objeto a partir de um Map (o JSON já decodificado).
  factory Ocorrencia.fromJson(Map<String, dynamic> json) {
    return Ocorrencia(
      id: json['id'] as int?,
      descricao: (json['descricao'] as String?) ?? '',
      categoria: CategoriaOcorrencia.deNome(json['categoria'] as String?),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      data:
          DateTime.tryParse((json['data'] as String?) ?? '')?.toLocal() ??
          DateTime.now(),
      status: StatusOcorrencia.deNome(json['status'] as String?),
      prioridade: json['prioridade'] == null
          ? null
          : Prioridade.deNome(json['prioridade'] as String?),
      resumo: json['resumo'] as String?,
    );
  }

  /// Converte o objeto em Map para enviar à API.
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'descricao': descricao,
      'categoria': categoria.name,
      'latitude': latitude,
      'longitude': longitude,
      'data': data.toUtc().toIso8601String(),
      'status': status.name,
      'prioridade': prioridade?.name,
      'resumo': resumo,
    };
  }
}
