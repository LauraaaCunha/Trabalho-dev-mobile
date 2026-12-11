-- Banco de dados do Alerta Bairro (Supabase / PostgreSQL).
-- Execute uma vez no SQL Editor do Supabase.

create table if not exists public.ocorrencias (
  id bigint generated always as identity primary key,
  descricao text not null,
  categoria text not null,
  latitude double precision,
  longitude double precision,
  data timestamptz not null default now(),
  status text not null default 'aberta',
  prioridade text,
  resumo text
);

-- Garante as colunas caso a tabela já tenha sido criada numa versão anterior.
alter table public.ocorrencias
  add column if not exists prioridade text,
  add column if not exists resumo text;

alter table public.ocorrencias enable row level security;

-- Permissões de demonstração para o aplicativo sem autenticação.
-- ATENÇÃO: qualquer visitante anônimo poderá consultar, cadastrar e editar
-- qualquer ocorrência. Não use estas políticas em um sistema de produção.
drop policy if exists "Qualquer pessoa pode consultar" on public.ocorrencias;
drop policy if exists "Qualquer pessoa pode cadastrar" on public.ocorrencias;
drop policy if exists "Qualquer pessoa pode editar (demonstracao)" on public.ocorrencias;

create policy "Qualquer pessoa pode consultar"
  on public.ocorrencias
  for select
  to anon
  using (true);

create policy "Qualquer pessoa pode cadastrar"
  on public.ocorrencias
  for insert
  to anon
  with check (true);

create policy "Qualquer pessoa pode editar (demonstracao)"
  on public.ocorrencias
  for update
  to anon
  using (true)
  with check (true);

grant select, insert, update
  on table public.ocorrencias
  to anon;

grant usage, select
  on sequence public.ocorrencias_id_seq
  to anon;

-- Registros fictícios para testar a listagem. Execute este bloco apenas
-- se desejar dados de demonstração; ele adiciona três registros por execução.
-- insert into public.ocorrencias (descricao, categoria, latitude, longitude, status)
-- values
--   ('Rua alagada perto da praça. Carros não conseguem passar.', 'alagamento', -30.0346, -51.2177, 'aberta'),
--   ('Árvore caída sobre a calçada e bloqueando parte da via.', 'arvoreCaida', -28.2628, -52.4067, 'emVerificacao'),
--   ('Pequeno deslizamento de terra na encosta.', 'deslizamento', -29.6842, -53.8069, 'resolvida');
