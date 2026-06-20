# TaskControl

Sistema web simples de controlo de atividades.

## Stack

- Java 17
- Jakarta Servlets
- JSP + JSTL
- Apache Tomcat 10
- PostgreSQL
- Maven

## Como executar

1. Crie a base de dados PostgreSQL usando `database/database.sql`.
2. Ajuste as credenciais no ficheiro:

   `src/main/java/com/taskcontrol/dao/DBConnection.java`

3. No NetBeans, abra o projeto como Maven Project.
4. Configure o servidor Apache Tomcat 10.
5. Execute o projeto.

## Login inicial

- Email: `admin@taskcontrol.local`
- Senha: `admin123`

No primeiro login, o sistema converte automaticamente a senha inicial para BCrypt.

## Estrutura

- `model`: entidades do sistema
- `dao`: acesso ao PostgreSQL
- `service`: regras de negócio
- `servlet`: controllers HTTP
- `filter`: autenticação e autorização
- `WEB-INF/views`: páginas JSP protegidas
