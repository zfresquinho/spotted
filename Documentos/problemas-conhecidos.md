# Problemas conhecidos

Lista de problemas encontrados durante o desenvolvimento e ainda por resolver. Atualizado a 13 de dezembro de 2026.

Quando um problema for resolvido, mover para a secção **Resolvidos** com a data e o commit.

## A minha noite

| # | Problema | Onde | Impacto | Correção proposta | Prioridade |
|---|---|---|---|---|---|
| N3 | Não é possível apagar um consumo registado por engano | Servidor e app | Um toque a mais fica na estimativa para sempre | Rota `DELETE /api/noites/atual/consumos/:id` e gesto de apagar na lista | Média |
| N4 | Não há limite para valores absurdos | `bac_calculador.dart` | A app mostra taxas impossíveis (ex.: 15 g/L) sem aviso | Avisar quando a estimativa ultrapassa um valor plausível | Baixa |

## Registo e autenticação

| # | Problema | Onde | Impacto | Correção proposta | Prioridade |
|---|---|---|---|---|---|
| A2 | A validação de email aceita `@.` | `register_widget.dart`, `auth.controller.js` | Contas com emails inválidos (já existe uma: utilizador 5) | Validar com expressão regular nos dois lados | Média |

## Outros

| # | Problema | Onde | Impacto | Correção proposta | Prioridade |
|---|---|---|---|---|---|
| O5 | A API não preenche `con_spo_id` nos consumos novos | `noite.model.js` | Não se sabe em que spot foi cada bebida registada pela app | Guardar o spot do check-in ativo ao registar a bebida | Baixa |
| O6 | Q3 e Q6 do `queries.sql` ignoram o checkout (`che_terminado_em`) | `database/queries.sql` | As consultas contam check-ins já terminados | Juntar `AND che_terminado_em IS NULL`, como no servidor | Baixa |
| O7 | Não há uma forma manual de terminar a noite | Servidor e app | A noite só termina sozinha, 6 h depois da última bebida | Botão "Terminar noite" e rota `POST /noites/atual/terminar` | Baixa |

## Dados de teste a limpar

Nenhum. A BD foi recriada a 05/12/2026 com o `populate.sql` da convenção, e os testes feitos depois disso apagaram os dados que criaram.

## Resolvidos

| # | Problema | Data | Commit |
|---|---|---|---|
| A1 | O servidor escreve o corpo do registo na consola | 08/11/2026 | já corrigido antes |
| A3 | A confirmação da palavra-passe não é comparada | 08/11/2026 | 7123720 |
| A5 | Após o registo a app não muda para o login | 08/11/2026 | 7123720 |
| O1 | O teste de widget não compila | 08/11/2026 | já corrigido antes |
| O4 | `api.md` desatualizado | 08/11/2026 | ea4ab84 |
| N1 | A hora "abaixo de 0,5 g/L" mostra só hora e minutos, sem o dia | 08/11/2026 | 5aada8e |
| N2 | Tocar num botão de bebida não dá feedback | 08/11/2026 | ba84ba2 |
| N6 | O ecrã não se atualiza com o tempo | 08/11/2026 | 5aada8e |
| N9 | `serie()` usa `?? DateTime.now()` | 08/11/2026 | 5aada8e |
| O2 | O filtro de preço só vai até 3 | 08/11/2026 | 86c764c |
| O3 | O `AndroidManifest.xml` principal não declara permissões | 08/11/2026 | ebff853 |
| A4 | O registo não pede peso nem sexo (resolvido no ecrã de perfil) | 23/11/2026 | 2169537 |
| A6 | O servidor aceitava peso entre 1 e 29 kg, mas a BD só aceita 30–300 | 04/12/2026 | 5f6ed9c |
| N5 | Cada botão registava sempre a primeira bebida da categoria (resolvido com a escolha da bebida num balão, RF09) | 11/12/2026 | ce59e9c |
| N8 | O modelo descontava eliminação com a taxa já a zero (resolvido: a noite recomeça quando a taxa chega a 0, absorção em 1 h e hora pelo método da bisseção) | 04/12/2026 | 5aada8e · 3be3e73 · 79dbcbb |
| N7 | A noite nunca terminava (resolvido: o servidor fecha-a ao fim de 6 h sem bebidas; ver O7) | 12/12/2026 | 4f056cb |
| C1 | Na ficha do spot, tocar várias vezes em "Fazer check-in" mostrava "Check-in feito" sem o check-in ser feito (o botão fazia GPS mas tinha o ícone do QR) | 13/12/2026 | ef1ee4b |
| C2 | Os check-ins com mais de 4 h ficavam sem hora de fim na BD (resolvido: o servidor fecha-os com a hora do check-in + 4 h) | 13/12/2026 | ef1ee4b |
| C3 | O aviso "fora da área permitida" ficava no ecrã de Check-in até reabrir a app (resolvido: desaparece ao fim de 10 s ou ao mudar de separador) | 13/12/2026 | 24e13f5 |
| O8 | 3 dos 8 testes da estimativa ainda esperavam os valores do modelo antigo e falhavam | 13/12/2026 | 501dc9e |
