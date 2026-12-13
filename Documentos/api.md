# Spotted — Documentação da API REST

Formato: [Bocoup — Documenting your API](https://bocoup.com/blog/documenting-your-api).
URL base (desenvolvimento): `http://localhost:3000/api`
URL base (produção, Render): `https://spotted-htb7.onrender.com/api`
Todas as respostas são JSON em UTF-8.

**Erros:** a maior parte dos endpoints devolve `{ "erro": "mensagem" }`. Os endpoints de autenticação, de noite e o middleware de sessão ainda devolvem `{ "message": "mensagem" }` (ver [Notas gerais](#notas-gerais)).

**Autenticação:** os endpoints marcados com 🔒 exigem o cabeçalho
`Authorization: Bearer <token>`, com o token devolvido pelo login. Sem token, ou com um token inválido ou expirado, a resposta é:

* **Código:** 401 — `{ "message": "sessao em falta" }` (sem cabeçalho) ou `{ "message": "Sessão em falta ou expirada." }` (token inválido)

## Índice

| Método | URL | Descrição | 🔒 |
|---|---|---|---|
| GET | `/health` | Estado da API e da BD | |
| POST | `/auth/registar` | Criar conta | |
| POST | `/auth/login` | Iniciar sessão (devolve JWT) | |
| GET | `/auth/perfil` | Ver o perfil | 🔒 |
| PUT | `/auth/peso` | Guardar o peso | 🔒 |
| PUT | `/auth/sexo` | Guardar o sexo | 🔒 |
| PUT | `/auth/email` | Mudar o email | 🔒 |
| GET | `/auth/exportar` | Exportar todos os dados (RGPD) | 🔒 |
| DELETE | `/auth/conta` | Eliminar a conta e os dados (RGPD) | 🔒 |
| GET | `/spots` | Listar spots | |
| GET | `/spots/:id` | Obter um spot (ficha) | |
| POST | `/spots/:id/avaliacoes` | Avaliar um spot (exige check-in) | 🔒 |
| GET | `/bebidas` | Catálogo de bebidas | |
| POST | `/checkins/gps` | Check-in por GPS | 🔒 |
| POST | `/checkins/qr` | Check-in por código QR | 🔒 |
| GET | `/checkins/ativos` | Check-ins ativos do utilizador | 🔒 |
| POST | `/checkins/:id/checkout` | Terminar um check-in | 🔒 |
| GET | `/checkins/spots` | Spots visitados pelo utilizador | 🔒 |
| POST | `/checkins/:id/avaliacoes-bebida` | Avaliar uma bebida da carta (exige check-in) | 🔒 |
| GET | `/noites/atual` | Noite ativa com consumos | 🔒 |
| POST | `/noites/atual/consumos` | Registar uma bebida na noite ativa | 🔒 |
| GET | `/noites` | Histórico de noites | 🔒 |

---

## Estado da API

Confirma que o servidor está a correr e se a base de dados responde.

* **URL:** `/health`
* **Método:** `GET`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:** nenhum
* **Resposta de sucesso:**
  * **Código:** 200
  * **Conteúdo:** `{ "estado": "ok", "servico": "spotted-api", "baseDeDados": "ok" }`
* **Resposta de erro:** não aplicável (se a BD falhar, `baseDeDados` indica o motivo, ex.: `"indisponível (ECONNREFUSED)"`)
* **Exemplo de chamada:** `curl http://localhost:3000/api/health`
* **Notas:** usado para testar a ligação a partir da app.

---

## Criar conta

Regista um novo utilizador. Só são aceites maiores de 18 anos que aceitem os termos de privacidade (RGPD).

* **URL:** `/auth/registar`
* **Método:** `POST`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:**
  * Obrigatórios:
    * `nome=[texto]`
    * `email=[texto]`
    * `password=[texto]` — mínimo 8 caracteres
    * `data_nascimento=[data AAAA-MM-DD]` — idade ≥ 18
    * `aceitou_rgpd=[booleano]` — tem de ser `true`
  ```json
  {
    "nome": "Ana Silva",
    "email": "ana@exemplo.pt",
    "password": "segredo123",
    "data_nascimento": "2000-05-14",
    "aceitou_rgpd": true
  }
  ```
* **Resposta de sucesso:**
  * **Código:** 201
  * **Conteúdo:** `{ "message": "Utilizador registado com sucesso.", "id": 7 }`
* **Resposta de erro:**
  * **Código:** 400 — `{ "message": "Faltam prencher campos obrigatórios." }`
  * **Código:** 400 — `{ "message": "Email inválido." }`
  * **Código:** 400 — `{ "message": "A password deve ter pelo menos 8 caracteres." }`
  * **Código:** 400 — `{ "message": "Data de nascimento inválida." }`
  * **Código:** 400 — `{ "message": "É necessário ter pelo menos 18 anos para se registar." }`
  * **Código:** 400 — `{ "message": "É necessário aceitar os termos de privacidade." }`
  * **Código:** 400 — `{ "message": "Email já registado." }`
* **Exemplo de chamada:**
  ```bash
  curl -X POST http://localhost:3000/api/auth/registar \
    -H "Content-Type: application/json" \
    -d '{"nome":"Ana Silva","email":"ana@exemplo.pt","password":"segredo123","data_nascimento":"2000-05-14","aceitou_rgpd":true}'
  ```
* **Notas:** a password é guardada com bcrypt (custo 10). A data de aceitação do RGPD fica em `aceitou_rgpd_em`. O registo não pede peso nem sexo, por isso a estimativa de alcoolemia não funciona em contas novas (ver `problemas-conhecidos.md`, A4).

---

## Iniciar sessão

Valida as credenciais e devolve um JWT para usar nos endpoints 🔒.

* **URL:** `/auth/login`
* **Método:** `POST`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:**
  * Obrigatórios: `email=[texto]`, `password=[texto]`
  ```json
  { "email": "ana@exemplo.pt", "password": "segredo123" }
  ```
* **Resposta de sucesso:**
  * **Código:** 200
  * **Conteúdo:** `{ "message": "Login bem-sucedido", "id": 7, "token": "eyJhbGciOi…" }`
* **Resposta de erro:**
  * **Código:** 400 — `{ "message": "Faltam preencher campos obrigatórios." }`
  * **Código:** 401 — `{ "message": "Credenciais inválidas." }` (email inexistente ou password errada; a mensagem é a mesma de propósito)
* **Exemplo de chamada:**
  ```bash
  curl -X POST http://localhost:3000/api/auth/login \
    -H "Content-Type: application/json" \
    -d '{"email":"ana@exemplo.pt","password":"segredo123"}'
  ```
* **Notas:** o token contém `{ id }` e a validade é definida por `JWT_EXPIRES_IN` no `.env`. A app guarda-o em `SharedPreferences`.

---

## Ver perfil 🔒

Devolve os dados da conta do utilizador autenticado.

* **URL:** `/auth/perfil`
* **Método:** `GET`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:** nenhum
* **Resposta de sucesso:**
  * **Código:** 200
  * **Conteúdo:**
    ```json
    { "nome": "Beatriz Costa", "email": "beatriz@exemplo.pt", "pesoKg": 50, "sexo": "F", "dataNascimento": "2005-05-09" }
    ```
* **Resposta de erro:**
  * **Código:** 401 — sessão em falta ou expirada
  * **Código:** 404 — `{ "message": " User não encontrado" }`
* **Exemplo de chamada:** `curl -H "Authorization: Bearer $TOKEN" http://localhost:3000/api/auth/perfil`
* **Notas:** `pesoKg` e `sexo` são opcionais e podem vir a `null`.

---

## Guardar peso 🔒

* **URL:** `/auth/peso`
* **Método:** `PUT`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:**
  * Obrigatórios: `pesoKg=[número entre 30 e 300]`
  ```json
  { "pesoKg": 62 }
  ```
* **Resposta de sucesso:**
  * **Código:** 200 — `{ "message": "Peso adicionado com sucesso" }`
* **Resposta de erro:**
  * **Código:** 400 — `{ "message": "Peso invalido" }`
  * **Código:** 401 — sessão em falta ou expirada
  * **Código:** 404 — `{ "message": "User não encontrado" }`
* **Exemplo de chamada:**
  ```bash
  curl -X PUT http://localhost:3000/api/auth/peso \
    -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
    -d '{"pesoKg":62}'
  ```
* **Notas:** usado só para a estimativa de alcoolemia; nunca aparece no perfil público.

---

## Guardar sexo 🔒

* **URL:** `/auth/sexo`
* **Método:** `PUT`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:**
  * Obrigatórios: `sexo=["M" | "F"]`
  ```json
  { "sexo": "F" }
  ```
* **Resposta de sucesso:**
  * **Código:** 200 — `{ "message": "Genero adicionado com sucesso" }`
* **Resposta de erro:**
  * **Código:** 400 — `{ "message": "Genero invalido" }`
  * **Código:** 401 — sessão em falta ou expirada
  * **Código:** 404 — `{ "message": "User não encontrado" }`
* **Exemplo de chamada:**
  ```bash
  curl -X PUT http://localhost:3000/api/auth/sexo \
    -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
    -d '{"sexo":"F"}'
  ```
* **Notas:** usado só para a estimativa de alcoolemia (constante de Widmark).

---

## Mudar email 🔒

* **URL:** `/auth/email`
* **Método:** `PUT`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:**
  * Obrigatórios: `email=[texto com "@" e "."]`
  ```json
  { "email": "beatriz.costa@exemplo.pt" }
  ```
* **Resposta de sucesso:**
  * **Código:** 200 — `{ "message": "Email alterado com sucesso" }`
* **Resposta de erro:**
  * **Código:** 400 — `{ "message": "Email inválido." }`
  * **Código:** 400 — `{ "message": "Email já registado." }` (pertence a outra conta)
  * **Código:** 401 — sessão em falta ou expirada
  * **Código:** 404 — `{ "message": "User não encontrado" }`
* **Exemplo de chamada:**
  ```bash
  curl -X PUT http://localhost:3000/api/auth/email \
    -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
    -d '{"email":"beatriz.costa@exemplo.pt"}'
  ```
* **Notas:** enviar o próprio email atual não dá erro. O token continua válido, porque só guarda o id.

---

## Exportar dados 🔒

Devolve todos os dados pessoais do utilizador num só JSON (direito de acesso, RGPD).

* **URL:** `/auth/exportar`
* **Método:** `GET`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:** nenhum
* **Resposta de sucesso:**
  * **Código:** 200
  * **Conteúdo:**
    ```json
    {
      "conta": { "nome": "Beatriz Costa", "email": "beatriz@exemplo.pt", "dataNascimento": "2005-05-09",
                 "pesoKg": 50, "sexo": "F", "criadoEm": "2026-12-05 20:08:20" },
      "checkins": [ { "spot": "Bar do Oriente Green Campus", "metodo": "QR",
                      "feitoEm": "2026-11-18 18:00:00", "terminadoEm": "2026-11-18 20:00:00" } ],
      "avaliacoes": [ { "spot": "Bar do Oriente Green Campus", "ambiente": 4, "musica": 3, "preco": 5,
                        "servico": 4, "comentario": "…", "criadaEm": "2026-12-05 20:08:20" } ],
      "avaliacoesBebidas": [ { "bebida": "Sangria", "nota": 4, "comentario": null, "criadaEm": "…" } ],
      "consumos": [ { "bebida": "Imperial", "consumidoEm": "2026-12-11 19:22:15", "noite": "2026-12-09 22:39:13" } ],
      "mensagens": []
    }
    ```
* **Resposta de erro:**
  * **Código:** 401 — sessão em falta ou expirada
  * **Código:** 404 — `{ "message": "User não encontrado" }`
* **Exemplo de chamada:** `curl -H "Authorization: Bearer $TOKEN" http://localhost:3000/api/auth/exportar`
* **Notas:** nunca inclui a palavra-passe (nem o hash).

---

## Eliminar conta 🔒

Apaga a conta e, em cascata, todos os dados do utilizador (check-ins, avaliações, noites, consumos, mensagens). Direito ao apagamento, RGPD.

* **URL:** `/auth/conta`
* **Método:** `DELETE`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:** nenhum
* **Resposta de sucesso:**
  * **Código:** 200 — `{ "message": "Conta eliminada" }`
* **Resposta de erro:**
  * **Código:** 401 — sessão em falta ou expirada
  * **Código:** 404 — `{ "message": "User não encontrado" }`
* **Exemplo de chamada:** `curl -X DELETE -H "Authorization: Bearer $TOKEN" http://localhost:3000/api/auth/conta`
* **Notas:** não pode ser desfeito. A app pede confirmação antes e termina a sessão a seguir.

---

## Listar spots

Devolve todos os spots, com média das avaliações e o número de pessoas com check-in ativo, opcionalmente filtrados por zona.

* **URL:** `/spots`
* **Método:** `GET`
* **Parâmetros de URL:**
  * Opcionais: `zona=[inteiro]` — id da zona
* **Parâmetros de dados:** nenhum
* **Resposta de sucesso:**
  * **Código:** 200
  * **Conteúdo:**
    ```json
    [
      {
        "id": 1, "nome": "Terraço Lua Nova", "descricao": "Rooftop com vista…",
        "morada": "Rua Fictícia do Alecrim, 12",
        "latitude": 38.7089, "longitude": -9.1433, "nivelPreco": 3,
        "horaAbertura": "18:00:00", "horaFecho": "02:00:00",
        "zona": "Cais do Sodré", "tipo": "Rooftop", "media": 4, "nAvaliacoes": 2,
        "pessoasAgora": 3
      }
    ]
    ```
* **Resposta de erro:**
  * **Código:** 500 — `{ "erro": "…" }`
* **Exemplo de chamada:** `curl "http://localhost:3000/api/spots?zona=2"`
* **Notas:** `media` é `null` quando o spot ainda não tem avaliações. `pessoasAgora` conta os check-ins sem checkout e feitos há menos de 4 horas; a app usa-o para a lista "Em alta agora" (RF18), ordenando os spots do mais cheio para o menos cheio.

---

## Obter um spot

* **URL:** `/spots/:id`
* **Método:** `GET`
* **Parâmetros de URL:**
  * Obrigatórios: `id=[inteiro]`
* **Parâmetros de dados:** nenhum
* **Resposta de sucesso:**
  * **Código:** 200
  * **Conteúdo:** os campos da lista, mais as médias por critério, as pessoas com check-in ativo e as 3 bebidas mais bem avaliadas da carta (ranking do RF15):
    ```json
    {
      "id": 1, "nome": "Lux Frágil", "tipo": "Discoteca", "zona": "Santa Apolónia",
      "horaAbertura": "23:00:00", "horaFecho": "06:00:00",
      "media": 3.83, "nAvaliacoes": 3,
      "mediaAmbiente": 5, "mediaMusica": 5, "mediaPreco": 2, "mediaServico": 3.3,
      "pessoasAgora": 0,
      "cocktails": [ { "nome": "Mojito da Casa", "media": 4.5 } ]
    }
    ```
* **Resposta de erro:**
  * **Código:** 404 — `{ "erro": "Spot não encontrado" }`
* **Exemplo de chamada:** `curl http://localhost:3000/api/spots/1`
* **Notas:** as médias vêm a `null` quando o spot ainda não tem avaliações; `cocktails` vem `[]` quando nenhuma bebida da carta foi avaliada.

---

## Avaliar spot 🔒

Publica a avaliação da visita atual (RF08). Só é possível com um check-in ativo nesse spot, e uma vez por check-in.

* **URL:** `/spots/:id/avaliacoes`
* **Método:** `POST`
* **Parâmetros de URL:**
  * Obrigatórios: `id=[inteiro]` — id do spot
* **Parâmetros de dados:**
  * Obrigatórios: `ambiente`, `musica`, `preco`, `servico` — `[inteiro de 1 a 5]`
  * Opcionais: `comentario=[texto]`
  ```json
  { "ambiente": 5, "musica": 4, "preco": 3, "servico": 4, "comentario": "DJ bom a partir da meia-noite." }
  ```
* **Resposta de sucesso:**
  * **Código:** 201 — `{ "mensagem": "Avaliação publicada." }`
* **Resposta de erro:**
  * **Código:** 400 — `{ "erro": "As notas têm de ser números inteiros de 1 a 5." }`
  * **Código:** 401 — sessão em falta ou expirada
  * **Código:** 403 — `{ "erro": "Precisas de check-in neste spot para avaliar." }`
  * **Código:** 409 — `{ "erro": "Já avaliaste esta visita." }`
* **Exemplo de chamada:**
  ```bash
  curl -X POST http://localhost:3000/api/spots/1/avaliacoes \
    -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
    -d '{"ambiente":5,"musica":4,"preco":3,"servico":4}'
  ```
* **Notas:** a avaliação fica ligada ao check-in (não ao utilizador diretamente), o que garante que só avalia quem lá esteve.

---

## Catálogo de bebidas

Devolve todas as bebidas, ordenadas por categoria e nome. Usado pelo contador de "A minha noite".

* **URL:** `/bebidas`
* **Método:** `GET`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:** nenhum
* **Resposta de sucesso:**
  * **Código:** 200
  * **Conteúdo:**
    ```json
    [
      { "id": 1, "nome": "Imperial", "categoria": "Cerveja", "volumeMl": 200, "teorAlcool": 5.0 },
      { "id": 4, "nome": "Mojito", "categoria": "Cocktail", "volumeMl": 250, "teorAlcool": 10.0 }
    ]
    ```
* **Resposta de erro:**
  * **Código:** 500 — `{ "erro": "…" }`
* **Exemplo de chamada:** `curl http://localhost:3000/api/bebidas`
* **Notas:** `categoria` é uma de `Cerveja`, `Vinho`, `Cocktail`, `Shot`, `Destilado`, `Sem alcool`. `teorAlcool` está em % vol.

---

## Check-in por GPS 🔒

Faz check-in num spot se o utilizador estiver dentro do raio permitido.

* **URL:** `/checkins/gps`
* **Método:** `POST`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:**
  * Obrigatórios:
    * `idSpot=[inteiro > 0]`
    * `latitude=[número entre -90 e 90]`
    * `longitude=[número entre -180 e 180]`
    * `accuracy=[número ≥ 0]` — precisão do GPS em metros
  ```json
  { "idSpot": 1, "latitude": 38.70892, "longitude": -9.14331, "accuracy": 12 }
  ```
* **Resposta de sucesso:**
  * **Código:** 201 — `{ "mensagem": "Check-in GPS realizado com sucesso.", "idCheckin": 15, "metodo": "GPS" }`
  * **Código:** 200 — `{ "mensagem": "Já tens um check-in ativo neste Spot.", "idCheckin": 15, "metodo": "GPS" }`
* **Resposta de erro:**
  * **Código:** 400 — `{ "erro": "Dados de localização inválidos." }`
  * **Código:** 401 — sessão em falta ou expirada
  * **Código:** 403 — `{ "erro": "Estás fora da área permitida para fazer check-in.", "distancia": 340, "raioPermitido": 100 }`
  * **Código:** 404 — `{ "erro": "Spot não encontrado." }`
  * **Código:** 422 — `{ "erro": "Precisão GPS insuficiente. Tenta obter uma localização mais precisa." }`
* **Exemplo de chamada:**
  ```bash
  curl -X POST http://localhost:3000/api/checkins/gps \
    -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
    -d '{"idSpot":1,"latitude":38.70892,"longitude":-9.14331,"accuracy":12}'
  ```
* **Notas:** a distância é calculada com a fórmula de Haversine. O raio (`CHECKIN_GPS_RADIUS_METERS`) e a precisão máxima (`CHECKIN_GPS_MAX_ACCURACY_METERS`) vêm do `.env` e valem 100 m por omissão. Um check-in conta como ativo durante 4 horas ou até ser feito o checkout. Os check-ins com mais de 4 horas são fechados sozinhos (`che_terminado_em` = hora do check-in + 4 h) sempre que se cria ou lista um check-in. O utilizador pode ter check-ins ativos em vários spots ao mesmo tempo, mas não dois no mesmo spot (a criação usa uma transação com `FOR UPDATE` para evitar duplicados).

---

## Check-in por QR 🔒

Faz check-in no spot cujo código QR foi lido.

* **URL:** `/checkins/qr`
* **Método:** `POST`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:**
  * Obrigatórios: `codigoQR=[UUID]`
  ```json
  { "codigoQR": "7c1e4b2a-0001-4a1b-9c00-000000000001" }
  ```
* **Resposta de sucesso:**
  * **Código:** 201 — `{ "mensagem": "Check-in QR realizado com sucesso.", "idCheckin": 16, "metodo": "QR" }`
  * **Código:** 200 — `{ "mensagem": "Já tens um check-in ativo neste Spot.", "idCheckin": 16, "metodo": "QR" }`
* **Resposta de erro:**
  * **Código:** 400 — `{ "erro": "Código QR inválido." }` (não é um UUID)
  * **Código:** 401 — sessão em falta ou expirada
  * **Código:** 404 — `{ "erro": "Código QR não reconhecido." }`
* **Exemplo de chamada:**
  ```bash
  curl -X POST http://localhost:3000/api/checkins/qr \
    -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
    -d '{"codigoQR":"7c1e4b2a-0001-4a1b-9c00-000000000001"}'
  ```
* **Notas:** cada spot tem um UUID único na coluna `codigo_qr`, que é o conteúdo do QR afixado no local.

---

## Check-ins ativos 🔒

Lista os check-ins ativos do utilizador autenticado (sem checkout e feitos há menos de 4 horas), do mais recente para o mais antigo.

* **URL:** `/checkins/ativos`
* **Método:** `GET`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:** nenhum
* **Resposta de sucesso:**
  * **Código:** 200
  * **Conteúdo:**
    ```json
    [
      {
        "id_checkin": 16, "id_spot": 1, "metodo": "QR",
        "feito_em": "2026-11-07 23:10:00", "spot_nome": "Terraço Lua Nova"
      }
    ]
    ```
* **Resposta de erro:**
  * **Código:** 401 — sessão em falta ou expirada
* **Exemplo de chamada:** `curl -H "Authorization: Bearer $TOKEN" http://localhost:3000/api/checkins/ativos`
* **Notas:** devolve `[]` quando não há check-ins ativos. Os campos vêm em `snake_case`, ao contrário dos outros endpoints.

---

## Terminar check-in 🔒

Faz checkout de um check-in ativo do próprio utilizador.

* **URL:** `/checkins/:id/checkout`
* **Método:** `POST`
* **Parâmetros de URL:**
  * Obrigatórios: `id=[inteiro > 0]` — id do check-in
* **Parâmetros de dados:** nenhum
* **Resposta de sucesso:**
  * **Código:** 200 — `{ "mensagem": "Checkout realizado com sucesso." }`
* **Resposta de erro:**
  * **Código:** 400 — `{ "erro": "Identificador de check-in inválido." }`
  * **Código:** 401 — sessão em falta ou expirada
  * **Código:** 404 — `{ "erro": "Check-in ativo não encontrado." }` (não existe, já terminou ou é de outro utilizador)
* **Exemplo de chamada:** `curl -X POST -H "Authorization: Bearer $TOKEN" http://localhost:3000/api/checkins/16/checkout`

---

## Spots visitados 🔒

Lista os spots onde o utilizador já fez check-in, com o número de visitas e a data da última, da visita mais recente para a mais antiga (RF16).

* **URL:** `/checkins/spots`
* **Método:** `GET`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:** nenhum
* **Resposta de sucesso:**
  * **Código:** 200
  * **Conteúdo:**
    ```json
    [
      { "id_spot": 31, "nome": "Bar do Oriente Green Campus", "zona": "Parque das Nações",
        "visitas": 2, "ultima_visita": "2026-11-18 18:00:00" }
    ]
    ```
* **Resposta de erro:**
  * **Código:** 401 — sessão em falta ou expirada
* **Exemplo de chamada:** `curl -H "Authorization: Bearer $TOKEN" http://localhost:3000/api/checkins/spots`
* **Notas:** devolve `[]` sem check-ins. Campos em `snake_case`, como `/checkins/ativos`.

---

## Avaliar bebida 🔒

Avalia uma bebida da carta do spot onde o utilizador tem check-in ativo (RF15). Uma avaliação por bebida e por check-in. As médias aparecem no ranking da ficha do spot (`cocktails` em [Obter um spot](#obter-um-spot)).

* **URL:** `/checkins/:id/avaliacoes-bebida`
* **Método:** `POST`
* **Parâmetros de URL:**
  * Obrigatórios: `id=[inteiro > 0]` — id do check-in
* **Parâmetros de dados:**
  * Obrigatórios: `idBebidaSpot=[inteiro > 0]` — linha da carta (`bebida_spot`), `nota=[inteiro de 1 a 5]`
  * Opcionais: `comentario=[texto até 300 caracteres]`
  ```json
  { "idBebidaSpot": 88, "nota": 4, "comentario": "Bem tirada e fresquinha." }
  ```
* **Resposta de sucesso:**
  * **Código:** 201 — `{ "mensagem": "Avaliação da bebida publicada." }`
* **Resposta de erro:**
  * **Código:** 400 — `{ "erro": "Check-in ou bebida inválidos." }`
  * **Código:** 400 — `{ "erro": "A nota tem de ser um número inteiro de 1 a 5." }`
  * **Código:** 400 — `{ "erro": "O comentário tem de ter no máximo 300 caracteres." }`
  * **Código:** 401 — sessão em falta ou expirada
  * **Código:** 403 — `{ "erro": "Só podes avaliar bebidas da carta do spot onde tens check-in ativo." }` (check-in de outra pessoa, terminado, com mais de 4 h, ou bebida de outro spot)
  * **Código:** 409 — `{ "erro": "Já avaliaste esta bebida nesta visita." }`
* **Exemplo de chamada:**
  ```bash
  curl -X POST http://localhost:3000/api/checkins/51/avaliacoes-bebida \
    -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
    -d '{"idBebidaSpot":88,"nota":4}'
  ```
* **Notas:** a app obtém o `idCheckin` e o `idBebidaSpot` do campo `avaliar` de [Registar consumo](#registar-consumo-). O servidor volta a validar tudo, por isso um pedido feito fora da app (ex.: Postman) também é recusado se não cumprir as regras.

---

## Noite ativa 🔒

Devolve a noite ativa do utilizador, as bebidas registadas e o peso e o sexo do perfil. A app usa estes dados para calcular a estimativa de alcoolemia (Widmark).

* **URL:** `/noites/atual`
* **Método:** `GET`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:** nenhum
* **Resposta de sucesso:**
  * **Código:** 200
  * **Conteúdo:**
    ```json
    {
      "id": 3,
      "iniciadaEm": "2026-11-07 22:30:00",
      "pesoKg": 70,
      "sexo": "F",
      "consumos": [
        {
          "id": 21, "consumidoEm": "2026-11-07 22:31:05",
          "idBebida": 4, "nome": "Mojito", "categoria": "Cocktail",
          "volumeMl": 250, "teorAlcool": 10.0
        }
      ]
    }
    ```
* **Resposta de erro:**
  * **Código:** 401 — sessão em falta ou expirada
  * **Código:** 404 — `{ "message": "Perfil não encontrado" }`
* **Exemplo de chamada:** `curl -H "Authorization: Bearer $TOKEN" http://localhost:3000/api/noites/atual`
* **Notas:** as noites paradas há mais de 6 horas são fechadas antes de responder. Sem noite ativa, responde 200 com `id` e `iniciadaEm` a `null` e `consumos: []`. `pesoKg` e `sexo` podem vir a `null`; nesse caso a app não mostra estimativa.

---

## Registar consumo 🔒

Regista uma bebida na noite ativa. Se o utilizador ainda não tiver noite ativa, é criada uma automaticamente.

* **URL:** `/noites/atual/consumos`
* **Método:** `POST`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:**
  * Obrigatórios: `idBebida=[inteiro > 0]`
  ```json
  { "idBebida": 4 }
  ```
* **Resposta de sucesso:**
  * **Código:** 201
  * **Conteúdo:**
    ```json
    {
      "id": 107, "consumidoEm": "2026-12-12 15:17:05",
      "idBebida": 1, "nome": "Imperial", "categoria": "Cerveja",
      "volumeMl": 200, "teorAlcool": 5,
      "avaliar": {
        "idCheckin": 51, "idBebidaSpot": 88,
        "spot": "Bar do Oriente Green Campus", "bebida": "Imperial"
      }
    }
    ```
* **Resposta de erro:**
  * **Código:** 400 — `{ "message": "idBebida inválido" }`
  * **Código:** 401 — sessão em falta ou expirada
  * **Código:** 404 — `{ "message": "Bebida não encontrada" }`
* **Exemplo de chamada:**
  ```bash
  curl -X POST http://localhost:3000/api/noites/atual/consumos \
    -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
    -d '{"idBebida":4}'
  ```
* **Notas:** a hora do consumo é a do servidor (`NOW()`). Uma noite termina sozinha quando passam mais de 6 horas sem bebidas: antes de registar, o servidor fecha essas noites (com a hora da última bebida como fim), e a bebida seguinte abre uma noite nova. O consumo ainda não fica associado ao spot do check-in (`con_spo_id` fica a `NULL`).
  `avaliar` (RF15) vem preenchido quando o utilizador tem um check-in ativo num spot que tem esta bebida na carta e ainda não a avaliou nesse check-in; nos outros casos vem `null`. A app usa-o para abrir o painel de avaliação com os ids certos para [Avaliar bebida](#avaliar-bebida-).

---

## Histórico de noites 🔒

Lista todas as noites do utilizador, da mais recente para a mais antiga, com o número de bebidas de cada uma (RF16).

* **URL:** `/noites`
* **Método:** `GET`
* **Parâmetros de URL:** nenhum
* **Parâmetros de dados:** nenhum
* **Resposta de sucesso:**
  * **Código:** 200
  * **Conteúdo:**
    ```json
    [
      { "id": 37, "iniciadaEm": "2026-12-09 22:39:13", "terminadaEm": "2026-12-11 19:22:15", "nBebidas": 9 },
      { "id": 8,  "iniciadaEm": "2026-11-18 18:05:00", "terminadaEm": "2026-11-18 22:00:00", "nBebidas": 2 }
    ]
    ```
* **Resposta de erro:**
  * **Código:** 401 — sessão em falta ou expirada
* **Exemplo de chamada:** `curl -H "Authorization: Bearer $TOKEN" http://localhost:3000/api/noites`
* **Notas:** `terminadaEm` a `null` indica a noite ativa. Antes de responder, o servidor fecha as noites paradas há mais de 6 horas (ver [Registar consumo](#registar-consumo-)).

---

## Notas gerais

* **Rotas desconhecidas:** qualquer URL que não exista devolve 404 `{ "erro": "Recurso não encontrado" }`.
* **Erros internos:** são tratados num middleware central, que devolve `{ "erro": "<mensagem>" }` com o código do erro ou 500.
* **Tipos:** os decimais (latitude, teor alcoólico, peso…) chegam como número (`decimalNumbers`) e as datas como texto `"AAAA-MM-DD HH:MM:SS"` na hora do servidor, sem fuso (`dateStrings`).
* **CORS:** em desenvolvimento aceita pedidos de qualquer `http://localhost:<porta>`, para o Flutter Web funcionar em qualquer porta.
* **Inconsistências conhecidas:** os endpoints `/auth/*`, `/noites/*` e o middleware de sessão usam a chave `message` nos erros, e os restantes usam `erro`. A mensagem de sucesso também alterna entre `message` e `mensagem`. `/checkins/ativos` devolve campos em `snake_case`. Fica para uniformizar numa próxima versão.

---

## Endpoints planeados

| Método | URL | Descrição | Requisito |
|---|---|---|---|
| GET | `/spots/:id/mensagens` | Mensagens do chat (exige check-in ativo) | RF12 |
| POST | `/spots/:id/mensagens` | Enviar mensagem no chat | RF12 |
| POST | `/mensagens/:id/denuncias` | Denunciar mensagem | RF14 |
| POST | `/utilizadores/:id/bloqueio` | Bloquear utilizador | RF14 |
