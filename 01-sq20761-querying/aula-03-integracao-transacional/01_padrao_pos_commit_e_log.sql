/*
    Aula 03 - Change Tracking e padrão pós-COMMIT
    Requer FabricaLab e permissão para habilitar Change Tracking no banco.
    Todos os dados e objetos pertencem ao cenário didático sintético.
*/
SET NOCOUNT ON;
GO

IF DB_NAME() <> N'FabricaLab'
    THROW 51000, 'Conecte-se ao banco didático FabricaLab antes de continuar.', 1;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.change_tracking_databases
    WHERE database_id = DB_ID()
)
BEGIN
    EXEC(N'ALTER DATABASE FabricaLab SET CHANGE_TRACKING = ON
          (CHANGE_RETENTION = 2 DAYS, AUTO_CLEANUP = ON);');
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.change_tracking_tables
    WHERE object_id = OBJECT_ID(N'EasyMES.SapOrder')
)
BEGIN
    ALTER TABLE EasyMES.SapOrder
        ENABLE CHANGE_TRACKING WITH (TRACK_COLUMNS_UPDATED = ON);
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.databases
    WHERE database_id = DB_ID()
      AND snapshot_isolation_state = 1
)
BEGIN
    EXEC(N'ALTER DATABASE FabricaLab SET ALLOW_SNAPSHOT_ISOLATION ON;');
END;
GO

SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

DECLARE @LastSyncVersion bigint;
DECLARE @NextSyncVersion bigint;
DECLARE @IsInitialLoad bit;
DECLARE @Rastro TABLE
(
    SourceOrderId int NOT NULL PRIMARY KEY,
    ChangeOperation nchar(1) NOT NULL
);

BEGIN TRY
    /*
        Demonstração: o conteúdo de uma variável de tabela não é desfeito por
        ROLLBACK. A linha sintética de teste é removida antes da integração.
    */
    BEGIN TRANSACTION;
    INSERT INTO @Rastro (SourceOrderId, ChangeOperation)
    VALUES (-1, N'I');
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    SELECT N'Linha @Rastro após ROLLBACK' AS Demonstration,
           SourceOrderId,
           ChangeOperation
    FROM @Rastro;
    DELETE FROM @Rastro;

    /*
        Bloco 1: SNAPSHOT mantém a leitura da origem, Change Tracking e versão
        capturada consistentes durante a transação de integração.
    */
    BEGIN TRANSACTION;

    SELECT @LastSyncVersion = LastSyncVersion
    FROM dbo.SyncControl
    WHERE SyncControlId = 1;

    SET @IsInitialLoad = CASE WHEN @LastSyncVersion IS NULL THEN 1 ELSE 0 END;
    SET @NextSyncVersion = CHANGE_TRACKING_CURRENT_VERSION();

    IF @IsInitialLoad = 1
    BEGIN
        INSERT INTO @Rastro (SourceOrderId, ChangeOperation)
        SELECT s.OrderId, N'I'
        FROM EasyMES.SapOrder AS s;
    END
    ELSE
    BEGIN
        INSERT INTO @Rastro (SourceOrderId, ChangeOperation)
        SELECT ct.OrderId, ct.SYS_CHANGE_OPERATION
        FROM CHANGETABLE(CHANGES EasyMES.SapOrder, @LastSyncVersion) AS ct;
    END;

    UPDATE p
    SET p.OrderNumber = s.OrderNumber,
        p.ItemCode = s.ItemCode,
        p.Quantity = s.Quantity
    FROM dbo.ProductionOrders AS p
    INNER JOIN EasyMES.SapOrder AS s
        ON s.OrderId = p.SourceOrderId
    INNER JOIN @Rastro AS r
        ON r.SourceOrderId = s.OrderId
    WHERE r.ChangeOperation <> N'D';

    INSERT INTO dbo.ProductionOrders
        (SourceOrderId, OrderNumber, ItemCode, Quantity, Status)
    SELECT s.OrderId, s.OrderNumber, s.ItemCode, s.Quantity, N'PENDENTE'
    FROM EasyMES.SapOrder AS s
    INNER JOIN @Rastro AS r
        ON r.SourceOrderId = s.OrderId
    WHERE r.ChangeOperation <> N'D'
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.ProductionOrders AS p
          WHERE p.SourceOrderId = s.OrderId
      );

    DELETE p
    FROM dbo.ProductionOrders AS p
    INNER JOIN @Rastro AS r
        ON r.SourceOrderId = p.SourceOrderId
    WHERE r.ChangeOperation = N'D';

    UPDATE dbo.SyncControl
    SET LastSyncVersion = @NextSyncVersion,
        UpdatedAt = SYSUTCDATETIME()
    WHERE SyncControlId = 1;

    COMMIT TRANSACTION;

    /*
        Bloco 2: pós-COMMIT. Uma falha aqui não desfaz o Bloco 1; a aplicação
        de negócio é idempotente e a falha deve ser tratada operacionalmente.
    */
    INSERT INTO dbo.SyncLog (EventName, Detail, CreatedAt)
    SELECT N'CHANGE_TRACKING',
           CONCAT(N'OrderId=', r.SourceOrderId,
                  N'; operacao=', r.ChangeOperation),
           SYSUTCDATETIME()
    FROM @Rastro AS r;

    SELECT @LastSyncVersion AS PreviousVersion,
           @NextSyncVersion AS CapturedVersion,
           COUNT_BIG(*) AS ChangedOrders
    FROM @Rastro;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO
