/*
    Aula 04 - Efeito de NULL em NOT IN e comparação com NOT EXISTS
    Somente variáveis de tabela em memória; sem alterações permanentes.
*/
SET NOCOUNT ON;

DECLARE @Source TABLE (OrderId int NOT NULL PRIMARY KEY);
DECLARE @Processed TABLE (OrderId int NULL);

INSERT INTO @Source (OrderId) VALUES (1001), (1002), (1003);
INSERT INTO @Processed (OrderId) VALUES (1001), (NULL);

PRINT N'NOT IN: NULL na subconsulta torna o predicado UNKNOWN para ausências.';
SELECT s.OrderId
FROM @Source AS s
WHERE s.OrderId NOT IN (SELECT p.OrderId FROM @Processed AS p);

PRINT N'NOT EXISTS: retorna as linhas sem correspondência.';
SELECT s.OrderId
FROM @Source AS s
WHERE NOT EXISTS
(
    SELECT 1
    FROM @Processed AS p
    WHERE p.OrderId = s.OrderId
);

PRINT N'NOT IN com filtro explícito de NULL: comparação válida para este conjunto.';
SELECT s.OrderId
FROM @Source AS s
WHERE s.OrderId NOT IN
(
    SELECT p.OrderId
    FROM @Processed AS p
    WHERE p.OrderId IS NOT NULL
);
GO
