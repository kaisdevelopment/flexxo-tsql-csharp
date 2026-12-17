/*
    Aula 05 - Consultas genéricas e somente leitura de metadados.
    Execute conectado ao banco didático FabricaLab.
    Definições e estatísticas dependem das permissões do login.
*/
SET NOCOUNT ON;
GO

-- 1. Ranking de tabelas Heap por volume estimado em páginas e MB.
SELECT ROW_NUMBER() OVER
       (
           ORDER BY SUM(ps.reserved_page_count) DESC, s.name, t.name
       ) AS HeapRank,
       s.name AS SchemaName,
       t.name AS TableName,
       SUM(ps.row_count) AS ApproxRows,
       SUM(ps.reserved_page_count) AS ReservedPages,
       CONVERT(decimal(18, 2),
               SUM(ps.reserved_page_count) * 8.0 / 1024) AS ReservedMB
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
    ON s.schema_id = t.schema_id
INNER JOIN sys.indexes AS i
    ON i.object_id = t.object_id
   AND i.index_id = 0
INNER JOIN sys.dm_db_partition_stats AS ps
    ON ps.object_id = i.object_id
   AND ps.index_id = i.index_id
GROUP BY s.name, t.name
ORDER BY ReservedPages DESC, s.name, t.name;
GO

-- 2. Scanner de texto de procedimentos para padrões que merecem revisão.
SELECT s.name AS SchemaName,
       p.name AS ProcedureName,
       CASE WHEN m.definition LIKE N'%CURSOR%' THEN 1 ELSE 0 END AS HasCursor,
       CASE WHEN m.definition LIKE N'%FAST_FORWARD%' THEN 1 ELSE 0 END AS HasFastForward,
       CASE WHEN m.definition LIKE N'%DEALLOCATE%' THEN 1 ELSE 0 END AS HasDeallocate,
       CASE WHEN m.definition LIKE N'%TRY%'
                 AND m.definition LIKE N'%CATCH%'
            THEN 1 ELSE 0 END AS HasTryCatch,
       CASE WHEN m.definition LIKE N'%NOLOCK%' THEN 1 ELSE 0 END AS HasNoLock,
       m.definition AS ModuleDefinition
FROM sys.procedures AS p
INNER JOIN sys.schemas AS s
    ON s.schema_id = p.schema_id
LEFT JOIN sys.sql_modules AS m
    ON m.object_id = p.object_id
WHERE m.definition LIKE N'%CURSOR%'
   OR m.definition LIKE N'%FAST_FORWARD%'
   OR m.definition LIKE N'%DEALLOCATE%'
   OR (m.definition LIKE N'%TRY%' AND m.definition LIKE N'%CATCH%')
   OR m.definition LIKE N'%NOLOCK%'
ORDER BY s.name, p.name;
GO

-- 3. Colunas e ordem de chaves primárias compostas.
SELECT s.name AS SchemaName,
       t.name AS TableName,
       i.name AS PrimaryKeyName,
       COUNT(*) AS KeyColumnCount,
       STRING_AGG(CONVERT(nvarchar(max), c.name), N', ')
           WITHIN GROUP (ORDER BY ic.key_ordinal) AS KeyColumns
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
    ON s.schema_id = t.schema_id
INNER JOIN sys.indexes AS i
    ON i.object_id = t.object_id
   AND i.is_primary_key = 1
INNER JOIN sys.index_columns AS ic
    ON ic.object_id = i.object_id
   AND ic.index_id = i.index_id
   AND ic.key_ordinal > 0
INNER JOIN sys.columns AS c
    ON c.object_id = ic.object_id
   AND c.column_id = ic.column_id
GROUP BY s.name, t.name, i.name
HAVING COUNT(*) > 1
ORDER BY s.name, t.name;
GO

-- 4. Dependências conhecidas e arestas prontas para colar em um graph TD do Mermaid.
SELECT OBJECT_SCHEMA_NAME(d.referencing_id) AS ReferencingSchema,
       OBJECT_NAME(d.referencing_id) AS ReferencingObject,
       d.referenced_schema_name AS ReferencedSchema,
       d.referenced_entity_name AS ReferencedObject,
       CONCAT
       (
           N'  obj_', d.referencing_id, N'["',
           OBJECT_SCHEMA_NAME(d.referencing_id), N'.',
           OBJECT_NAME(d.referencing_id), N'"] --> obj_',
           d.referenced_id, N'["',
           COALESCE(d.referenced_schema_name, N'?'), N'.',
           d.referenced_entity_name, N'"]'
       ) AS MermaidEdge
FROM sys.sql_expression_dependencies AS d
WHERE d.referenced_id IS NOT NULL
ORDER BY ReferencingSchema, ReferencingObject, ReferencedSchema, ReferencedObject;
GO
