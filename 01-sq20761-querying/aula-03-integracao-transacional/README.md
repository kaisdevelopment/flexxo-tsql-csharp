# Aula 03 — Integração transacional

**Data:** 05/12/2026 · **Carga horária:** 4h · **Módulo:** Microsoft SQ 20761

## Objetivos

- Compreender o fluxo de integração incremental entre `EasyMES.SapOrder` e `dbo.ProductionOrders`.
- Usar `Change Tracking` para identificar alterações desde a versão armazenada em `dbo.SyncControl`.
- Separar a transação de negócio (Bloco 1) dos efeitos pós-`COMMIT` (Bloco 2).
- Reter identificadores processados em `@Rastro` e gravar o resultado em `dbo.SyncLog`.

## Laboratório

Execute [`01_padrao_pos_commit_e_log.sql`](./01_padrao_pos_commit_e_log.sql) em `FabricaLab`. A configuração de Change Tracking e Snapshot Isolation requer permissão administrativa de laboratório; o script verifica e habilita os recursos quando necessário. A primeira execução realiza carga inicial; as seguintes processam alterações incrementais.

O exemplo é didático, sintético e idempotente para pedidos existentes. O Bloco 2 grava a trilha e avança o marcador somente depois da confirmação do Bloco 1.
