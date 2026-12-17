/*
    Aula 05 - Benchmark sintético de cursor contra operação Set-Based.
    Execute conectado ao banco didático FabricaLab.
*/
SET NOCOUNT ON;
GO

IF DB_NAME() <> N'FabricaLab'
    THROW 51000, 'Conecte-se ao banco didático FabricaLab antes de continuar.', 1;
GO

CREATE TABLE #Entrada_Ordens
(
    SourceOrderId int NOT NULL PRIMARY KEY,
    OrderNumber nvarchar(30) NOT NULL,
    Quantity int NOT NULL
);

;WITH Numbers AS
(
    SELECT TOP (5000)
           CONVERT(int, ROW_NUMBER() OVER (ORDER BY a.object_id, b.object_id)) AS n
    FROM sys.all_objects AS a
    CROSS JOIN sys.all_objects AS b
    ORDER BY a.object_id, b.object_id
)
INSERT INTO #Entrada_Ordens (SourceOrderId, OrderNumber, Quantity)
SELECT n, CONCAT(N'LAB-', RIGHT(CONCAT(N'00000', n), 5)), 1 + (n % 20)
FROM Numbers;

CREATE TABLE #Saida_Cursor
(
    SourceOrderId int NOT NULL PRIMARY KEY,
    OrderNumber nvarchar(30) NOT NULL,
    Quantity int NOT NULL
);

CREATE TABLE #Saida_SetBased
(
    SourceOrderId int NOT NULL PRIMARY KEY,
    OrderNumber nvarchar(30) NOT NULL,
    Quantity int NOT NULL
);

-- Comece com o mesmo estado parcial para comparar o comportamento idempotente.
INSERT INTO #Saida_Cursor (SourceOrderId, OrderNumber, Quantity)
SELECT SourceOrderId, OrderNumber, Quantity
FROM #Entrada_Ordens
WHERE SourceOrderId % 2 = 0;

INSERT INTO #Saida_SetBased (SourceOrderId, OrderNumber, Quantity)
SELECT SourceOrderId, OrderNumber, Quantity
FROM #Entrada_Ordens
WHERE SourceOrderId % 2 = 0;

DECLARE @SourceOrderId int,
        @OrderNumber nvarchar(30),
        @Quantity int,
        @curOrdens CURSOR;

SET STATISTICS TIME ON;

BEGIN TRY
    SET @curOrdens = CURSOR LOCAL FAST_FORWARD FOR
        SELECT SourceOrderId, OrderNumber, Quantity
        FROM #Entrada_Ordens
        ORDER BY SourceOrderId;

    OPEN @curOrdens;

    FETCH NEXT FROM @curOrdens
    INTO @SourceOrderId, @OrderNumber, @Quantity;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF NOT EXISTS
        (
            SELECT 1
            FROM #Saida_Cursor AS d
            WHERE d.SourceOrderId = @SourceOrderId
        )
        BEGIN
            INSERT INTO #Saida_Cursor (SourceOrderId, OrderNumber, Quantity)
            VALUES (@SourceOrderId, @OrderNumber, @Quantity);
        END;

        FETCH NEXT FROM @curOrdens
        INTO @SourceOrderId, @OrderNumber, @Quantity;
    END;

    CLOSE @curOrdens;
    DEALLOCATE @curOrdens;
END TRY
BEGIN CATCH
    IF CURSOR_STATUS('variable', '@curOrdens') >= 0
        CLOSE @curOrdens;

    IF CURSOR_STATUS('variable', '@curOrdens') >= -1
        DEALLOCATE @curOrdens;

    SET STATISTICS TIME OFF;
    THROW;
END CATCH;

INSERT INTO #Saida_SetBased (SourceOrderId, OrderNumber, Quantity)
SELECT e.SourceOrderId, e.OrderNumber, e.Quantity
FROM #Entrada_Ordens AS e
WHERE NOT EXISTS
(
    SELECT 1
    FROM #Saida_SetBased AS d
    WHERE d.SourceOrderId = e.SourceOrderId
);

SET STATISTICS TIME OFF;

-- Ambos os EXCEPT devem retornar zero linhas para comprovar paridade.
SELECT N'Cursor - linhas ausentes no Set-Based' AS Difference,
       c.SourceOrderId, c.OrderNumber, c.Quantity
FROM #Saida_Cursor AS c
EXCEPT
SELECT N'Cursor - linhas ausentes no Set-Based',
       s.SourceOrderId, s.OrderNumber, s.Quantity
FROM #Saida_SetBased AS s;

SELECT N'Set-Based - linhas ausentes no cursor' AS Difference,
       s.SourceOrderId, s.OrderNumber, s.Quantity
FROM #Saida_SetBased AS s
EXCEPT
SELECT N'Set-Based - linhas ausentes no cursor',
       c.SourceOrderId, c.OrderNumber, c.Quantity
FROM #Saida_Cursor AS c;

SELECT N'Cursor' AS Method, COUNT_BIG(*) AS ResultRows
FROM #Saida_Cursor
UNION ALL
SELECT N'Set-Based', COUNT_BIG(*)
FROM #Saida_SetBased;
GO
