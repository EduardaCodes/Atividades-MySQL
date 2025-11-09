# Atividade – Laboratório de Banco de Dados

Este repositório contém os scripts SQL desenvolvidos para a **atividade prática** da disciplina **Laboratório de Banco de Dados**, do curso de Ciência da Computação da Universidade Católica de Brasília (UCB). Utilizando o banco **SalaDeAula** no MySQL.

---

## 🗂️ Estrutura dos arquivos

| Arquivo | Descrição |
|----------|------------|
| `sala-ddl.sql` | Criação do banco de dados e de todas as tabelas. |
| `sala-dml.sql` | Inserção de dados iniciais nas tabelas. |
| `atividade.sql` | Respostas da atividade: índices, views, roles, triggers, functions e procedures. |

---

## ⚙️ Como executar

1. Abra o **MySQL Workbench** (ou outro cliente de sua preferência).
2. Execute o script `sala-ddl.sql` para criar o banco e as tabelas.
3. Execute o script `sala-dml.sql` para popular as tabelas com dados.
4. Por fim, execute o script `atividade.sql` para aplicar os exercícios (views, índices, triggers, etc).

> 💡 **Dica:** execute os scripts na ordem indicada para evitar erros de referência entre tabelas.

---

## Conteúdo da atividade

O script `atividade.sql` inclui:

- **Questões discursivas** explicando decisões de modelagem e performance  
- **Índices** (`INDEX` e `FULLTEXT`) para otimizar consultas  
- **Views** com junções entre tabelas de professores e alunos  
- **Roles e usuários** (ex.: `Secretaria`, `Maria`) com permissões específicas  
- **Triggers** para validar e ajustar notas com base em ocorrências  
- **Functions** para cálculo de nota final  
- **Procedures** para aplicar medidas disciplinares automaticamente  

---

## 🧠 Tecnologias utilizadas

- **MySQL 8.0+**
- SQL padrão ANSI
- Conceitos de **DDL**, **DML**, **DCL** e **TCL**

---

## ✍️ Autor

Desenvolvido por **Eduarda Alves** como parte da atividade de **Laboratório de Banco de Dados**.

---

## 🗒️ Licença

Este projeto é apenas para fins educacionais.
