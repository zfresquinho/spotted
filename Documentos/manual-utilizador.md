# Manual do utilizador — Spotted

**Descobre o spot, junta-te à noite, volta bem a casa.**

Spotted é uma app para a noite de Lisboa: mostra os bares, discotecas e rooftops num mapa, deixa fazer check-in no local, avaliar o spot e as bebidas, e acompanhar o que bebeste durante a noite com uma estimativa da taxa de álcool no sangue.

> A estimativa de alcoolemia é apenas indicativa. **Nunca a uses para decidir se podes conduzir.**

Grupo g09 · Projeto Multidisciplinar Mobile · Engenharia Informática · IADE, Universidade Europeia · 2026/2027

---

## Índice

1. [Antes de começar](#1-antes-de-começar)
2. [Criar conta e entrar](#2-criar-conta-e-entrar)
3. [O ecrã principal](#3-o-ecrã-principal)
4. [Mapa: encontrar um spot](#4-mapa-encontrar-um-spot)
5. [Ficha do spot](#5-ficha-do-spot)
6. [Fazer check-in](#6-fazer-check-in)
7. [Avaliar um spot](#7-avaliar-um-spot)
8. [A minha noite](#8-a-minha-noite)
9. [Avaliar uma bebida](#9-avaliar-uma-bebida)
10. [Perfil](#10-perfil)
11. [Privacidade e os teus dados](#11-privacidade-e-os-teus-dados)
12. [Problemas frequentes](#12-problemas-frequentes)

---

## 1. Antes de começar

- **Idade:** só podes usar a app se tiveres **18 anos ou mais**.
- **Internet:** a app precisa de ligação à internet.
- **Localização:** é opcional. Serve para veres onde estás no mapa e para fazer check-in por GPS. Sem ela, podes fazer check-in pelo código QR.
- **Câmara:** serve só para ler o código QR do check-in.
- **Instalar:** em Android, abre o ficheiro APK que o grupo te enviou (gerado no GitHub Actions) e permite "instalar apps desta origem"; se aparecer o aviso do Play Protect, escolhe "Instalar mesmo assim". Em iPhone, a app é instalada pelo grupo a partir do Xcode (ainda não está na App Store). O ícone é um pin rosa com um "s".
- **Conta de demonstração:** `beatriz@exemplo.pt` · palavra-passe `Spotted2026!` (todos os dados são fictícios).

---

## 2. Criar conta e entrar

![Ecrã de entrada](img/manual/01-entrar.png)

### Criar conta

1. No ecrã de entrada, toca em **Registar**.
2. Preenche o **Nome Completo**, o **Email**, a **Password** e a **Confirmar Password** (mínimo 8 caracteres).
3. Toca em **Data de nascimento**. Abre-se um calendário; escolhe o dia e toca em **Confirmar**.
4. Marca **Aceitar Termos e Condições**.
5. Toca em **Submeter**. Aparece "Conta criada. Já podes entrar." e voltas ao ecrã de entrada.

![Registo](img/manual/02-registo.png)

A conta não é criada se:
- tiveres menos de 18 anos;
- as duas palavras-passe forem diferentes;
- o email for inválido ou já estiver registado;
- não aceitares os termos.

Em cada caso aparece uma mensagem a explicar o erro.

### Entrar

Escreve o **Email** e a **Password** e toca em **Entrar**. A sessão fica guardada: da próxima vez que abrires a app entras diretamente.

---

## 3. O ecrã principal

A barra em baixo tem quatro separadores:

| Separador | Para que serve |
|---|---|
| **Mapa** | Ver e procurar spots |
| **Check-in** | Fazer check-in por QR ou GPS |
| **A minha noite** | Registar bebidas e ver a estimativa |
| **Perfil** | Os teus dados, histórico e privacidade |

---

## 4. Mapa: encontrar um spot

![Mapa](img/manual/03-mapa.png)

- Cada **marcador** é um spot. Toca num para abrir a [ficha do spot](#5-ficha-do-spot).
- O **ponto azul** é a tua posição (só aparece se a localização estiver ligada).
- O botão **mira** (em baixo, à direita) centra o mapa em ti.

### Procurar e filtrar

1. Escreve na barra **Procurar spot ou zona...** — por exemplo "Musicbox" ou "Bairro Alto".
2. Toca no botão de **filtros** (ao lado da pesquisa) para abrir o painel **Filtros**:
   - **TIPO:** Bar, Discoteca, Rooftop, Bar de cocktails, Tasca, Música ao vivo;
   - **ZONA:** Cais do Sodré, Bairro Alto, Príncipe Real…;
   - **PREÇO:** € a €€€€;
   - **CLASSIFICAÇÃO:** ★ 3+, ★ 4+ ou ★ 4.5+.
3. Podes escolher várias opções em cada grupo (ex.: Bar **e** Rooftop). Toca em **Ver N spots** para aplicar, ou em **Limpar** para tirar todos os filtros.

Quando há filtros ativos, o botão dos filtros mostra uma bolinha rosa.

![Filtros](img/manual/04-filtros.png)

### Em alta agora 🔥

O botão com a **chama** (por cima do botão da mira) mostra quantos spots têm gente neste momento. Toca nele para ver a lista **Em alta agora**, do spot com mais pessoas com check-in para o que tem menos. Toca num spot da lista para abrir a ficha.

![Em alta agora](img/manual/05-em-alta.png)

---

## 5. Ficha do spot

![Ficha do spot](img/manual/06-ficha-spot.png)

A ficha mostra:
- a foto, o nome, o tipo, a morada, o preço (€ a €€€€) e a **hora de fecho** ("Até 02:00");
- a **classificação média**, o número de avaliações e quantas pessoas estão lá agora com check-in ("● 2 aqui");
- **AVALIAÇÃO POR CRITÉRIO:** Ambiente, Música, Preço e Serviço, de 1 a 5;
- **MAIS BEM AVALIADOS:** as bebidas da carta com melhor nota;
- o botão **Check-in por GPS** (ou **Avaliar**, se já tiveres check-in);
- o botão do **chat**, ao lado. O chat ainda não está disponível nesta versão: ao tocar aparece "O chat chega em breve".

Toca na seta no canto superior esquerdo para voltar ao mapa.

---

## 6. Fazer check-in

O check-in diz à app que estás no spot. Fica ativo durante **4 horas** e dá acesso a avaliar o spot e as bebidas.

![Check-in](img/manual/07-checkin.png)

### Por código QR (recomendado)

1. Abre o separador **Check-in**.
2. Aponta a câmara para o **código QR que está no balcão** do spot.
3. A app confirma o check-in. A mensagem desaparece sozinha ao fim de 10 segundos (ou quando mudas de separador).

### Por GPS

1. No separador **Check-in**, toca em **Sem QR? Check-in por GPS**.
2. Aparece a lista **Spots perto de ti**, com os 5 mais próximos e a distância a cada um (a verde os que estão a menos de 100 m).
3. Toca no spot onde estás.

Só é aceite se estiveres **a menos de 100 m** do spot e o GPS tiver boa precisão. Se a localização estiver desligada no Perfil, a app avisa e sugere o QR.

![Spots perto de ti](img/manual/08-gps.png)

Também podes fazer check-in por GPS a partir da ficha do spot, com o botão **Check-in por GPS**. Enquanto o pedido está a correr, o botão mostra "A fazer check-in..." e não aceita mais toques.

---

## 7. Avaliar um spot

Só pode avaliar quem lá esteve: precisas de um **check-in ativo** nesse spot.

1. Abre a ficha do spot e toca em **Avaliar**.
2. Dá uma nota de 1 a 5 estrelas a **Ambiente**, **Música**, **Preço** e **Serviço**.
3. Se quiseres, escreve um **Comentário (opcional)**.
4. Toca em **Publicar**. Aparece "Avaliação publicada".

Só podes avaliar uma vez por visita; depois o botão passa a **Já avaliaste**.

![Avaliar spot](img/manual/09-avaliar-spot.png)

---

## 8. A minha noite

Aqui registas o que bebes e vês uma **estimativa** da taxa de álcool no sangue.

> Para veres a estimativa, indica primeiro o **peso** e o **sexo** no [Perfil](#10-perfil).

![A minha noite](img/manual/10-minha-noite.png)

### Registar uma bebida

1. Em **ADICIONAR BEBIDA**, toca na categoria: **Cerveja**, **Vinho**, **Cocktail** ou **Água**.
2. Abre-se um balão com as fotos das bebidas dessa categoria. Toca na que bebeste.

A noite começa sozinha na primeira bebida. Termina sozinha 6 horas depois da última bebida.

![Escolher a bebida, com o aviso e o botão de transporte por baixo](img/manual/11-escolher-bebida.png)

### O que o ecrã mostra

- **Taxa estimada agora**, em g/L (fica laranja a partir de 0,5 g/L).
- **Abaixo de 0,5 g/L às ≈ HH:MM** — a hora a que a estimativa desce abaixo do limite legal. *Não indica condução segura.*
- O **gráfico** da taxa ao longo da noite.

### Acima de 0,5 g/L

Aparece o aviso **"Não conduzas esta noite."** e o botão **Pedir transporte para casa**, que abre a app da Uber com a tua localização atual como ponto de partida.

O aviso e o botão aparecem na imagem da secção [Registar uma bebida](#registar-uma-bebida), por baixo do balão.

---

## 9. Avaliar uma bebida

Se registares uma bebida que está **na carta do spot onde tens check-in**, abre-se logo um painel:

1. "Estás no *spot* — Avalia: *bebida*".
2. Escolhe de 1 a 5 estrelas e, se quiseres, escreve um comentário.
3. Toca em **Avaliar** (ou em **Agora não** para saltar).

Cada bebida só pode ser avaliada uma vez por visita. As melhores aparecem em **MAIS BEM AVALIADOS** na ficha do spot.

![Avaliar bebida](img/manual/13-avaliar-bebida.png)

---

## 10. Perfil

![Perfil](img/manual/14-perfil.png)

- **Editar** (no cabeçalho): muda o teu **email**.
- **Peso e Sexo (Opcionais):** toca em **Adicionar** (ou nos valores) para os indicar. São usados apenas para a estimativa de alcoolemia e nunca aparecem a outras pessoas.
- **AS TUAS NOITES:**
  - **Histórico de noites** — cada noite com a data, a hora de início e de fim e o número de bebidas;
  - **Spots visitados** — os spots onde fizeste check-in, quantas vezes e quando foi a última.
- **Terminar sessão:** sai da conta neste telemóvel.

![Histórico de noites](img/manual/15-historico.png) ![Spots visitados](img/manual/17-spots-visitados.png)

---

## 11. Privacidade e os teus dados

Na secção **PRIVACIDADE E DADOS** do Perfil:

- **Permitir localização** — liga ou desliga o uso do GPS pela app. A escolha fica guardada. Desligada, o mapa não mostra a tua posição e o check-in só funciona por QR.
- **Exportar os meus dados** — mostra todos os teus dados (conta, check-ins, avaliações, noites) e deixa copiá-los com **Copiar**.
- **Eliminar conta** — apaga a conta e **todos** os teus dados (check-ins, avaliações, noites). Pede confirmação e **não pode ser desfeito**.

Os teus dados de consumo são privados: só tu os vês.

![Privacidade](img/manual/16-privacidade.png) ![Exportar os meus dados](img/manual/18-exportar.png)

---

## 12. Problemas frequentes

| Problema | O que fazer |
|---|---|
| "É necessário ter pelo menos 18 anos." | A app é só para maiores de idade. |
| Não vejo a minha posição no mapa | Liga **Permitir localização** no Perfil e dá permissão de localização à app nas definições do telemóvel. |
| "Só dá para fazer check-in a menos de 100 m." | Aproxima-te do spot ou usa o código QR do balcão. |
| O check-in por GPS diz que a precisão é insuficiente | Vai para um sítio mais aberto e tenta de novo, ou usa o QR. |
| "Indica o peso e o sexo no perfil para veres a estimativa." | Preenche-os em **Perfil → Peso e Sexo**. |
| Não consigo avaliar o spot | Precisas de check-in ativo nesse spot (dura 4 h). |
| O painel para avaliar a bebida não abriu | Só abre se a bebida estiver na carta do spot onde tens check-in, e se ainda não a avaliaste nessa visita. |
| A app demora a carregar da primeira vez | O servidor pode estar a "acordar"; espera alguns segundos. |
