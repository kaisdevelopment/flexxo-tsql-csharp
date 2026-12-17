/*
    Aula 05 - Padrão sintético para deduplicação e prevenção de Erro 2627.
    Execute conectado ao banco didático FabricaLab.
*/
SET NOCOUNT ON;
GO

IF DB_NAME() <> N'FabricaLab'
    THROW 51000, 'Conecte-se ao banco didático FabricaLab antes de continuar.', 1;
GO

CREATE TABLE #Entrada_Ordens
(
    OrderId int NOT NULL PRIMARY KEY,
    OrderNumber nvarchar(30) NOT NULL
);

INSERT INTO #Entrada_Ordens (OrderId, OrderNumber)
VALUES (101, N'LAB-00101'), (102, N'LAB-00102'), (103, N'LAB-00103');

CREATE TABLE #Entrada_Roteiros
(
    RouteRowId int IDENTITY(1,1) NOT NULL PRIMARY KEY,
    OrderId int NOT NULL,
    ItemCode nvarchar(20) NOT NULL,
    OperationCode nvarchar(20) NOT NULL,
    SequenceNo int NOT NULL,
    WorkCenterCode nvarchar(20) NOT NULL,
    RevisionNo int NOT NULL
);

INSERT INTO #Entrada_Roteiros
    (OrderId, ItemCode, OperationCode, SequenceNo, WorkCenterCode, RevisionNo)
VALUES
    (101, N'ITEM-A', N'OP-10', 10, N'WC-01', 1),
    (101, N'ITEM-A', N'OP-10', 10, N'WC-01', 1),
    (102, N'ITEM-B', N'OP-20', 20, N'WC-02', 1),
    (103, N'ITEM-C', N'OP-30', 30, N'WC-03', 1);

CREATE TABLE #Chaveamento
(
    OrderId int NOT NULL,
    ItemCode nvarchar(20) NOT NULL,
    LinkCode nvarchar(20) NOT NULL
);

-- Duas correspondências para a mesma ordem ilustram o fan-out de um JOIN.
INSERT INTO #Chaveamento (OrderId, ItemCode, LinkCode)
VALUES
    (101, N'ITEM-A', N'LINK-A1'),
    (101, N'ITEM-A', N'LINK-A2'),
    (102, N'ITEM-B', N'LINK-B1'),
    (103, N'ITEM-C', N'LINK-C1');

CREATE TABLE #ItensBloqueados
(
    ItemCode nvarchar(20) NOT NULL PRIMARY KEY,
    BlockReason nvarchar(40) NOT NULL
);

INSERT INTO #ItensBloqueados (ItemCode, BlockReason)
VALUES (N'ITEM-C', N'Bloqueio didático');

CREATE TABLE #Saida_Roteiros
(
    OrderId int NOT NULL,
    ItemCode nvarchar(20) NOT NULL,
    OperationCode nvarchar(20) NOT NULL,
    SequenceNo int NOT NULL,
    WorkCenterCode nvarchar(20) NOT NULL,
    RevisionNo int NOT NULL,
    CONSTRAINT PK_Saida_Roteiros PRIMARY KEY
    (
        OrderId, ItemCode, OperationCode, SequenceNo, WorkCenterCode, RevisionNo
    )
);

-- Inspecione duplicidades de origem na granularidade da chave de saída.
SELECT r.OrderId, r.ItemCode, r.OperationCode, r.SequenceNo,
       r.WorkCenterCode, r.RevisionNo, COUNT(*) AS SourceRows
FROM #Entrada_Roteiros AS r
GROUP BY r.OrderId, r.ItemCode, r.OperationCode, r.SequenceNo,
         r.WorkCenterCode, r.RevisionNo
HAVING COUNT(*) > 1;

;WITH RankedRoutes AS
(
    SELECT r.OrderId, r.ItemCode, r.OperationCode, r.SequenceNo,
           r.WorkCenterCode, r.RevisionNo,
           ROW_NUMBER() OVER
           (
               PARTITION BY r.OrderId, r.ItemCode, r.OperationCode,
                            r.SequenceNo, r.WorkCenterCode, r.RevisionNo
               ORDER BY r.RouteRowId
           ) AS RowNum
    FROM #Entrada_Roteiros AS r
    INNER JOIN #Entrada_Ordens AS o
        ON o.OrderId = r.OrderId
    WHERE EXISTS
    (
        SELECT 1
        FROM #Chaveamento AS k
        WHERE k.OrderId = r.OrderId
          AND k.ItemCode = r.ItemCode
    )
      AND NOT EXISTS
    (
        SELECT 1
        FROM #ItensBloqueados AS b
        WHERE b.ItemCode = r.ItemCode
    )
)
INSERT INTO #Saida_Roteiros
    (OrderId, ItemCode, OperationCode, SequenceNo, WorkCenterCode, RevisionNo)
SELECT OrderId, ItemCode, OperationCode, SequenceNo, WorkCenterCode, RevisionNo
FROM RankedRoutes
WHERE RowNum = 1;

SELECT OrderId, ItemCode, OperationCode, SequenceNo, WorkCenterCode, RevisionNo
FROM #Saida_Roteiros
ORDER BY OrderId, SequenceNo;

-- Demonstre a proteção: a duplicata esperada é capturada e identificada como 2627.
BEGIN TRY
    INSERT INTO #Saida_Roteiros
        (OrderId, ItemCode, OperationCode, SequenceNo, WorkCenterCode, RevisionNo)
    SELECT TOP (1) OrderId, ItemCode, OperationCode, SequenceNo,
                   WorkCenterCode, RevisionNo
    FROM #Saida_Roteiros
    ORDER BY OrderId, SequenceNo, ItemCode, OperationCode,
             WorkCenterCode, RevisionNo;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 2627
        SELECT ERROR_NUMBER() AS ExpectedErrorNumber,
               N'A PK composta impediu a duplicata.' AS Result;
    ELSE
        THROW;
END CATCH;

-- Rastreador de etapas: UNION ALL mantém cada ocorrência para diagnóstico.
SELECT N'ENTRADA_ORDENS' AS StageName,
       o.OrderId,
       CONVERT(nvarchar(20), NULL) AS ItemCode,
       o.OrderNumber AS Detail
FROM #Entrada_Ordens AS o
UNION ALL
SELECT N'CHAVEAMENTO',
       k.OrderId,
       k.ItemCode,
       k.LinkCode
FROM #Chaveamento AS k
UNION ALL
SELECT N'SAIDA_ROTEIROS',
       r.OrderId,
       r.ItemCode,
       CONCAT(r.OperationCode, N'/', r.WorkCenterCode) AS Detail
FROM #Saida_Roteiros AS r
ORDER BY OrderId, StageName, ItemCode;
GO
