# Alerta Bairro

**Alerta Bairro** é uma aplicação web desenvolvida com Flutter para apoiar o monitoramento comunitário de riscos e ocorrências nos bairros. A proposta é permitir que moradores registrem situações observadas no seu entorno e consultem informações compartilhadas pela comunidade, contribuindo para a circulação de informações em situações de risco.

> **Atenção:** as informações exibidas são registros colaborativos e não representam comunicados oficiais. O Alerta Bairro não substitui a Defesa Civil, os Bombeiros ou outros serviços de emergência. Em uma situação de emergência, procure os canais oficiais de atendimento.

## Objetivo

Em eventos climáticos, como chuvas intensas e temporais, problemas como alagamentos, deslizamentos, árvores caídas e vias bloqueadas podem afetar a circulação e a segurança da população. O Alerta Bairro busca reunir relatos sobre essas ocorrências em um ambiente de consulta simples, facilitando o compartilhamento de informações entre pessoas de uma mesma comunidade.

O público-alvo são moradores e pessoas que circulam pelas regiões atendidas pelo sistema.

## Funcionalidades

- **Visualização de ocorrências:** lista registros cadastrados, organizados dos mais recentes para os mais antigos.
- **Resumo dos registros:** apresenta a quantidade total de ocorrências e a quantidade que ainda não foi marcada como resolvida.
- **Busca e filtros:** permite pesquisar por texto e filtrar os registros por categoria e situação.
- **Cadastro de ocorrência:** permite informar uma descrição, selecionar uma categoria e, opcionalmente, preencher latitude e longitude.
- **Validação dos dados:** verifica campos obrigatórios e a faixa válida das coordenadas informadas.
- **Detalhamento:** apresenta a descrição, categoria, situação, data e localização de cada ocorrência, além de informações sugeridas pela IA quando existentes.
- **Edição:** permite atualizar os dados e a situação de uma ocorrência já cadastrada.
- **Análise textual por IA:** recebe uma descrição e solicita sugestões de categoria, prioridade e resumo. A pessoa usuária pode revisar, aplicar ou descartar a sugestão.
- **Tratamento de falhas:** apresenta mensagens para situações como ausência de conexão, demora na resposta do servidor e falhas na API.

A localização é opcional. Na versão atual do código, latitude e longitude podem ser informadas nos campos do formulário/ o user também pode informar a sua localização em tempo real; o preenchimento automático pela localização do dispositivo não está implementado.

## Capturas de tela

### Tela inicial

![Tela inicial do Alerta Bairro]
<img width="1907" height="896" alt="image" src="https://github.com/user-attachments/assets/44079d21-d32c-4618-bb96-aa7f57a16bdf" />

### Cadastro de ocorrência
<img width="1910" height="901" alt="image" src="https://github.com/user-attachments/assets/4cbed889-c130-4b91-b0d8-1023213a4280" />

### Sugestão de análise por IA
<img width="627" height="617" alt="image" src="https://github.com/user-attachments/assets/390b5cc1-7148-4141-803b-d0d9c3c073e1" />

### Detalhes da ocorrência
<img width="1906" height="902" alt="image" src="https://github.com/user-attachments/assets/1be7b159-76cb-472b-95c5-66e609916335" />

## Tecnologias utilizadas

