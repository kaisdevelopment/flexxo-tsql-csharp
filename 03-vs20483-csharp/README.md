# Módulo 3 — Microsoft VS 20483: Programming in C# / .NET

**Carga horária planejada:** 40h · **Ambiente de desenvolvimento:** Visual Studio 2022

## Objetivo

Construir aplicações .NET com fundamentos sólidos de C#, orientação a objetos, testes e acesso seguro a dados do laboratório `FabricaLab`.

## Roteiro planejado

1. Sintaxe moderna de C#, tipos, coleções, exceções e depuração no Visual Studio 2022.
2. POO, princípios SOLID, interfaces e injeção de dependência.
3. LINQ e programação assíncrona com `async`/`await`.
4. ADO.NET e Dapper para consumir Stored Procedures do Módulo 2.
5. Entity Framework Core, mapeamento e operações de persistência.
6. API REST, validação, configuração, observabilidade e testes unitários com xUnit.

## Conexão com os Módulos 1 e 2

As aplicações consultam e atualizam somente o modelo didático construído em `FabricaLab`, começando pelos conceitos T-SQL do Módulo 1 e evoluindo para Stored Procedures e integridade do Módulo 2. O Visual Studio 2022 conecta ao laboratório dedicado usando configuração segura fornecida para a formação.

Os exemplos devem parametrizar consultas, usar tipos compatíveis com o schema (incluindo Unicode quando aplicável), tratar erros e não inserir strings de conexão, logins ou senhas no repositório.
