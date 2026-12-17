/*
    Aula 05 - Indexed View sintética e leitura com NOEXPAND.
    Execute conectado ao banco didático FabricaLab.
*/
SET NOCOUNT ON;
GO

IF DB_NAME() <> N'FabricaLab'
    THROW 51000, 'Conecte-se ao banco didático FabricaLab antes de continuar.', 1;
GO

IF SCHEMA_ID(N'EasyMES') IS NULL
    EXEC(N'CREATE SCHEMA EasyMES AUTHORIZATION dbo;');
GO

-- O laboratório cria a fonte apenas se ela ainda não existir.
IF OBJECT_ID(N'EasyMES.sap_ord_header', N'U') IS NULL
BEGIN
    CREATE TABLE EasyMES.sap_ord_header
    (
        OrderId int NOT NULL
            CONSTRAINT PK_sap_ord_header PRIMARY KEY,
        OrderStatus nvarchar(20) NOT NULL,
        Quantity decimal(12, 3) NOT NULL
    );

    INSERT INTO EasyMES.sap_ord_header (OrderId, OrderStatus, Quantity)
    VALUES
        (1, N'PENDENTE', 12.000),
        (2, N'PENDENTE', 4.500),
        (3, N'LIBERADA', 8.000);
END;
GO

IF OBJECT_ID(N'dbo.vw_ResumoOrdens_Indexada', N'V') IS NOT NULL
    DROP VIEW dbo.vw_ResumoOrdens_Indexada;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

CREATE VIEW dbo.vw_ResumoOrdens_Indexada
WITH SCHEMABINDING
AS
    SELECT h.OrderStatus,
           COUNT_BIG(*) AS OrderCount,
           SUM(h.Quantity) AS TotalQuantity
    FROM EasyMES.sap_ord_header AS h
    GROUP BY h.OrderStatus;
GO

CREATE UNIQUE CLUSTERED INDEX CUX_vw_ResumoOrdens_Indexada_OrderStatus
    ON dbo.vw_ResumoOrdens_Indexada (OrderStatus);
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- Sem hint: compare o plano escolhido pelo otimizador.
SELECT v.OrderStatus, v.OrderCount, v.TotalQuantity
FROM dbo.vw_ResumoOrdens_Indexada AS v
ORDER BY v.OrderStatus;

-- SQL Server Express/Standard: solicite explicitamente o índice da view.
SELECT v.OrderStatus, v.OrderCount, v.TotalQuantity
FROM dbo.vw_ResumoOrdens_Indexada AS v WITH (NOEXPAND)
ORDER BY v.OrderStatus;

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
GO
