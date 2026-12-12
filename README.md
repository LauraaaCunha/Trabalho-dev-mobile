# Alerta Bairro

**Alerta Bairro** é uma aplicação web desenvolvida com Flutter e Dart para o monitoramento colaborativo de riscos e ocorrências nos bairros. A aplicação permite que moradores registrem situações observadas em sua região e consultem informações compartilhadas pela comunidade, contribuindo para a circulação de informações em situações de risco, especialmente durante eventos climáticos.

> **Aviso importante:** as informações apresentadas são registros colaborativos, enviados por usuários, e não representam comunicados oficiais. O Alerta Bairro não substitui os serviços da Defesa Civil, dos Bombeiros ou de outros órgãos responsáveis. Em situações de emergência, procure os canais oficiais de atendimento.

## 1. Problema, público-alvo e objetivo

Eventos climáticos extremos, como chuvas intensas e temporais, podem provocar alagamentos, deslizamentos, queda de árvores e bloqueios de vias. Essas ocorrências podem comprometer a mobilidade e a segurança da população, especialmente quando as informações sobre as condições de determinadas regiões não circulam rapidamente entre os moradores.

O Alerta Bairro foi desenvolvido para oferecer um espaço de compartilhamento e consulta de ocorrências locais, permitindo que pessoas registrem situações identificadas em seu entorno e acompanhem informações disponibilizadas por outros usuários.

**Público-alvo:** moradores e pessoas que circulam pelas regiões atendidas pelo sistema.

**Objetivo:** facilitar o registro, a consulta e o acompanhamento colaborativo de ocorrências nos bairros, utilizando recursos de localização e inteligência artificial para auxiliar no preenchimento e na organização das informações.

## 2. Integrante

- **Laura Oliveira da Cunha** — desenvolvimento individual.

## 3. Funcionalidades implementadas

A aplicação possui as seguintes funcionalidades:

- **Listagem de ocorrências:** consulta os registros armazenados no Supabase, apresentando os mais recentes primeiro.
- **Painel de resumo:** apresenta a quantidade total de ocorrências e a quantidade de registros ainda não resolvidos.
- **Pesquisa textual:** permite localizar ocorrências por palavras presentes na descrição ou na categoria.
- **Filtros:** permite filtrar os registros por categoria e situação.
- **Cadastro de ocorrências:** possibilita informar uma descrição e selecionar uma categoria, com localização geográfica opcional.
- **Geolocalização automática:** permite obter a localização atual do dispositivo e preencher automaticamente os campos de latitude e longitude.
- **Validação de dados:** verifica os campos obrigatórios, o tamanho mínimo da descrição e a validade das coordenadas.
- **Detalhamento:** apresenta as informações completas da ocorrência selecionada.
- **Edição:** permite atualizar a descrição, a categoria, a localização e a situação de registros existentes.
- **Análise textual por inteligência artificial:** oferece sugestões de categoria, prioridade e resumo com base na descrição informada.
- **Confirmação de operações:** solicita confirmação antes de cadastrar ou atualizar uma ocorrência.
- **Tratamento de erros:** apresenta mensagens para falhas de conexão, demora na resposta do servidor, problemas de permissão e indisponibilidade dos serviços.

## 4. Tecnologias e pacotes utilizados

| Tecnologia ou pacote | Finalidade |
|---|---|
| Flutter | Desenvolvimento da interface e estrutura da aplicação. |
| Dart | Linguagem de programação utilizada. |
| Flutter Web | Execução da aplicação em navegadores. |
| Supabase | Backend e armazenamento dos registros. |
| PostgreSQL | Banco de dados utilizado pelo Supabase. |
| Supabase REST API | Comunicação entre o aplicativo e o banco de dados. |
| Supabase Edge Functions | Disponibilização do serviço de análise textual por IA. |
| `http` | Realização das requisições HTTP. |
| `intl` | Formatação de datas e horários. |
| `geolocator` | Obtenção da localização atual do dispositivo. |
| `flutter_test` | Desenvolvimento dos testes automatizados. |
| `flutter_lints` | Apoio à padronização e análise estática do código. |

## 5. Organização do projeto

O código foi organizado em diretórios para separar os modelos, as telas, os serviços de acesso a dados e os componentes visuais reutilizáveis.

