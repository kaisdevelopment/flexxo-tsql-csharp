/*
    Aula 05 - Scanner didático de referências a cursores
    A busca é textual e pode encontrar comentários ou nomes contendo a palavra.
*/
SET NOCOUNT ON;

SELECT s.name AS SchemaName,
       o.name AS ObjectName,
       o.type_desc AS ObjectType,
       CASE
           WHEN m.definition LIKE N'%CURSOR%' THEN N'Referencia textual a CURSOR'
           ELSE N'Sem referencia encontrada'
       END AS Finding
FROM sys.sql_modules AS m
INNER JOIN sys.objects AS o
    ON o.object_id = m.object_id
INNER JOIN sys.schemas AS s
    ON s.schema_id = o.schema_id
WHERE m.definition LIKE N'%CURSOR%'
   OR m.definition LIKE N'%FETCH NEXT%'
ORDER BY s.name, o.name;
GO
