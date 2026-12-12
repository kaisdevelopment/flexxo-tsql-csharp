/*
    Aula 05 - Benchmark controlado: cursor versus set-based
    Gera 5.000 linhas sintéticas em tabelas temporárias.
    Compare tempos e valide paridade com EXCEPT nos dois sentidos.
*/
SET NOCOUNT ON;

CREATE TABLE #Source
(
    RowId int NOT NULL PRIMARY KEY,
    InputValue int NOT NULL
);

CREATE TABLE #CursorResult
(
    RowId int NOT NULL PRIMARY KEY,
    OutputValue int NOT NULL
);

CREATE TABLE #SetBasedResult
(
    RowId int NOT NULL PRIMARY KEY,
    OutputValue int NOT NULL
);

;WITH Digits (n) AS
(
    SELECT n
    FROM (VALUES (0), (1), (2), (3), (4), (5), (6), (7), (8), (9)) AS d(n)
),
Numbers AS
(
    SELECT TOP (5000)
           CONVERT(int, ROW_NUMBER() OVER
               (ORDER BY d3.n, d2.n, d1.n, d0.n)) AS RowId
    FROM Digits AS d0
    CROSS JOIN Digits AS d1
    CROSS JOIN Digits AS d2
    CROSS JOIN Digits AS d3
)
INSERT INTO #Source (RowId, InputValue)
SELECT RowId, (RowId * 37) % 1000
FROM Numbers
ORDER BY RowId;

DECLARE @StartedAt datetime2(7);
DECLARE @RowId int;
DECLARE @InputValue int;

SET @StartedAt = SYSUTCDATETIME();

DECLARE source_cursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT RowId, InputValue
    FROM #Source
    ORDER BY RowId;

OPEN source_cursor;
FETCH NEXT FROM source_cursor INTO @RowId, @InputValue;

WHILE @@FETCH_STATUS = 0
BEGIN
    INSERT INTO #CursorResult (RowId, OutputValue)
    VALUES (@RowId, @InputValue * 2);

    FETCH NEXT FROM source_cursor INTO @RowId, @InputValue;
END;

CLOSE source_cursor;
DEALLOCATE source_cursor;

SELECT N'Cursor' AS Method,
       DATEDIFF_BIG(microsecond, @StartedAt, SYSUTCDATETIME()) AS ElapsedMicroseconds;

SET @StartedAt = SYSUTCDATETIME();

INSERT INTO #SetBasedResult (RowId, OutputValue)
SELECT RowId, InputValue * 2
FROM #Source;

SELECT N'Set-based' AS Method,
       DATEDIFF_BIG(microsecond, @StartedAt, SYSUTCDATETIME()) AS ElapsedMicroseconds;

-- Deve retornar zero linhas em ambos os sentidos.
SELECT RowId, OutputValue FROM #CursorResult
EXCEPT
SELECT RowId, OutputValue FROM #SetBasedResult;

SELECT RowId, OutputValue FROM #SetBasedResult
EXCEPT
SELECT RowId, OutputValue FROM #CursorResult;

DROP TABLE #SetBasedResult;
DROP TABLE #CursorResult;
DROP TABLE #Source;
GO
