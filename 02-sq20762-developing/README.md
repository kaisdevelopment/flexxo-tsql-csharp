# Módulo 2 — Microsoft SQ 20762: Developing SQL Databases

**Carga horária planejada:** 20h · **Pré-requisito recomendado:** Módulo 1 — SQ 20761

## Objetivo

Desenvolver e manter bancos relacionais com ênfase em modelagem física, integridade, índices, programação no servidor, concorrência e formatos de dados modernos.

## Roteiro planejado

1. Modelagem relacional e física; chaves e integridade declarativa com `PRIMARY KEY`, `FOREIGN KEY` e `CHECK`.
2. Índices clustered e nonclustered, colunas `INCLUDE`, estatísticas e introdução a Columnstore.
3. Stored Procedures, tratamento de erros e transações com `XACT_ABORT`.
4. Locks, bloqueios e deadlocks em duas sessões independentes; uso didático de `sp_getapplock`.
5. `Change Tracking`, Temporal Tables, triggers DML, UDFs, Indexed Views e JSON nativo.

## Conexão com o Módulo 1

O cenário `FabricaLab` e as tabelas sintéticas `EasyMES.SapOrder`, `dbo.ProductionOrders`, `dbo.SyncControl` e `dbo.SyncLog` continuam como base dos exercícios. Os padrões de `NOT EXISTS`, idempotência, Sandbox e pós-`COMMIT` passam a ser implementados com integridade declarativa, procedimentos armazenados e testes de concorrência.

As práticas usam logins isolados e sessões simultâneas no laboratório dedicado SQL Server 2022. Não use dados produtivos ou credenciais compartilhadas.
