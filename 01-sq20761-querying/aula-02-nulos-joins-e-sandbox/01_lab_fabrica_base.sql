/*
    Aula 02 - Base didática FabricaLab
    Execute conectado ao banco FabricaLab. Todos os registros são sintéticos.
    O bloco final é um sandbox e termina com ROLLBACK.
*/
SET NOCOUNT ON;
GO

IF SCHEMA_ID(N'EasyMES') IS NULL
    EXEC(N'CREATE SCHEMA EasyMES AUTHORIZATION dbo;');
GO

IF OBJECT_ID(N'EasyMES.SapOrder', N'U') IS NULL
BEGIN
    CREATE TABLE EasyMES.SapOrder
    (
        OrderId int NOT NULL CONSTRAINT PK_SapOrder PRIMARY KEY,
        OrderNumber nvarchar(40) NOT NULL,
        ItemCode nvarchar(40) NOT NULL,
        Quantity decimal(12, 3) NOT NULL,
        RequestedAt datetime2(0) NULL,
        IsReleased bit NOT NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.ProductionOrders', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ProductionOrders
    (
        ProductionOrderId int IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_ProductionOrders PRIMARY KEY CLUSTERED,
        SourceOrderId int NOT NULL
            CONSTRAINT UQ_ProductionOrders_SourceOrderId UNIQUE,
        OrderNumber nvarchar(40) NOT NULL,
        ItemCode nvarchar(40) NOT NULL,
        Quantity decimal(12, 3) NOT NULL,
        Status nvarchar(20) NOT NULL,
        CompletedAt datetime2(0) NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.SyncControl', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.SyncControl
    (
        SyncControlId tinyint NOT NULL
            CONSTRAINT PK_SyncControl PRIMARY KEY
            CONSTRAINT CK_SyncControl_Singleton CHECK (SyncControlId = 1),
        LastSyncVersion bigint NULL,
        UpdatedAt datetime2(0) NOT NULL
            CONSTRAINT DF_SyncControl_UpdatedAt DEFAULT SYSUTCDATETIME()
    );
END;
GO

IF OBJECT_ID(N'dbo.SyncLog', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.SyncLog
    (
        SyncLogId bigint IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_SyncLog PRIMARY KEY CLUSTERED,
        EventName nvarchar(80) NOT NULL,
        Detail nvarchar(400) NULL,
        CreatedAt datetime2(0) NOT NULL
            CONSTRAINT DF_SyncLog_CreatedAt DEFAULT SYSUTCDATETIME()
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.SyncControl WHERE SyncControlId = 1)
BEGIN
    INSERT INTO dbo.SyncControl (SyncControlId, LastSyncVersion)
    VALUES (1, NULL);
END;
GO

IF NOT EXISTS (SELECT 1 FROM EasyMES.SapOrder)
BEGIN
    INSERT INTO EasyMES.SapOrder
        (OrderId, OrderNumber, ItemCode, Quantity, RequestedAt, IsReleased)
    VALUES
        (1001, N'LAB-1001', N'ITEM-A', 12.000, '20261121T08:00:00', 1),
        (1002, N'LAB-1002', N'ITEM-B',  4.500, NULL,                  1),
        (1003, N'LAB-1003', N'ITEM-C',  8.000, '20261122T09:30:00', 0);
END;
GO

-- Demonstração de leitura: um JOIN e um predicado de ausência sem NOT IN.
SELECT s.OrderId, s.OrderNumber, s.ItemCode, s.Quantity, p.Status
FROM EasyMES.SapOrder AS s
LEFT JOIN dbo.ProductionOrders AS p
    ON p.SourceOrderId = s.OrderId
WHERE s.IsReleased = 1;
GO

SELECT s.OrderId, s.OrderNumber
FROM EasyMES.SapOrder AS s
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.ProductionOrders AS p
    WHERE p.SourceOrderId = s.OrderId
);
GO

-- Sandbox: execute em janela dedicada, sem transação externa.
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.ProductionOrders
        (SourceOrderId, OrderNumber, ItemCode, Quantity, Status)
    SELECT s.OrderId, s.OrderNumber, s.ItemCode, s.Quantity, N'PENDENTE'
    FROM EasyMES.SapOrder AS s
    WHERE s.IsReleased = 1
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.ProductionOrders AS p
          WHERE p.SourceOrderId = s.OrderId
      );

    SELECT ProductionOrderId, SourceOrderId, Status
    FROM dbo.ProductionOrders;

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO
