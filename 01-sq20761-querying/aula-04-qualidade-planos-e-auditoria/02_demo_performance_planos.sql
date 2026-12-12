/*
    Aula 04 - Leitura de planos e métricas de IO
    Requer a base didática FabricaLab e dbo.ProductionOrders.
    Ative Include Actual Execution Plan no SSMS antes de executar.
*/
SET NOCOUNT ON;
GO

IF DB_NAME() <> N'FabricaLab'
    THROW 51000, 'Conecte-se ao banco didático FabricaLab antes de continuar.', 1;
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- Compare o plano e as leituras de uma busca por chave indexada.
SELECT p.ProductionOrderId, p.SourceOrderId, p.Status
FROM dbo.ProductionOrders AS p
WHERE p.ProductionOrderId = 1;

/*
    Demonstração de incompatibilidade: #Lookup usa varchar e a coluna
    ExternalOrderNumber usa nvarchar. Inspecione o plano para conversões
    implícitas; comportamento exato pode variar com versão e estimativas.
*/
CREATE TABLE #Lookup
(
    OrderNumber varchar(40) NOT NULL
);

INSERT INTO #Lookup (OrderNumber) VALUES ('LAB-1001');

SELECT p.ProductionOrderId, p.OrderNumber
FROM dbo.ProductionOrders AS p
INNER JOIN #Lookup AS l
    ON p.OrderNumber = l.OrderNumber;

-- Alinhar tipos evita incompatibilidade desnecessária na comparação.
CREATE TABLE #LookupUnicode
(
    OrderNumber nvarchar(40) NOT NULL
);

INSERT INTO #LookupUnicode (OrderNumber) VALUES (N'LAB-1001');

SELECT p.ProductionOrderId, p.OrderNumber
FROM dbo.ProductionOrders AS p
INNER JOIN #LookupUnicode AS l
    ON p.OrderNumber = l.OrderNumber;

DROP TABLE #LookupUnicode;
DROP TABLE #Lookup;

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
GO
