## O que é este template?

**Umami** é um analytics de sites simples e de código aberto, alternativa ao
Google Analytics: mostra visitantes, páginas, origens e eventos em tempo real,
sem usar cookies. Este template implanta o Umami **3.5.1** na ShardCloud com um
banco **PostgreSQL** anexado.

## O que o Umami faz?

- Acompanha quantos sites você quiser em um painel só
- Mostra páginas, origens, países, dispositivos e campanhas (UTM)
- Registra eventos, como cliques em botões e compras
- Script pequeno, que não pesa na página
- Os dados ficam no seu banco

### Fluxo básico de uso

```
Deploy do template → Entrar com o usuário admin e a senha que você definiu
                                        ↓
                         Cadastrar o seu site
                                        ↓
               Colar o script do Umami nas páginas do site
```

## Estrutura do projeto

```
umami/
├── install.sh            ← Baixa e instala o Umami (1ª vez)
├── start.sh              ← Prepara o banco e inicia
├── .shardcloud           ← Config de deploy da ShardCloud
└── docs/
    ├── _manifest.json
    ├── 01-intro.md       ← Esta página
    └── 02-config.md      ← Configuração
```

## Próximos passos

1. **[Configurar o app](02-config.md)**: senha do admin, script no site, backup e
   atualização
