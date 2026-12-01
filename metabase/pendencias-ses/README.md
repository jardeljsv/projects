# Gestão de Pendências — Metabase

Instalação parametrizada para MariaDB, schema de cards 23. Cria 20 perguntas, oito cabeçalhos e seis filtros; não altera o GLPI. Não é uma interface de escrita oficialmente estável do Metabase. Faça backup, teste em homologação, valide permissões e indexação. Não use --force. O histórico de saldo mensal não está incluído. As colunas mensais de agosto a novembro de 2026 representam a carteira atual por abertura. Os motivos são vínculos diretos; os técnicos e grupos são atuais. O SQL de rollback é apenas para instalação recém-criada e sem dependências posteriores; revise antes de executar.

## Instalação

Configure as quatro variáveis na mesma sessão do cliente MariaDB, antes de ler o arquivo:

```sql
SET @fonte=ID_FONTE,@criador=ID_USUARIO,@pai=ID_COLECAO,@entidade=ID_ENTIDADE;
SOURCE implantar_pendencias_ses.sql;
```

Prefira execução em lote sem --force para interromper e reverter a transação em caso de erro. Os arquivos não incluem credenciais ou endereços do ambiente. A versão foi gerada a partir da estrutura informada, não testada contra uma instância real.
