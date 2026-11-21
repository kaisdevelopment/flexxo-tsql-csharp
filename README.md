# Trilha Prática Corporativa: SQL Server (T-SQL) & C# / .NET

Repositório oficial de apoio, scripts, exercícios e projetos do treinamento presencial intensivo (**88 horas**) cobrindo a trilha moderna Microsoft: extração e análise com T-SQL, engenharia de banco de dados e desenvolvimento backend com C#/.NET multiplataforma.

## 📌 Estrutura e Controle de Carga Horária
- **Carga Horária Total:** 88 horas (22 encontros presenciais de 4 horas aos sábados)
- **Stack Moderna:** SQL Server 2022 (Docker Linux) / Azure SQL Free Tier, VS Code (`mssql` + `C# Dev Kit`) e `.NET LTS` via `dotnet CLI`.
- **Metodologia:** 100% hands-on com um cenário corporativo único evoluindo do SQL básico até uma Web API em C# com testes automatizados.

### ⏱️ Progresso Geral (0h / 88h)
| Módulo | Carga | Encontros | Status |
| :--- | :---: | :---: | :---: |
| **1. SQ 20761** — Querying Data with Transact-SQL | 28h | 7 sábados (Aulas 01–07) | ⏳ A iniciar |
| **2. SQ 20762** — Developing SQL Databases | 20h | 5 sábados (Aulas 08–12) | ⏳ A iniciar |
| **3. VS 20483** — Programming in C# (.NET) | 40h | 10 sábados (Aulas 13–22) | ⏳ A iniciar |
| **Total Realizado** | **0h / 88h** | **0 / 22 sábados** | 🚀 Preparação |

## 🛠️ Setup Rápido do Ambiente (Presencial)

### Opção A — Docker Local (Recomendado no Laboratório)
```bash
docker compose up -d
```
- **Server:** `localhost,1433` | **User:** `sa` | **Password:** `Flexxo@2026Strong!`

### Opção B — Nuvem Zero-Instalação
- **Banco:** Azure SQL Database Free Tier
- **IDE:** VS Code com extensões `ms-mssql.mssql` e `ms-dotnettools.csdevkit` (ou abrir este repositório direto no **GitHub Codespaces**).

## 📂 Organização do Repositório
- `/01-sq20761-querying` — Consultas, Joins, CTEs, Window Functions e DML
- `/02-sq20762-developing` — Modelagem, Índices, Procs, Triggers, Locks/Deadlocks e JSON
- `/03-vs20483-csharp` — C# Moderno, SOLID, LINQ, Async, Dapper, EF Core, Minimal API e xUnit
