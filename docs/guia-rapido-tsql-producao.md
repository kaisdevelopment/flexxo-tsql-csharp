# Guia rápido T-SQL: consulta do aluno

Os exemplos usam somente o banco didático `FabricaLab` e suas tabelas sintéticas. Confirme sempre o contexto da conexão antes de executar qualquer alteração.

## Lógica trivalente e `NULL`

No SQL Server, uma comparação com `NULL` resulta em `UNKNOWN`, não em `TRUE` ou `FALSE`. Um filtro `WHERE` retorna apenas linhas cuja condição avalia como `TRUE`.

```sql
-- IS NULL é a forma correta de testar ausência de valor.
SELECT p.ProductionOrderId
FROM dbo.ProductionOrders AS p
WHERE p.CompletedAt IS NULL;
```

Use `NOT EXISTS` para expressar ausência de correspondência sem a armadilha de `NULL` que afeta `NOT IN`:

```sql
SELECT s.OrderId
FROM EasyMES.SapOrder AS s
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.ProductionOrders AS p
    WHERE p.SourceOrderId = s.OrderId
);
```

Se uma subconsulta usada com `NOT IN` produzir ao menos um `NULL`, o resultado pode ser `UNKNOWN` para todas as linhas não correspondentes. `NOT EXISTS` correlaciona a busca linha a linha e não sofre esse efeito.

## Kit Sandbox Anti-Lock

Use este padrão somente em uma janela dedicada, sem transação iniciada por outro script. O `ROLLBACK` desfaz as alterações controladas do exercício tanto no caminho normal quanto no de erro.

```sql
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- DML didático e deliberadamente controlado entra aqui.
    -- Exemplo: UPDATE dbo.ProductionOrders SET Status = Status
    --          WHERE ProductionOrderId = -1;

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
```

Não execute esse bloco dentro de uma transação externa: `ROLLBACK` pode encerrar a transação inteira da sessão. Remova o `ROLLBACK` apenas quando a aula pedir explicitamente uma confirmação persistente.

## Padrão pós-`COMMIT` com tabela de log

Separe a transação que aplica as alterações de negócio do trabalho posterior de integração ou notificação. Registre os identificadores afetados em uma variável de tabela e escreva a trilha em `dbo.SyncLog` somente após o `COMMIT`. Uma variável de tabela mantém suas linhas mesmo se uma transação for revertida; não a trate como armazenamento durável.

```sql
DECLARE @Rastro TABLE
(
    SourceOrderId int NOT NULL PRIMARY KEY
);

BEGIN TRY
    BEGIN TRANSACTION;

    -- O OUTPUT registra somente os pedidos efetivamente inseridos.
    INSERT INTO dbo.ProductionOrders
        (SourceOrderId, OrderNumber, ItemCode, Quantity, Status)
    OUTPUT inserted.SourceOrderId INTO @Rastro (SourceOrderId)
    SELECT s.OrderId, s.OrderNumber, s.ItemCode, s.Quantity, N'PENDENTE'
    FROM EasyMES.SapOrder AS s
    WHERE s.IsReleased = 1
      AND NOT EXISTS
    (
        SELECT 1
        FROM dbo.ProductionOrders AS p
        WHERE p.SourceOrderId = s.OrderId
    );

    COMMIT TRANSACTION;

    -- Bloco 2: efeito pós-COMMIT, deliberadamente desacoplado.
    INSERT INTO dbo.SyncLog (EventName, Detail, CreatedAt)
    SELECT N'PEDIDO_PROCESSADO',
           CONCAT(N'OrderId=', r.SourceOrderId),
           SYSUTCDATETIME()
    FROM @Rastro AS r;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
```

No exemplo de aula, alinhe a captura do rastro com o conjunto efetivamente processado. Se o Bloco 2 falhar depois do `COMMIT`, a alteração de negócio já está confirmada; a recuperação e a idempotência devem ser tratadas explicitamente.

## Leitura de Execution Plan e IO

Ative o plano de execução real no SSMS e observe o plano junto com:

```sql
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- Execute a consulta de laboratório a analisar.

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
```

- **Table Scan:** leitura de todas as linhas de uma heap. Pode ser adequada para tabelas pequenas ou consultas que precisam de muitas linhas.
- **Clustered Index Scan:** percorre o índice clustered. Um scan não é automaticamente um problema; avalie seletividade, linhas lidas e objetivo da consulta.
- **`CONVERT_IMPLICIT`:** conversão inserida pelo mecanismo por incompatibilidade de tipos. Confira se ocorre no lado indexado do predicado e alinhe os tipos dos parâmetros e colunas quando possível.
- **Logical Reads:** páginas lógicas lidas do cache, exibidas por `STATISTICS IO`; ajudam a comparar o volume de leitura, mas não substituem a análise do plano e do contexto.

Não otimize apenas pela presença de um operador. Correlacione plano, cardinalidade, logical reads, tempo e requisitos do exercício.

## CTE, `#temp`, existência, cursores e Indexed Views

- **CTE vs `#temp`:** uma CTE não materializa por definição; sua expressão é expandida pelo otimizador, que pode escolher um spool no plano. Uma tabela temporária é materializada em `tempdb`, pode receber índices e constraints como `PRIMARY KEY` e pode ajudar a validar chaves antes de gravar em uma tabela sem DDL disponível.
- **`INNER JOIN` vs `EXISTS`:** use `INNER JOIN` quando precisar trazer colunas da tabela relacionada. Um `JOIN` pode multiplicar linhas se houver várias correspondências; use `EXISTS` para validar que ao menos uma correspondência existe sem introduzir esse fan-out.
- **Cursor vs conjunto:** prefira operações Set-Based. Quando o processamento linha a linha for inevitável, `CURSOR LOCAL FAST_FORWARD` limita o escopo e permite leitura adiante; confira `CURSOR_STATUS` antes de fechar ou desalocar no `CATCH`.
- **Indexed Views:** SQL Server pode manter uma view indexada como estrutura persistida. Em SQL Server Express/Standard, solicite o índice da view com `WITH (NOEXPAND)` quando a consulta precisar usá-lo.

## Alerta sobre `READ UNCOMMITTED`

`READ UNCOMMITTED` (ou `NOLOCK`) pode expor leituras sujas, linhas duplicadas ou ausentes e resultados inconsistentes durante alterações concorrentes. Não é uma correção geral para bloqueios. Use-o apenas na demonstração didática de anomalias e escolha isolamento com base nos requisitos de consistência.
