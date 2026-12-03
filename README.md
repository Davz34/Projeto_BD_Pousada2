# Projeto Integrador — Banco de Dados (Pousada IFTM)

**Integrantes:** Davi Tomas, Vanessa Toledo  
**Cenário:** Sistema de Gestão de Hotel ou Pousada (Pousada IFTM — Uberlândia/MG)  
**SGBD / Ambiente:** PostgreSQL (Supabase)

## Finalidade do Projeto
Este projeto implementa um banco de dados relacional completo para o gerenciamento operacional e financeiro da **Pousada IFTM**. O sistema centraliza o cadastro de hóspedes, categorias e unidades habitacionais, reservas (com suporte a múltiplas unidades por reserva), controle de pagamentos (sinal, parcial, final e estorno) e lançamento de serviços consumidos, impedindo conflitos de datas e garantindo a integridade financeira das hospedagens.

## Estrutura de Pastas
- `Documentacao/`: Levantamento de requisitos, regras de negócio, DER, modelo lógico relacional e dicionário de dados.
- `SQL/`: Scripts SQL de criação, população, consultas gerenciais e testes de integridade.
- `Evidencias/`: Capturas de tela comprovando a criação das tabelas, execução de consultas e testes no Supabase.

## Ordem de Execução dos Scripts
Para reproduzir o banco de dados corretamente, execute os arquivos na pasta `sql/` na seguinte ordem:

1. **`01_criacao.sql`**: Cria todas as tabelas, chaves primárias, chaves estrangeiras e restrições de integridade.
2. **`02_populacao.sql`**: Insere os dados fictícios iniciais nas tabelas (hóspedes, categorias, unidades, reservas, serviços, consumos e pagamentos).
3. **`03_consultas.sql`**: Executa as consultas gerenciais e relatórios de negócio (filtros, junções, agregações, subconsultas e CTEs).
4. **`04_testes.sql`**: Realiza testes de manipulação (INSERT, UPDATE, DELETE) e validações de restrições de integridade utilizando transações (`BEGIN` / `ROLLBACK`).
