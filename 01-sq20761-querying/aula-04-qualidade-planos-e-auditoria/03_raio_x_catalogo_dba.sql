/*
    Aula 04 - Raio-X do catálogo do banco didático atual.
    As consultas retornam apenas metadados visíveis ao login conectado.
*/
SET NOCOUNT ON;

-- 1. Tabelas do banco atual e respectivos schemas.
SELECT s.name AS SchemaName,
       t.name AS TableName,
       t.create_date AS CreatedAt,
       t.modify_date AS ModifiedAt
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
    ON s.schema_id = t.schema_id
ORDER BY s.name, t.name;

-- 2. Procedimentos e módulos com trechos de definição disponíveis.
SELECT s.name AS SchemaName,
       p.name AS ProcedureName,
       m.definition AS ModuleDefinition
FROM sys.procedures AS p
INNER JOIN sys.schemas AS s
    ON s.schema_id = p.schema_id
LEFT JOIN sys.sql_modules AS m
    ON m.object_id = p.object_id
ORDER BY s.name, p.name;

-- 3. Colunas declaradas como smallint, float ou nvarchar.
SELECT s.name AS SchemaName,
       t.name AS TableName,
       c.name AS ColumnName,
       ty.name AS DataType,
       c.max_length AS MaxLengthBytes,
       c.precision AS NumericPrecision,
       c.scale AS NumericScale,
       c.is_nullable AS IsNullable
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
    ON s.schema_id = t.schema_id
INNER JOIN sys.columns AS c
    ON c.object_id = t.object_id
INNER JOIN sys.types AS ty
    ON ty.user_type_id = c.user_type_id
WHERE ty.name IN (N'smallint', N'float', N'nvarchar')
ORDER BY s.name, t.name, c.column_id;
GO