- **[Flutter](https://flutter.dev/):** framework utilizado no desenvolvimento da interface.
- **[Dart](https://dart.dev/):** linguagem de programação da aplicação.
- **[Flutter Web](https://docs.flutter.dev/platform-integration/web):** plataforma de execução no navegador.
- **[Supabase](https://supabase.com/):** backend utilizado para persistência dos registros em PostgreSQL e disponibilização da API REST.
- **Supabase Edge Functions:** endpoint utilizado pelo aplicativo para solicitar a análise textual por IA.
- **`http`:** biblioteca utilizada nas requisições HTTP.
- **`intl`:** biblioteca utilizada para formatação de datas.

## Organização do projeto

```text
lib/
├── main.dart
├── models/
│   ├── analise_ia.dart
│   └── ocorrencia.dart
├── screens/
│   ├── cadastro_screen.dart
│   ├── detalhes_screen.dart
│   └── home_screen.dart
├── services/
│   ├── api_config.dart
│   ├── ia_service.dart
│   └── ocorrencia_service.dart
└── widgets/
    ├── categoria_avatar.dart
    ├── filtro_ocorrencias.dart
    ├── ocorrencia_card.dart
    ├── status_chip.dart
    └── sugestao_ia_card.dart

docs/
├── banco.sql
├── fluxo-telas.png
└── screenshots/       # Capturas de tela da aplicação

test/
├── models/
├── screens/
└── services/
```

A aplicação separa os modelos de dados, as telas, os serviços de comunicação com o backend e os componentes visuais reutilizáveis. Essa organização busca facilitar a manutenção e a evolução do projeto.

## Configuração do ambiente

### Pré-requisitos

- Flutter instalado e configurado no ambiente de desenvolvimento.
- Navegador Google Chrome (para executar a versão web localmente).
- Conta e projeto no Supabase.

O projeto declara a restrição de Dart SDK `^3.13.3` no `pubspec.yaml`. Para conferir as versões instaladas, utilize:

```bash
flutter --version
```

### Como executar localmente

1. Clone o repositório:

   ```bash
   git clone <URL_DO_REPOSITORIO>
   ```

2. Acesse a pasta do projeto:

   ```bash
   cd alerta_bairro
   ```

3. Instale as dependências:

   ```bash
   flutter pub get
   ```

4. Configure a conexão com o Supabase conforme a próxima seção.

5. Execute a aplicação no Chrome:

   ```bash
   flutter run -d chrome
   ```

Para gerar os arquivos da versão web:

```bash
flutter build web
```

## Configuração do Supabase

A aplicação utiliza o projeto Supabase configurado em `lib/services/api_config.dart`. Para conectar a aplicação a outro projeto, atualize nesse arquivo:

- `supabaseUrl`: URL do projeto Supabase;
- `chavePublica`: chave publicável (*publishable key*) do projeto.

O aplicativo utiliza a chave publicável nas requisições do cliente. **Não inclua uma chave `service_role`, credenciais privadas ou segredos de serviços de IA no código Flutter ou no repositório.** Segredos necessários à função de IA devem ser configurados no ambiente do backend.

### Criar a tabela

1. Abra o projeto no painel do Supabase.
2. Acesse o **SQL Editor**.
3. Execute o conteúdo do arquivo [`docs/banco.sql`](docs/banco.sql).

O script cria a tabela `public.ocorrencias`, habilita Row Level Security (RLS) e configura as políticas utilizadas na demonstração.

A tabela contém os seguintes campos:

| Campo | Descrição |
|---|---|
| `id` | Identificador do registro, gerado pelo banco. |
| `descricao` | Descrição textual da ocorrência. |
| `categoria` | Categoria selecionada para a ocorrência. |
| `latitude` e `longitude` | Coordenadas geográficas opcionais. |
| `data` | Data e horário do registro. |
| `status` | Situação atual da ocorrência. |
| `prioridade` | Prioridade sugerida pela IA, quando aplicada. |
| `resumo` | Resumo sugerido pela IA, quando aplicado. |

### Operações da API

| Operação | Método HTTP | Finalidade |
|---|---|---|
| Consulta | `GET` | Lista as ocorrências cadastradas. |
| Cadastro | `POST` | Insere uma nova ocorrência. |
| Edição | `PATCH` | Atualiza os dados da ocorrência selecionada. |
| Análise por IA | `POST` | Envia a descrição para a Edge Function `analisar-ocorrencia`. |

## Integração com inteligência artificial

No formulário de cadastro, a pessoa usuária pode solicitar uma análise da descrição informada. O aplicativo envia o texto para a função `analisar-ocorrencia`, disponibilizada pelo Supabase, por meio do endpoint:

```text
/functions/v1/analisar-ocorrencia
```

A requisição envia um objeto JSON com a propriedade `descricao`. A resposta esperada pelo aplicativo contém os campos:

- `categoriaSugerida`;
- `prioridadeSugerida`;
- `resumo`;
- `justificativa`.

A análise é apresentada como **sugestão**, não como classificação definitiva. A pessoa usuária decide se deseja aplicar ou descartar o resultado.

**Importante:** este repositório contém o código Flutter responsável por chamar e interpretar a resposta da função, mas não inclui a implementação da Edge Function. Para reproduzir integralmente a funcionalidade de IA em outra instalação, é necessário publicar a função `analisar-ocorrencia` no Supabase e configurar no backend o provedor/modelo de IA e os respectivos segredos. Nenhuma chave privada deve ser armazenada no aplicativo cliente.

## Testes e análise estática

Os testes automatizados estão organizados nas pastas `test/models`, `test/screens` e `test/services`. Para executá-los:

```bash
flutter test
```

Para executar a análise estática do código:

```bash
flutter analyze
```

## Segurança, limitações e uso responsável

- Os registros são colaborativos e não passam por verificação oficial. A aplicação não deve ser utilizada como fonte única para decisões de segurança ou emergência.
- As políticas SQL incluídas em `docs/banco.sql` são permissivas para fins de demonstração acadêmica: visitantes anônimos podem consultar, cadastrar e editar ocorrências. Portanto, qualquer pessoa com acesso ao aplicativo pode alterar os registros.
- Essas permissões **não são adequadas para produção**. Uma versão de produção deve implementar autenticação, autorização por usuário, validação adicional dos dados e medidas contra alterações indevidas.
- A análise por IA pode produzir classificações ou resumos incorretos. O resultado deve ser revisado por uma pessoa antes de ser aplicado.
- A aplicação depende da disponibilidade da API Supabase e, para a análise automática, da Edge Function e do serviço de IA configurado no backend.

## Integrantes

- **Nome:** Laura Oliveira da Cunha.

## Demonstração em vídeo

<!-- Substitua pelo link do vídeo de demonstração, quando estiver disponível. -->
**Vídeo:** [Adicionar link da demonstração]

## Fluxo de telas

O diagrama abaixo apresenta a organização e a navegação entre as principais telas da aplicação.

![Fluxo de telas do Alerta Bairro](docs/fluxo-telas.png)
