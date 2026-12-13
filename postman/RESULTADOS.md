# Testes da API Spotted

Executado a 12/12/2026, 16:00:19 contra `https://spotted-htb7.onrender.com/api`, com o script [`testar-rotas.mjs`](testar-rotas.mjs).

**Resultado: 51 de 51 testes com o código esperado.**

O script cria um utilizador de teste, usa-o em todas as rotas e apaga-o no fim com `DELETE /auth/conta`. Os check-ins, avaliações e consumos dele são apagados em cascata, por isso a BD fica como estava. O token JWT nunca é guardado nos ficheiros.

Cada resposta completa (pedido, código, tempo e corpo) está em [`respostas/`](respostas/), numa pasta por tema e num ficheiro com o nome do teste.

| # | | Método | Rota | Teste | Esperado | Recebido | ms | Resposta |
|---|---|---|---|---|---|---|---|---|
| 1 | ✅ | `GET` | `/health` | Estado do servidor e da BD | 200 | 200 | 300 | [ver](respostas/01-publico/01-health.json) |
| 2 | ✅ | `GET` | `/spots` | Lista os 31 spots (com pessoasAgora, RF18) | 200 | 200 | 86 | [ver](respostas/01-publico/02-listar-spots.json) |
| 3 | ✅ | `GET` | `/spots?zona=2` | Filtra os spots pela zona 2 (Cais do Sodré) | 200 | 200 | 90 | [ver](respostas/01-publico/03-listar-spots-zona-2.json) |
| 4 | ✅ | `GET` | `/spots/1` | Ficha completa do spot 1 (médias por critério e bebidas avaliadas) | 200 | 200 | 182 | [ver](respostas/01-publico/04-ficha-spot-1.json) |
| 5 | ✅ | `GET` | `/spots/9999` | Spot que não existe | 404 | 404 | 88 | [ver](respostas/01-publico/05-ficha-spot-inexistente.json) |
| 6 | ✅ | `GET` | `/bebidas` | Catálogo de bebidas | 200 | 200 | 86 | [ver](respostas/01-publico/06-listar-bebidas.json) |
| 7 | ✅ | `GET` | `/nao-existe` | Rota que não existe | 404 | 404 | 79 | [ver](respostas/01-publico/07-rota-inexistente.json) |
| 8 | ✅ | `POST` | `/auth/registar` | Cria o utilizador de teste | 201 | 201 | 1922 | [ver](respostas/02-auth/08-registar.json) |
| 9 | ✅ | `POST` | `/auth/registar` | Mesmo email outra vez | 400 | 400 | 74 | [ver](respostas/02-auth/09-registar-email-repetido.json) |
| 10 | ✅ | `POST` | `/auth/registar` | Data de nascimento com menos de 18 anos | 400 | 400 | 75 | [ver](respostas/02-auth/10-registar-menor-18.json) |
| 11 | ✅ | `POST` | `/auth/registar` | Sem aceitar os termos de privacidade | 400 | 400 | 78 | [ver](respostas/02-auth/11-registar-sem-rgpd.json) |
| 12 | ✅ | `POST` | `/auth/registar` | Palavra-passe com menos de 8 caracteres | 400 | 400 | 76 | [ver](respostas/02-auth/12-registar-password-curta.json) |
| 13 | ✅ | `POST` | `/auth/login` | Login com a palavra-passe errada | 401 | 401 | 327 | [ver](respostas/02-auth/13-login-password-errada.json) |
| 14 | ✅ | `POST` | `/auth/login` | Login do utilizador de teste (devolve o token JWT) | 200 | 200 | 399 | [ver](respostas/02-auth/14-login.json) |
| 15 | ✅ | `GET` | `/auth/perfil` | Perfil sem token | 401 | 401 | 81 | [ver](respostas/03-perfil/15-perfil-sem-token.json) |
| 16 | ✅ | `GET` | `/auth/perfil` | Perfil do utilizador autenticado | 200 | 200 | 81 | [ver](respostas/03-perfil/16-perfil.json) |
| 17 | ✅ | `PUT` | `/auth/peso` | Guarda o peso (70 kg) | 200 | 200 | 90 | [ver](respostas/03-perfil/17-peso.json) |
| 18 | ✅ | `PUT` | `/auth/peso` | Peso fora do intervalo 30–300 kg | 400 | 400 | 84 | [ver](respostas/03-perfil/18-peso-invalido.json) |
| 19 | ✅ | `PUT` | `/auth/sexo` | Guarda o sexo (F) | 200 | 200 | 98 | [ver](respostas/03-perfil/19-sexo.json) |
| 20 | ✅ | `PUT` | `/auth/email` | Muda o email para um novo | 200 | 200 | 97 | [ver](respostas/03-perfil/20-email.json) |
| 21 | ✅ | `PUT` | `/auth/email` | Email que já pertence a outra conta | 400 | 400 | 117 | [ver](respostas/03-perfil/21-email-de-outro-utilizador.json) |
| 22 | ✅ | `GET` | `/auth/perfil` | Perfil já com peso, sexo e email novos | 200 | 200 | 79 | [ver](respostas/03-perfil/22-perfil-depois-das-alteracoes.json) |
| 23 | ✅ | `POST` | `/checkins/qr` | Check-in sem token | 401 | 401 | 79 | [ver](respostas/04-checkin/23-checkin-sem-token.json) |
| 24 | ✅ | `POST` | `/checkins/qr` | Código QR que não é um UUID | 400 | 400 | 156 | [ver](respostas/04-checkin/24-checkin-qr-formato-invalido.json) |
| 25 | ✅ | `POST` | `/checkins/qr` | Código QR com formato válido mas de nenhum spot | 404 | 404 | 76 | [ver](respostas/04-checkin/25-checkin-qr-desconhecido.json) |
| 26 | ✅ | `POST` | `/checkins/qr` | Check-in por QR no spot 1 (Lux Frágil) | 201 | 201 | 94 | [ver](respostas/04-checkin/26-checkin-qr.json) |
| 27 | ✅ | `POST` | `/checkins/qr` | Segundo check-in no mesmo spot (devolve o que já está ativo) | 200 | 200 | 85 | [ver](respostas/04-checkin/27-checkin-qr-repetido.json) |
| 28 | ✅ | `POST` | `/checkins/gps` | Check-in por GPS no spot 2 estando no IADE (longe) | 403 | 403 | 88 | [ver](respostas/04-checkin/28-checkin-gps-longe.json) |
| 29 | ✅ | `POST` | `/checkins/gps` | Check-in por GPS com precisão de 500 m | 422 | 422 | 163 | [ver](respostas/04-checkin/29-checkin-gps-pouco-preciso.json) |
| 30 | ✅ | `POST` | `/checkins/gps` | Check-in por GPS no spot 2 (Musicbox), à porta | 201 | 201 | 94 | [ver](respostas/04-checkin/30-checkin-gps.json) |
| 31 | ✅ | `GET` | `/checkins/ativos` | Check-ins ativos (os dois de cima) | 200 | 200 | 76 | [ver](respostas/04-checkin/31-checkins-ativos.json) |
| 32 | ✅ | `POST` | `/spots/1/avaliacoes` | Notas fora de 1–5 | 400 | 400 | 78 | [ver](respostas/05-avaliar-spot/32-avaliar-spot-notas-invalidas.json) |
| 33 | ✅ | `POST` | `/spots/3/avaliacoes` | Avaliar o spot 3, onde não há check-in | 403 | 403 | 86 | [ver](respostas/05-avaliar-spot/33-avaliar-spot-sem-checkin.json) |
| 34 | ✅ | `POST` | `/spots/1/avaliacoes` | Avalia o spot 1 com check-in ativo | 201 | 201 | 81 | [ver](respostas/05-avaliar-spot/34-avaliar-spot.json) |
| 35 | ✅ | `POST` | `/spots/1/avaliacoes` | Segunda avaliação na mesma visita | 409 | 409 | 901 | [ver](respostas/05-avaliar-spot/35-avaliar-spot-repetido.json) |
| 36 | ✅ | `GET` | `/noites/atual` | Noite atual antes de registar bebidas | 200 | 200 | 77 | [ver](respostas/06-noite/36-noite-atual-vazia.json) |
| 37 | ✅ | `POST` | `/noites/atual/consumos` | Regista uma bebida que não existe | 404 | 404 | 1071 | [ver](respostas/06-noite/37-consumo-bebida-inexistente.json) |
| 38 | ✅ | `POST` | `/noites/atual/consumos` | Regista um Gin tónico, que está na carta do spot 1 (traz o campo avaliar) | 201 | 201 | 140 | [ver](respostas/06-noite/38-consumo-na-carta.json) |
| 39 | ✅ | `POST` | `/noites/atual/consumos` | Regista um Mojito, que não está na carta de nenhum check-in ativo (avaliar a null) | 201 | 201 | 87 | [ver](respostas/06-noite/39-consumo-fora-da-carta.json) |
| 40 | ✅ | `GET` | `/noites/atual` | Noite atual com os dois consumos | 200 | 200 | 86 | [ver](respostas/06-noite/40-noite-atual.json) |
| 41 | ✅ | `GET` | `/noites` | Histórico de noites (RF16) | 200 | 200 | 76 | [ver](respostas/06-noite/41-historico-noites.json) |
| 42 | ✅ | `POST` | `/checkins/58/avaliacoes-bebida` | Nota 9 na avaliação da bebida | 400 | 400 | 75 | [ver](respostas/06-noite/42-avaliar-bebida-nota-invalida.json) |
| 43 | ✅ | `POST` | `/checkins/58/avaliacoes-bebida` | Bebida da carta de um spot sem check-in (idBebidaSpot 8 = Mojito da Pensão, spot 3) | 403 | 403 | 85 | [ver](respostas/06-noite/43-avaliar-bebida-fora-da-carta.json) |
| 44 | ✅ | `POST` | `/checkins/58/avaliacoes-bebida` | Avalia o Gin tónico do spot 1 (RF15) | 201 | 201 | 98 | [ver](respostas/06-noite/44-avaliar-bebida.json) |
| 45 | ✅ | `POST` | `/checkins/58/avaliacoes-bebida` | Segunda avaliação da mesma bebida na mesma visita | 409 | 409 | 81 | [ver](respostas/06-noite/45-avaliar-bebida-repetida.json) |
| 46 | ✅ | `POST` | `/checkins/58/checkout` | Termina o check-in do spot 1 | 200 | 200 | 83 | [ver](respostas/07-checkout/46-checkout.json) |
| 47 | ✅ | `POST` | `/checkins/58/checkout` | Checkout de um check-in que já terminou | 404 | 404 | 77 | [ver](respostas/07-checkout/47-checkout-repetido.json) |
| 48 | ✅ | `GET` | `/checkins/spots` | Spots visitados (RF16) | 200 | 200 | 97 | [ver](respostas/07-checkout/48-spots-visitados.json) |
| 49 | ✅ | `GET` | `/auth/exportar` | Exporta todos os dados do utilizador (RGPD) | 200 | 200 | 178 | [ver](respostas/08-rgpd/49-exportar-dados.json) |
| 50 | ✅ | `DELETE` | `/auth/conta` | Elimina a conta de teste (apaga tudo em cascata) | 200 | 200 | 79 | [ver](respostas/08-rgpd/50-eliminar-conta.json) |
| 51 | ✅ | `POST` | `/auth/login` | Login com a conta já eliminada | 401 | 401 | 84 | [ver](respostas/08-rgpd/51-login-depois-de-eliminar.json) |

## Como repetir

```bash
node postman/testar-rotas.mjs                              # API online (Render)
node postman/testar-rotas.mjs http://localhost:3000/api    # servidor local
```

Para usar no Postman: importar [`Spotted.postman_collection.json`](Spotted.postman_collection.json) e um dos environments ([`Spotted.postman_environment.json`](Spotted.postman_environment.json) para o Render ou [`Spotted-local.postman_environment.json`](Spotted-local.postman_environment.json) para o servidor local), e correr a coleção pela ordem (Run collection). O login guarda o token e o check-in guarda o `idCheckin` nas variáveis da coleção. Antes de cada execução, mudar o email nos pedidos de registo e login, porque o email não pode repetir.
