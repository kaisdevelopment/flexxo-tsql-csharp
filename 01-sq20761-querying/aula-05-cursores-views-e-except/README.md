# Aula 05: Cursores, Views e `EXCEPT`

**Data:** 16/12/2026 · **Carga horária:** 3h · **Formato:** remoto (reposição) · **Módulo:** Microsoft SQ 20761

## Objetivos e entregas

- Proteger integridade e cardinalidade antes da escrita, diagnosticando duplicidades de origem, fan-out e violação de chave primária.
- Comparar RBAR com Set-Based e comprovar equivalência dos resultados usando `EXCEPT` nos dois sentidos.
- Distinguir CTE, tabela temporária, view padrão e Indexed View no SQL Server.
- Revisar concorrência, isolamento, operadores de conjunto e inspeção segura do catálogo `sys.*`.

## Integridade, duplicidades e Erro 2627

Uma chave primária composta expressa a granularidade real de uma linha. Tentar inserir novamente a mesma combinação viola a constraint e causa o Erro 2627. Em vez de remover a constraint ou depender de uma checagem posterior, determine a chave de negócio, valide a origem e deduplique antes do `INSERT`. Tabelas temporárias também aceitam `PRIMARY KEY`, úteis para validar esse contrato em um estágio isolado quando não se pode alterar a tabela de destino.

Verifique se a origem possui mais de uma linha para a chave que deveria ser única:

```sql
SELECT r.OrderId, r.ItemCode, r.OperationCode, COUNT(*) AS SourceRows
FROM #Entrada_Roteiros AS r
GROUP BY r.OrderId, r.ItemCode, r.OperationCode
HAVING COUNT(*) > 1;
```

Uma duplicidade na tabela relacionada pode causar **fan-out**: cada linha do lado esquerdo se combina com todas as correspondências do lado direito. Use `INNER JOIN` quando precisar das colunas relacionadas; quando a regra apenas pergunta se há uma correspondência, `EXISTS` expressa essa intenção sem multiplicar as linhas:

```sql
SELECT o.OrderId
FROM #Entrada_Ordens AS o
WHERE EXISTS
(
    SELECT 1
    FROM #Chaveamento AS k
    WHERE k.OrderId = o.OrderId
);
```

Use `ROW_NUMBER()` para escolher uma linha representativa de cada chave duplicada. A ordenação precisa terminar em uma coluna única ou em outro critério estável para que a escolha seja determinística:

```sql
WITH RankedRoutes AS
(
    SELECT r.*,
           ROW_NUMBER() OVER
           (
               PARTITION BY r.OrderId, r.ItemCode, r.OperationCode
               ORDER BY r.RouteRowId
           ) AS RowNum
    FROM #Entrada_Roteiros AS r
)
SELECT OrderId, ItemCode, OperationCode
FROM RankedRoutes
WHERE RowNum = 1;
```

`TOP (N)` também exige `ORDER BY` para definir quais linhas são escolhidas. Sem ordenação explícita e determinística, o subconjunto retornado não é garantido.

## CTE e tabela temporária

Uma CTE é uma expressão nomeada dentro de uma única instrução. No SQL Server, ela **não materializa por definição**: o otimizador expande sua expressão na consulta. Pode haver spool no plano físico, mas isso é uma escolha do otimizador, não uma propriedade de armazenamento da CTE. Referenciar a CTE mais de uma vez não garante que o resultado será calculado e armazenado uma só vez.

Uma tabela temporária `#temp` é materializada em `tempdb`; pode ser consultada em instruções seguintes, indexada e protegida por constraints como `PRIMARY KEY`. Isso permite validar duplicidades e impor unicidade localmente antes de alimentar uma tabela Heap sem executar DDL nela.

## Concorrência, isolamento e erros

- `READ UNCOMMITTED` e `NOLOCK` permitem leituras sujas e podem observar linhas duplicadas, ausentes ou inconsistentes durante alterações concorrentes. Não são correções gerais para bloqueios.
- `READ COMMITTED` é o nível padrão comum do SQL Server e evita ler dados não confirmados, embora ainda possa haver bloqueios e leituras não repetíveis entre instruções.
- `WITH (UPDLOCK, HOLDLOCK)` solicita locks de atualização e mantém o lock até o fim da transação; com um predicado indexado apropriado, pode proteger também o intervalo consultado. Use-o dentro de uma transação e avalie contenção e ordem dos locks.
- `sp_getapplock` coordena sessões por um recurso lógico nomeado. Com `@LockOwner = 'Session'`, o lock pertence à sessão, não à transação, então deve ser liberado explicitamente com `sp_releaseapplock` ou ao encerrar a sessão. Confira e valide o código de retorno.
- `SET XACT_ABORT ON` faz erros de execução encerrarem e reverterem a transação quando aplicável. `TRY/CATCH` deve limpar a transação aberta e propagar a falha com `THROW`, sem convertê-la em sucesso.