```text
Trabalho-dev-mobile/
│
├── docs/
│   └── banco.sql
│
├── lib/
│   ├── main.dart
│   │
│   ├── models/
│   │   ├── analise_ia.dart
│   │   └── ocorrencia.dart
│   │
│   ├── screens/
│   │   ├── cadastro_screen.dart
│   │   ├── detalhes_screen.dart
│   │   └── home_screen.dart
│   │
│   ├── services/
│   │   ├── api_config.dart
│   │   ├── ia_service.dart
│   │   └── ocorrencia_service.dart
│   │
│   └── widgets/
│       ├── categoria_avatar.dart
│       ├── filtro_ocorrencias.dart
│       ├── ocorrencia_card.dart
│       ├── status_chip.dart
│       └── sugestao_ia_card.dart
│
├── test/
│   ├── models/
│   │   └── ocorrencia_test.dart
│   │
│   ├── screens/
│   │   ├── cadastro_ia_test.dart
│   │   ├── cadastro_screen_test.dart
│   │   └── home_screen_test.dart
│   │
│   └── services/
│       ├── ia_service_test.dart
│       └── ocorrencia_service_test.dart
│
├── web/
├── .gitignore
├── analysis_options.yaml
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

Os principais componentes reutilizáveis são:

- `CategoriaAvatar`: apresenta um ícone correspondente à categoria da ocorrência.
- `FiltroOcorrencias`: reúne os campos de pesquisa e filtragem.
- `OcorrenciaCard`: apresenta os registros na listagem.
- `StatusChip`: identifica visualmente a situação da ocorrência.
- `SugestaoIACard`: apresenta as sugestões produzidas pelo serviço de inteligência artificial.

A separação dos serviços permite manter as operações de comunicação com os sistemas externos independentes dos componentes visuais.

## 6. Telas da aplicação

### 6.1 Tela inicial

Apresenta o resumo das ocorrências, a listagem dos registros e os recursos de pesquisa e filtragem. Também permite acessar o cadastro de uma nova ocorrência.

<img width="1912" height="907" alt="image" src="https://github.com/user-attachments/assets/2ee109e0-a276-4478-aead-65a5f2195dcf" />

### 6.2 Cadastro de ocorrência

Permite registrar uma nova ocorrência, informando descrição, categoria e localização. A localização pode ser preenchida manualmente ou obtida automaticamente por meio do recurso de geolocalização.

<img width="1912" height="912" alt="image" src="https://github.com/user-attachments/assets/4bbc94f7-1599-47bb-8ee5-cf7bb66b4b64" />

### 6.3 Sugestão de análise por inteligência artificial

Apresenta as sugestões de classificação, prioridade e resumo geradas a partir da descrição informada. O usuário pode revisar o resultado antes de aplicá-lo ao cadastro.

<img width="791" height="792" alt="image" src="https://github.com/user-attachments/assets/b4725ea6-813a-45cd-b447-54ed7bc4448d" />

### 6.4 Detalhes da ocorrência

Apresenta a descrição, categoria, situação, data, localização e eventuais informações sugeridas pela inteligência artificial. Também permite acessar a edição do registro.

<img width="797" height="686" alt="image" src="https://github.com/user-attachments/assets/b6799b21-7c66-4668-9ff0-26b03bfe08ce" />

## 7. Plataforma e configuração do ambiente

**Plataforma de execução:** Flutter Web.

**Navegador utilizado para execução:** Google Chrome.

**Versão do Flutter:** Flutter 3.47.4 

**Restrição de versão do Dart:** `^3.13.3`, conforme declarado no `pubspec.yaml`.

### Pré-requisitos

- Flutter SDK instalado e configurado.
- Dart SDK compatível com a restrição declarada no projeto.
- Google Chrome.
- Acesso à internet.
- Projeto configurado no Supabase.

### Como executar a aplicação

1. Clone o repositório:

```bash
git clone https://github.com/LauraaaCunha/Trabalho-dev-mobile.git
```

2. Entre no diretório do projeto:

```bash
cd Trabalho-dev-mobile
```

3. Instale as dependências:

```bash
flutter pub get
```

4. Confira a configuração do Supabase no arquivo `lib/services/api_config.dart`.

5. Execute a aplicação no Chrome:

```bash
flutter run -d chrome
```

Para gerar a versão de produção da aplicação web:

```bash
flutter build web
```

## 8. Acesso a dados: integração com API REST

O projeto utiliza a **Alternativa B do enunciado: consumo de API REST**.

O Supabase é utilizado como backend, disponibilizando uma API REST que permite a comunicação com um banco de dados PostgreSQL.

Os registros são armazenados remotamente, não dependendo de persistência local no dispositivo.

### Operações implementadas

| Método HTTP | Operação | Descrição |
|---|---|---|
| GET | Listagem | Consulta as ocorrências cadastradas e recupera os registros mais recentes primeiro. |
| POST | Cadastro | Envia uma nova ocorrência para armazenamento no banco de dados. |
| PATCH | Edição | Atualiza os dados de uma ocorrência já cadastrada. |
| POST | Análise por IA | Envia uma descrição à função de análise textual disponibilizada no Supabase. |

As operações de consulta, cadastro e edição são realizadas pelo serviço `OcorrenciaService`, localizado em `lib/services/ocorrencia_service.dart`.

Os dados recebidos da API são convertidos em objetos Dart por meio dos modelos definidos no diretório `lib/models/`.

### Modelo de dados

A tabela principal utilizada é `public.ocorrencias`.

| Campo | Descrição |
|---|---|
| `id` | Identificador do registro. |
| `descricao` | Descrição textual da ocorrência. |
| `categoria` | Categoria selecionada. |
| `latitude` | Latitude da localização, quando informada. |
| `longitude` | Longitude da localização, quando informada. |
| `data` | Data e horário do registro. |
| `status` | Situação atual da ocorrência. |
| `prioridade` | Prioridade sugerida pela IA, quando aplicada. |
| `resumo` | Resumo sugerido pela IA, quando aplicado. |

### Configuração do banco de dados

Para configurar o banco de dados:

1. Acesse o painel do projeto no Supabase.
2. Abra o **SQL Editor**.
3. Execute o conteúdo do arquivo [`docs/banco.sql`](docs/banco.sql).

O script cria a tabela `public.ocorrencias`, habilita o Row Level Security (RLS) e configura as permissões necessárias para a demonstração.

**Observação sobre as permissões:** a configuração disponibilizada no repositório permite que visitantes anônimos consultem, cadastrem e editem ocorrências. Essas permissões foram adotadas para facilitar a demonstração acadêmica, mas não são adequadas para um sistema de produção.

## 9. Configuração de credenciais e conexão com o Supabase

As informações de conexão com o Supabase estão centralizadas em:

```text
lib/services/api_config.dart
```

O arquivo contém:

- `supabaseUrl`: endereço do projeto Supabase.
- `chavePublica`: chave publicável utilizada nas requisições do aplicativo.

Para utilizar outro projeto Supabase, atualize essas informações com os valores correspondentes ao novo projeto.

A chave publicável é destinada ao uso em aplicações cliente. Ela não deve ser confundida com credenciais administrativas.

**Nunca inclua no código Flutter ou no repositório:**

- Chaves `service_role`;
- Chaves secretas de provedores de inteligência artificial;
- Senhas administrativas;
- Tokens privados de acesso.

O projeto não possui autenticação de usuários. Portanto, não existem credenciais de demonstração ou usuários de teste para login.

## 10. Recurso adicional: geolocalização e inteligência artificial

Além dos recursos fundamentais solicitados no enunciado, o projeto implementa funcionalidades adicionais pesquisadas e integradas à proposta.

### 10.1 Geolocalização

**Tecnologia utilizada:** pacote `geolocator`.

A funcionalidade permite que o usuário obtenha sua posição geográfica atual por meio do dispositivo ou navegador, preenchendo automaticamente os campos de latitude e longitude do formulário.

O funcionamento envolve:

1. Verificação da disponibilidade do serviço de localização.
2. Verificação e solicitação da permissão de acesso à localização.
3. Obtenção das coordenadas atuais.
4. Preenchimento automático dos campos correspondentes.
5. Apresentação de mensagens de sucesso ou erro.

A localização permanece opcional, sendo possível informar as coordenadas manualmente.

Referência: [Geolocator – documentação do pacote](https://pub.dev/packages/geolocator).

### 10.2 Análise textual por inteligência artificial

**Tecnologias utilizadas:** Supabase Edge Functions e serviço externo de inteligência artificial configurado no backend.

A funcionalidade permite enviar a descrição de uma ocorrência para análise textual. A partir do conteúdo informado, o serviço retorna sugestões de:

- Categoria da ocorrência;
- Nível de prioridade;
- Resumo do relato;
- Justificativa da análise.

O fluxo de utilização é:

Acesse o projeto no Supabase.
Entre em Edge Functions e crie uma função chamada analisar-ocorrencia.
Copie o conteúdo do arquivo index.ts para o editor.
Configure a variável secreta GEMINI_API_KEY.
Publique a função.

A chave da API Gemini permanece armazenada nos secrets do Supabase, não sendo disponibilizada no aplicativo Flutter.
Observação: o código mantido no GitHub é a versão de referência para consulta e manutenção. Alterações feitas diretamente no painel do Supabase precisam ser atualizadas manualmente no repositório.

A IA atua como ferramenta de apoio ao preenchimento. A classificação não é considerada definitiva, e a decisão de aplicar as sugestões permanece com o usuário.

Referência: [Supabase Edge Functions – documentação oficial](https://supabase.com/docs/guides/functions).

## 11. Testes e análise estática

O projeto possui testes automatizados organizados por responsabilidade:

- `test/models`: testes relacionados aos modelos de dados.
- `test/screens`: testes relacionados às telas e funcionalidades da interface.
- `test/services`: testes dos serviços de comunicação com as APIs.

Para executar os testes:

```bash
flutter test
```

Para realizar a análise estática:

```bash
flutter analyze
```

## 12. Limitações conhecidas e cuidados de utilização

- As ocorrências são registros colaborativos e não possuem verificação oficial.
- A aplicação não substitui os canais de comunicação dos órgãos responsáveis por emergências.
- O projeto não possui autenticação de usuários.
- As permissões configuradas no SQL são abertas para fins de demonstração acadêmica e permitem alterações anônimas nos registros.
- A aplicação não implementa exclusão de ocorrências.
- A análise realizada pela inteligência artificial pode apresentar classificações ou resumos incorretos. Por esse motivo, seus resultados devem ser revisados pelo usuário.
- O funcionamento da consulta, do cadastro e da edição depende da disponibilidade da API Supabase.
- A funcionalidade de análise por IA depende da disponibilidade e da configuração da Edge Function e do serviço externo utilizado.
- A geolocalização depende da disponibilidade do serviço e da concessão de permissão pelo dispositivo ou navegador.

## 13. Fluxo de telas

O diagrama abaixo apresenta as principais telas da aplicação e os caminhos de navegação entre elas.

**Arquivo:** `docs/fluxo-telas.png`

![Fluxo de telas do Alerta Bairro](docs/fluxo-telas.png)

## 14. Demonstração em vídeo

O vídeo de demonstração apresenta o funcionamento da aplicação, incluindo a navegação entre telas, o cadastro e a edição de ocorrências, a integração com a API, a validação de dados, a geolocalização e o recurso adicional de inteligência artificial.

**Vídeo:** https://youtu.be/u5uFlPltj4U?si=qzxQFI6XwT506cPx

O código-fonte completo, os arquivos de configuração, os modelos, os serviços, as telas, os componentes reutilizáveis e os testes estão disponíveis no GitHub:

[https://github.com/LauraaaCunha/Trabalho-dev-mobile](https://github.com/LauraaaCunha/Trabalho-dev-mobile)

## 14. Validação e tratamento de erros

O aplicativo também possui validações para evitar registros incompletos ou inconsistentes.
Por exemplo, a descrição é obrigatória e precisa ter pelo menos dez caracteres. A categoria também é obrigatória.
As coordenadas precisam respeitar os limites geográficos válidos, e latitude e longitude devem ser informadas juntas ou permanecer ambas vazias.
Antes de cadastrar ou atualizar um registro, o aplicativo solicita uma confirmação ao usuário.
Também foram implementados tratamentos para problemas de conexão, demora na resposta do servidor, falta de permissões e respostas inesperadas da API. Nesses casos, são apresentadas mensagens compreensíveis, em vez de simplesmente interromper a aplicação.

<img width="746" height="870" alt="gif tratamento de erros (1)" src="https://github.com/user-attachments/assets/68f215fa-4193-49b3-8ca2-a7053222c22c" />











