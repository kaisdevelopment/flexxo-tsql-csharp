# Trilha Prática Corporativa: Microsoft SQL Server (T-SQL) & C# / .NET (88h)

Repositório oficial de acompanhamento, laboratórios práticos e material de consulta da formação individual (1-on-1) conduzida via **Flexxo**, integrando as ementas oficiais Microsoft **MOC SQ 20761**, **MOC SQ 20762** e **MOC VS 20483** com aplicação orientada a cenários industriais de integração ERP ↔ Chão de Fábrica (dados 100% sintéticos).

![Progresso Geral](https://img.shields.io/badge/Progresso_Geral-17h_%2F_88h_(19.3%25)-0A66C2?style=for-the-badge)
![Módulo 1 (SQ 20761)](https://img.shields.io/badge/Módulo_1_(SQ_20761)-60.7%25_Concluído-2E7D32?style=for-the-badge)
![Stack](https://img.shields.io/badge/Stack-SQL_Server_2022_%7C_SSMS_%7C_C%23_.NET-4B5563?style=for-the-badge)

---

## 1. Mapa Geral da Formação (88 horas)

| Módulo | Carga | Realizado | Saldo | Tópicos já cobertos (incluindo antecipações práticas) | Próximos tópicos na trilha |
| :--- | :---: | :---: | :---: | :--- | :--- |
| **1. SQ 20761** *(Querying Data with T-SQL)* | 28h | **17h** *(Aulas 01-05)* | **11h** | Lógica de conjuntos, ordem lógica do `SELECT`, `NULL` (`ISNULL`/`COALESCE`), `CASE`, `TRY_CONVERT`, `JOIN`s, `EXISTS` vs `NOT IN`, `TOP` determinístico, `ROW_NUMBER()` base, CTE vs `#temp`, Views padrão e Indexed Views (`NOEXPAND`), Cursores RBAR vs Set-Based, `UNION ALL`/`EXCEPT`, catálogo `sys.*`, `TRY/CATCH` e DML básico | `CROSS/OUTER APPLY`, `PIVOT`, `GROUPING SETS`/`ROLLUP`/`CUBE`, **Window Functions** (`OVER`, `LAG`/`LEAD`), TVFs inline e `MERGE` |
| **2. SQ 20762** *(Developing SQL Databases)* | 20h | **0h formais** *(temas já vividos na prática)* | 20h | *(Antecipados em laboratório)* `BEGIN TRAN`/`ROLLBACK`, `XACT_ABORT`, `sp_getapplock`, `Change Tracking`, `READ UNCOMMITTED`/Dirty Reads, Execution Plans (`Table Scan`, `CONVERT_IMPLICIT`), `STATISTICS IO/TIME` e DDL Trigger | Modelagem física e `Temporal Tables`, integridade declarativa (`PK`/`FK`/`CHECK`), arquitetura de Índices (`Clustered`, `Non-Clustered`, `INCLUDE`, `Columnstore`), UDFs, Triggers DML, laboratório de Locks & Deadlocks (2 sessões) e JSON nativo |
| **3. VS 20483** *(Programming in C# / .NET)* | 40h | **0h** | 40h | Alinhamento de stack (Visual Studio 2022) + alerta preventivo sobre `SqlDbType.VarChar` vs Unicode padrão | C# moderno, POO, SOLID/DI, LINQ, `async`/`await`, ADO.NET & Dapper consumindo Stored Procedures, Entity Framework Core, Web API REST e testes unitários com xUnit |

---

## 2. Linha do Tempo de Evolução das Aulas

| Aula | Data | CH | Acumulado | Formato | Entregas e Marcos Técnicos Validados | Pasta |
| :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| **01** | 21/11/2026 | 4h | 4h | Presencial | Diagnóstico do ecossistema, Lógica de Conjuntos, Ordem Lógica do `SELECT`, predicados `WHERE`/`TOP`/`OFFSET-FETCH` e visão geral de transações. | [aula-01](./01-sq20761-querying/aula-01-fundamentos-e-diagnostico/) |
| **02** | 28/11/2026 | 4h | 8h | Presencial | Lógica trivalente (`NULL`, `ISNULL` vs `COALESCE`), `CASE`, `TRY_CONVERT`, `JOIN`s, `EXISTS` e **Kit Sandbox Anti-Lock** (`BEGIN TRAN ... ROLLBACK`). | [aula-02](./01-sq20761-querying/aula-02-nulos-joins-e-sandbox/) |
| **03** | 05/12/2026 | 4h | 12h | Presencial | Provisionamento do laboratório em nuvem (`FabricaLab`), `Change Tracking` incremental, unificação de staging e padrão **Bloco 2 pós-`COMMIT`** com rastreabilidade em tabela de log *(aplicado com sucesso pelo aluno em ambiente produtivo na semana seguinte)*. | [aula-03](./01-sq20761-querying/aula-03-integracao-transacional/) |
| **04** | 12/12/2026 | 2h | 14h | Remoto *(ajuste fim de ano)* | Refatoração `NOT IN` → `NOT EXISTS`, eliminação de gargalo `TOP 1` com reescrita *set-based*, idempotência, injeção de falha controlada (`THROW` + log), leitura de **Execution Plans** (`Table Scan`, `CONVERT_IMPLICIT`, `STATISTICS IO/TIME`, `READ UNCOMMITTED`), **Script Raio-X de Catálogo** e Views. | [aula-04](./01-sq20761-querying/aula-04-qualidade-planos-e-auditoria/) |
| **05** | 16/12/2026 | 3h | **17h** | Remoto (reposição) | Concluída: Erro 2627/PK composta, `EXISTS` vs fan-out, Cursores RBAR vs Set-Based, CTE vs `#temp`, Indexed Views com `NOEXPAND`, `UNION ALL`/`EXCEPT` e scripts de metadados. | [aula-05](./01-sq20761-querying/aula-05-cursores-views-e-except/) |
| **-** | 17/12/2026-08/01/2027 | - | 17h | Recesso | Recesso de fim de ano. Retorno presencial confirmado para sábado, 09/01/2027. | - |
| **06+** | 09/01/2027 | 4h/aula | 17h → 88h | Presencial *(sábados)* | Retomada presencial aos sábados em 09/01/2027. Fechamento do Módulo 1 (11h restantes: `APPLY`, `PIVOT`, `Window Functions`, `MERGE`) → Módulo 2 (20h) → Módulo 3 C#/.NET (40h). | [mod-2](./02-sq20762-developing/) · [mod-3](./03-vs20483-csharp/) |

---

## 3. Evolução da Arquitetura do Laboratório (`FabricaLab`)

O plano inicial previa container local/Codespaces; a arquitetura foi escalada para um **ambiente isolado em nuvem**, espelhando o ferramental real do aluno sem risco à operação produtiva:

```mermaid
flowchart LR
    Aluno["Estação do Aluno<br/>SSMS + Visual Studio 2022"] -->|TDS / TCP 1433<br/>TLS + Login Dedicado| Cloud["Laboratório em Nuvem<br/>SQL Server 2022 Developer (Linux/Docker)"]
    Prof["Estação do Instrutor<br/>VS Code (mssql)"] -->|Monitoramento &<br/>Testes de Concorrência| Cloud
    Cloud --> DB["Database: FabricaLab<br/>Dados 100% Sintéticos"]
    DB --> CT["Change Tracking +<br/>Auditoria DDL Trigger"]
```

* **Isolamento total:** massa de dados 100% sintética, sem exposição de informações confidenciais ou produtivas.
* **Preparado para o Módulo 2 (SQ 20762):** logins independentes para simulações ao vivo de concorrência, *Locks* e *Deadlocks* entre duas sessões simultâneas.
* **Pronto para o Módulo 3 (VS 20483):** conexão direta via ADO.NET, Dapper e Entity Framework Core no Visual Studio 2022 consumindo as *Stored Procedures* construídas nos módulos anteriores.

---

## 4. Guia Rápido de Consulta do Aluno

* [Arquitetura do Laboratório Cloud](./docs/arquitetura-laboratorio.md)
* [Cola de Bolso: Boas Práticas T-SQL em Produção](./docs/guia-rapido-tsql-producao.md)
* [Script Raio-X Automático de Catálogo (DBA)](./01-sq20761-querying/aula-04-qualidade-planos-e-auditoria/03_raio_x_catalogo_dba.sql)
* [Scripts de Metadados DBA da Aula 05](./01-sq20761-querying/aula-05-cursores-views-e-except/04_scripts_bolso_metadados_dba.sql)

---

## 5. Estrutura do Repositório

```text
flexxo-tsql-csharp/
├── docs/                                         # Arquitetura cloud e guia rápido T-SQL
├── 01-sq20761-querying/                          # Módulo 1 (28h): Aulas 01 a 05
│   ├── aula-01-fundamentos-e-diagnostico/
│   ├── aula-02-nulos-joins-e-sandbox/
│   ├── aula-03-integracao-transacional/
│   ├── aula-04-qualidade-planos-e-auditoria/
│   └── aula-05-cursores-views-e-except/
│       ├── README.md
│       ├── 01_benchmark_cursor_vs_setbased.sql
│       ├── 02_padrao_ponta_a_ponta_anti_2627.sql
│       ├── 03_indexed_views_noexpand.sql
│       └── 04_scripts_bolso_metadados_dba.sql
├── 02-sq20762-developing/                        # Módulo 2 (20h): Modelagem, Índices, Locks e JSON
└── 03-vs20483-csharp/                            # Módulo 3 (40h): C#/.NET, Dapper, EF Core, API e xUnit
```

---

*Formação Técnica Corporativa: Flexxo*
