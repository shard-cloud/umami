## Pré-requisitos

- Uma **conta na ShardCloud** com plano para o app (**512 MB**) e o banco
  (**1 GB**)

## 1. Deploy do template

Um banco **PostgreSQL** é criado junto e ligado ao app pela variável `DATABASE`.

| Variável         | Descrição                                                          |
| ---------------- | ------------------------------------------------------------------ |
| `ADMIN_PASSWORD` | A senha do usuário `admin`, com pelo menos 8 caracteres            |

O Umami vem de fábrica com a senha pública `umami`. O template troca essa senha
pela sua **antes** de o painel ficar no ar. Depois, mude a senha pelo próprio
painel: alterar a variável não tem mais efeito.

As chaves que protegem as sessões (`APP_SECRET` e `TWO_FACTOR_ENCRYPTION_KEY`)
são geradas na primeira inicialização e guardadas em `/app/data`.

## 2. Primeira inicialização

No primeiro start o app baixa o Umami (cerca de 280 MB) e cria as tabelas no
banco. Leva alguns minutos e só acontece uma vez. Quando aparecer `Ready` nos
logs, abra a URL do app e entre com o usuário `admin` e a sua senha.

## 3. Colocar no seu site

1. No painel, cadastre o site com o nome e o domínio
2. Abra as configurações do site e copie o **código de rastreamento**
3. Cole dentro do `<head>` das páginas:

```html
<script defer src="https://SEU-UMAMI.shardweb.app/script" data-website-id="ID_DO_SITE"></script>
```

O endereço é `/script`, sem `.js`: não troque. Com a extensão, o cache da rede
pode guardar uma página de erro no lugar do script quando o app reinicia, e o site
para de ser contado por horas. Para usar outro nome, defina `TRACKER_SCRIPT_NAME`
sem extensão, por exemplo `dados`, e reinicie o app.

## 4. Backup e atualização

- Faça backup **do banco** (sites e visitas) e **do app** (`/app/data` tem as
  chaves; sem elas, quem usa autenticação em dois fatores precisa configurá-la
  de novo).
- Novas versões chegam como novas versões do template. Para trocar por conta
  própria, altere a versão e os códigos no `install.sh` (os comentários explicam)
  e reinicie: as migrações do banco rodam sozinhas. Faça os dois backups antes.

## Referências

- [Documentação oficial do Umami](https://umami.is/docs)
- [Repositório original](https://github.com/umami-software/umami)
