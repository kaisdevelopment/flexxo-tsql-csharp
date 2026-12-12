# Aula 04 — Qualidade, planos e auditoria

**Data:** 12/12/2026 · **Carga horária:** 2h · **Módulo:** Microsoft SQ 20761

## Objetivos

- Comparar `NOT IN` e `NOT EXISTS`, incluindo os efeitos de `NULL`.
- Ler planos de execução e métricas de IO/tempo.
- Identificar conversões implícitas e compreender quando um scan é esperado.
- Explorar metadados do banco didático usando o catálogo `sys`.

## Roteiro de laboratório

1. [`01_demo_not_in_vs_not_exists.sql`](./01_demo_not_in_vs_not_exists.sql) — demonstração de lógica e forma segura de expressar ausência.
2. [`02_demo_performance_planos.sql`](./02_demo_performance_planos.sql) — leitura do plano real, `Table Scan`, `Clustered Index Scan`, `CONVERT_IMPLICIT` e `STATISTICS IO/TIME`.
3. [`03_raio_x_catalogo_dba.sql`](./03_raio_x_catalogo_dba.sql) — três consultas ao catálogo: tabelas, módulos e tipos de coluna.

Os scripts são somente de leitura, exceto a criação de estruturas temporárias da demonstração de planos. Trabalhe exclusivamente em `FabricaLab`.