## Cursores RBAR e Set-Based

RBAR (*row by agonizing row*) processa uma linha de cada vez e normalmente adiciona custo de controle e chamadas repetidas. Prefira uma instrução Set-Based quando a operação puder ser descrita como uma transformação ou junção de conjuntos.

Anatomia de um cursor:

1. Declarar o cursor sobre uma consulta com ordenação adequada se a sequência importar.
2. Abrir o cursor.
3. Buscar a primeira linha com `FETCH`.
4. Processar e buscar a próxima linha em um ciclo controlado por `@@FETCH_STATUS`.
5. Fechar e desalocar o cursor, inclusive no caminho de erro.

`LOCAL FAST_FORWARD` restringe o cursor à rotina/escopo e indica um cursor somente de avanço e somente leitura, adequado a alguns percursos simples. Em um `CATCH`, use `CURSOR_STATUS` para fechar somente se estiver aberto e desalocar somente se a variável realmente tiver sido declarada:

```sql
BEGIN CATCH
    IF CURSOR_STATUS('variable', '@curOrdens') >= 0
        CLOSE @curOrdens;

    IF CURSOR_STATUS('variable', '@curOrdens') >= -1
        DEALLOCATE @curOrdens;

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
```

Uma Scalar UDF invocada por linha pode esconder RBAR mesmo sem um cursor visível. Procure a lógica repetida e tente expressá-la com joins, agregações, funções de janela, `APPLY` ou uma Inline TVF, preservando a semântica. Use cursor apenas quando a operação realmente exigir estado ou efeitos sequenciais por linha.

## Views padrão e Indexed Views

Uma view padrão armazena uma definição de consulta, não o conjunto de resultados. Views simples baseadas em uma única tabela podem permitir DML, sujeito às regras do SQL Server e às restrições da própria view; views com joins, agregações ou expressões complexas podem não ser atualizáveis ou exigir um `INSTEAD OF` trigger.

Uma **Indexed View** é a alternativa SQL Server a uma view materializada: sua definição deve usar `WITH SCHEMABINDING`, e o primeiro índice deve ser um `UNIQUE CLUSTERED INDEX`. Uma view agregada precisa incluir `COUNT_BIG(*)`. A definição e a manutenção do índice têm requisitos de determinismo, propriedade, opções `SET` e restrições sintáticas. Em SQL Server Express/Standard, use `WITH (NOEXPAND)` na consulta que deve ler o índice da view.

O laboratório `03_indexed_views_noexpand.sql` usa somente a tabela sintética `EasyMES.sap_ord_header` e compara as consultas à view com e sem `NOEXPAND`.

## Operadores de conjunto e diagnóstico por metadados

- `UNION` combina os resultados e elimina duplicatas; `UNION ALL` preserva todas as linhas e evita a etapa de deduplicação.
- `EXCEPT` retorna linhas distintas do primeiro conjunto que não aparecem no segundo. Execute nos dois sentidos para provar paridade: se ambos não retornarem linhas, os conjuntos são iguais segundo a comparação do SQL Server.
- O catálogo `sys.*` permite inspecionar tabelas, índices, colunas, procedimentos, definições disponíveis e dependências sem alterar os objetos. Metadados e definições visíveis dependem das permissões do login.

## Scripts de laboratório

1. [`01_benchmark_cursor_vs_setbased.sql`](./01_benchmark_cursor_vs_setbased.sql): benchmark com 5.000 ordens em `#temp`, cursor `LOCAL FAST_FORWARD`, carga Set-Based, `STATISTICS TIME` e paridade bidirecional com `EXCEPT`.
2. [`02_padrao_ponta_a_ponta_anti_2627.sql`](./02_padrao_ponta_a_ponta_anti_2627.sql): validação de chaves, remoção de fan-out com `EXISTS`, deduplicação por `ROW_NUMBER()`, PK composta e rastreador `UNION ALL`.
3. [`03_indexed_views_noexpand.sql`](./03_indexed_views_noexpand.sql): Indexed View com `SCHEMABINDING`, `COUNT_BIG(*)`, índice clustered único e comparação de leitura.
4. [`04_scripts_bolso_metadados_dba.sql`](./04_scripts_bolso_metadados_dba.sql): quatro consultas somente leitura sobre heaps, índices, módulos, PKs compostas e dependências.

Execute os laboratórios somente no banco didático `FabricaLab`. Os dados de exemplo são sintéticos.

## Registro oficial de carga horária

| Aula | Data | Carga | Acumulado |
| :---: | :---: | :---: | :---: |
| 04 | 12/12/2026 | 2h | 14h |
| 05 | 16/12/2026 | 3h | **17h / 88h** |

O fechamento de 2026 registra 17h de 88h totais, equivalente a 19,3% da formação e 60,7% do Módulo 1 (17h de 28h). O retorno presencial aos sábados está confirmado para 09/01/2027, com aulas de 4h.
