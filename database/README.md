# Base de dados: convenção de nomes

Os ficheiros desta pasta seguem a **convenção de nomes da UC** e são os que a API (`server/`) usa.

| Ficheiro | Para que serve |
|---|---|
| `create.sql` | Cria a BD `spotted` e as 14 tabelas (apaga a BD se já existir). |
| `populate.sql` | Dados de exemplo fictícios. Correr depois do `create.sql`. |
| `queries.sql` | Pesquisas relevantes Q1–Q7, para o relatório. |

Em relação à versão anterior, as tabelas, os tipos, os `CHECK`, os `UNIQUE`, os `ON DELETE` e os dados são os mesmos. **Só mudaram os nomes das colunas.** Os `SELECT` dos models usam `AS` para a API devolver o mesmo JSON de antes, e por isso a app Flutter não mudou.

## Regras da convenção

Seguem o exemplo dado na UC (`students27-creates-full.sql`):

1. **Prefixo por tabela.** Cada tabela tem um prefixo curto e todas as suas colunas começam por ele: `utilizador` → `uti_nome`, `uti_email`.
2. **Chave primária.** Chama-se `<prefixo>_id` e é declarada no fim, com `primary key (<prefixo>_id)`.
3. **Chave estrangeira.** Chama-se `<prefixo>_<prefixo da tabela referida>_id`: `checkin.che_uti_id` → `utilizador.uti_id`.
4. **Restrições de chave estrangeira.** Ficam todas no fim do ficheiro, com `alter table … add constraint <tabela>_fk_<tabela referida>`.
5. **Outras restrições.** Seguem o mesmo padrão: `<tabela>_chk_<o quê>`, `<tabela>_uq`, `<tabela>_idx_<o quê>`.
6. **Estilo.** SQL em minúsculas, com um comentário `#` a explicar cada coluna.

## Prefixos

| Tabela | Prefixo | Tabela | Prefixo |
|---|---|---|---|
| `utilizador` | `uti` | `bebida_spot` | `bsp` |
| `zona` | `zon` | `avaliacao_bebida` | `avb` |
| `tipo_spot` | `tip` | `noite` | `noi` |
| `spot` | `spo` | `consumo` | `con` |
| `checkin` | `che` | `mensagem` | `men` |
| `avaliacao_spot` | `avs` | `denuncia` | `den` |
| `bebida` | `beb` | `bloqueio` | `blo` |

O `checkin` usa `che` e não `chk`, para não se confundir com as restrições `_chk_`.

## Correspondência de nomes

| Tabela | Antes | Depois |
|---|---|---|
| utilizador | `id_utilizador`, `nome`, `email`, `password_hash`, `data_nascimento`, `peso_kg`, `sexo`, `aceitou_rgpd_em`, `criado_em` | `uti_id`, `uti_nome`, `uti_email`, `uti_password_hash`, `uti_data_nascimento`, `uti_peso_kg`, `uti_sexo`, `uti_aceitou_rgpd_em`, `uti_criado_em` |
| zona | `id_zona`, `nome` | `zon_id`, `zon_nome` |
| tipo_spot | `id_tipo`, `nome` | `tip_id`, `tip_nome` |
| spot | `id_spot`, `nome`, `descricao`, `morada`, `latitude`, `longitude`, `nivel_preco`, `hora_abertura`, `hora_fecho`, `codigo_qr`, `id_zona`, `id_tipo` | `spo_id`, `spo_nome`, …, `spo_codigo_qr`, `spo_zon_id`, `spo_tip_id` |
| checkin | `id_checkin`, `id_utilizador`, `id_spot`, `metodo`, `feito_em`, `terminado_em` | `che_id`, `che_uti_id`, `che_spo_id`, `che_metodo`, `che_feito_em`, `che_terminado_em` |
| avaliacao_spot | `id_avaliacao`, `id_checkin`, `ambiente`, `musica`, `preco`, `servico`, `comentario`, `criada_em` | `avs_id`, `avs_che_id`, `avs_ambiente`, … |
| bebida | `id_bebida`, `nome`, `categoria`, `volume_ml`, `teor_alcool` | `beb_id`, `beb_nome`, `beb_categoria`, `beb_volume_ml`, `beb_teor_alcool` |
| bebida_spot | `id_bebida_spot`, `id_spot`, `id_bebida`, `nome_na_carta`, `preco_eur` | `bsp_id`, `bsp_spo_id`, `bsp_beb_id`, `bsp_nome_na_carta`, `bsp_preco_eur` |
| avaliacao_bebida | `id_avaliacao_bebida`, `id_checkin`, `id_bebida_spot`, `nota`, `comentario`, `criada_em` | `avb_id`, `avb_che_id`, `avb_bsp_id`, `avb_nota`, … |
| noite | `id_noite`, `id_utilizador`, `iniciada_em`, `terminada_em` | `noi_id`, `noi_uti_id`, `noi_iniciada_em`, `noi_terminada_em` |
| consumo | `id_consumo`, `id_noite`, `id_bebida`, `id_spot`, `consumido_em` | `con_id`, `con_noi_id`, `con_beb_id`, `con_spo_id`, `con_consumido_em` |
| mensagem | `id_mensagem`, `id_spot`, `id_utilizador`, `texto`, `enviada_em` | `men_id`, `men_spo_id`, `men_uti_id`, `men_texto`, `men_enviada_em` |
| denuncia | `id_denuncia`, `id_mensagem`, `id_denunciante`, `id_denunciado`, … | `den_id`, `den_men_id`, `den_uti_id_denunciante`, `den_uti_id_denunciado`, … |
| bloqueio | `id_utilizador`, `id_bloqueado`, `criado_em` | `blo_uti_id`, `blo_uti_id_bloqueado`, `blo_criado_em` |

## Adaptações onde a regra não chegava

- **Duas chaves estrangeiras para a mesma tabela** (`denuncia`, `bloqueio`). O exemplo da UC não tem nenhum caso destes. Ao nome normal acrescenta-se o papel: `den_uti_id_denunciante` e `den_uti_id_denunciado`.
- **`bloqueio` sem `blo_id`.** Mantém a chave primária composta (`blo_uti_id`, `blo_uti_id_bloqueado`), como no original. Assim o mesmo bloqueio não pode ficar repetido.
- **`ON DELETE`.** O exemplo usa sempre `NO ACTION`. Aqui mantêm-se as regras do original (`CASCADE` e `SET NULL`), porque a eliminação de conta (RF17) depende delas.
- **Com `DROP/CREATE DATABASE`** no início do `create.sql`, ao contrário do exemplo, para recriar a BD `spotted` de raiz com um só comando.

## Como criar a BD

```bash
mysql -u root -p < database/create.sql
mysql -u root -p spotted < database/populate.sql
```
