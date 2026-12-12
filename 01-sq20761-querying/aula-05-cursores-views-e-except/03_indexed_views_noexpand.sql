/*
    Aula 05 - Indexed View com SCHEMABINDING e consulta NOEXPAND
    Execute em FabricaLab. O script cria/atualiza a view didática e seu índice.
*/
SET NOCOUNT ON;
GO

IF DB_NAME() <> N'FabricaLab'
    THROW 51000, 'Conecte-se ao banco didático FabricaLab antes de continuar.', 1;
GO

CREATE OR ALTER VIEW dbo.vProductionOrderSummary
WITH SCHEMABINDING
AS
    SELECT Status, COUNT_BIG(*) AS OrderCount
    FROM dbo.ProductionOrders
    GROUP BY Status;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'dbo.vProductionOrderSummary')
      AND name = N'UX_vProductionOrderSummary_Status'
)
BEGIN
    CREATE UNIQUE CLUSTERED INDEX UX_vProductionOrderSummary_Status
        ON dbo.vProductionOrderSummary (Status);
END;
GO

-- NOEXPAND solicita o uso direto do índice da Indexed View.
SELECT Status, OrderCount
FROM dbo.vProductionOrderSummary WITH (NOEXPAND)
ORDER BY Status;

-- Validação bidirecional; ambas as consultas devem retornar zero linhas.
SELECT Status, COUNT_BIG(*) AS OrderCount
FROM dbo.ProductionOrders
GROUP BY Status
EXCEPT
SELECT Status, OrderCount
FROM dbo.vProductionOrderSummary WITH (NOEXPAND);

SELECT Status, OrderCount
FROM dbo.vProductionOrderSummary WITH (NOEXPAND)
EXCEPT
SELECT Status, COUNT_BIG(*) AS OrderCount
FROM dbo.ProductionOrders
GROUP BY Status;
GO
