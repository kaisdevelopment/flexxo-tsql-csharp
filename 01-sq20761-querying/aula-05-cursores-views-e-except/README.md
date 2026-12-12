# Aula 05 — Cursores, Views e EXCEPT

**Próxima Aula — 16/12/2026 — 3h**

## Objetivos planejados

- Reconhecer a anatomia de um cursor e comparar seu custo com uma solução set-based.
- Executar benchmark reproduzível com 5.000 linhas sintéticas.
- Validar paridade de resultados em ambas as direções com `EXCEPT`.
- Revisar Indexed Views com `WITH SCHEMABINDING` e consulta explícita `NOEXPAND`.

## Roteiro de laboratório

1. [`01_scanner_cursores.sql`](./01_scanner_cursores.sql) — varredura de módulos SQL do banco atual à procura de referências a cursores.
2. [`02_benchmark_cursor_vs_setbased.sql`](./02_benchmark_cursor_vs_setbased.sql) — comparação de cursor e operação em conjunto com dados artificiais.
3. [`03_indexed_views_noexpand.sql`](./03_indexed_views_noexpand.sql) — criação/consulta de Indexed View e validação de resultados.

Os exemplos não acessam sistemas externos e não contêm dados de produção.
