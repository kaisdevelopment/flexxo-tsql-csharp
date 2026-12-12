# Arquitetura do Laboratório — `FabricaLab`

## Evolução do ambiente

A proposta inicial considerava um container local e o uso de Codespaces. Para as aulas, o laboratório foi evoluído para uma instância dedicada de **SQL Server 2022 Developer em nuvem**. O acesso do aluno ocorre pelas ferramentas usadas na formação: **SQL Server Management Studio (SSMS)** e **Visual Studio 2022**.

O laboratório usa exclusivamente dados sintéticos e o domínio didático `FabricaLab`. Ele não contém dados, nomes de objetos ou informações de clientes e ambientes produtivos.

## Isolamento e auditoria

- Cada participante e instrutor recebe login próprio, com permissões limitadas ao exercício e às bases didáticas necessárias.
- Logins independentes permitem demonstrar concorrência entre sessões, bloqueios e deadlocks sem compartilhar credenciais.
- Um DDL Trigger registra eventos de definição de objetos para fins de auditoria e aprendizagem. A auditoria não deve armazenar segredos ou valores de dados de negócio.
- `Change Tracking` é usado nas práticas de integração incremental.
- Os exemplos de aplicação usam `EasyMES.SapOrder`, `dbo.ProductionOrders`, `dbo.SyncControl` e `dbo.SyncLog`.

## Fluxo de acesso

1. O instrutor provisiona o laboratório e as permissões individuais.
2. O aluno conecta o SSMS à instância de treinamento e seleciona `FabricaLab`.
3. Na trilha C#/.NET, o Visual Studio 2022 consome procedimentos e tabelas de demonstração usando ADO.NET, Dapper e Entity Framework Core.
4. Os exercícios de concorrência usam sessões separadas e coordenadas, cada uma autenticada com seu login individual.

Os parâmetros de conexão e credenciais são distribuídos por canal institucional seguro e não devem ser incluídos em arquivos versionados, exemplos, capturas de tela ou histórico do repositório.

## Limites operacionais

O laboratório é isolado e destinado a instrução. Não oponha scripts didáticos a bases de produção, não use dados reais e não transfira credenciais entre participantes. Antes de executar DML durante os exercícios, confira o banco selecionado e use o Kit Sandbox descrito no [guia rápido T-SQL](./guia-rapido-tsql-producao.md).
