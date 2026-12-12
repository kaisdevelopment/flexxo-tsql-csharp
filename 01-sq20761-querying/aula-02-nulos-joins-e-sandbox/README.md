# Aula 02 — Nulos, JOINs e Sandbox

**Data:** 28/11/2026 · **Carga horária:** 4h · **Módulo:** Microsoft SQ 20761

## Objetivos

- Interpretar a lógica trivalente e tratar `NULL` com `IS NULL`, `ISNULL` e `COALESCE`.
- Construir expressões com `CASE` e converter dados com `TRY_CONVERT`.
- Combinar tabelas com `JOIN` e testar presença com `EXISTS`.
- Executar DML demonstrativo sob o Kit Sandbox Anti-Lock.

## Laboratório

Execute [`01_lab_fabrica_base.sql`](./01_lab_fabrica_base.sql) no banco didático `FabricaLab`. O script cria apenas objetos e registros sintéticos de `EasyMES.SapOrder`, `dbo.ProductionOrders`, `dbo.SyncControl` e `dbo.SyncLog`.

O bloco de DML de demonstração termina em `ROLLBACK`. Use uma janela dedicada, confira o banco selecionado e não o execute dentro de uma transação externa.
