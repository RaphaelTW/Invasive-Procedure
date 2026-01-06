# 🧬 Invasive Procedure
![Invasive Procedure](img/capa_do_jogo.png)

<p align="center">
  <img src="https://img.shields.io/badge/Status-Em%20Desenvolvimento-purple" />
  <img src="https://img.shields.io/badge/Engine-LÖVE2D-blue" />
  <img src="https://img.shields.io/badge/Linguagem-Lua-2c2c2c" />
  <img src="https://img.shields.io/badge/Gênero-Metroidvania%20%2B%20Soulslike-red" />
</p>

<p align="center">
  <b>Um Metroidvania sombrio e emocional, inspirado em Blasphemous e Souls-like</b>
</p>

---

## 🩸 Sobre o Jogo

**Invasive Procedure** é um jogo **2D em plataforma com câmera lateral**, que mistura exploração estilo **Metroidvania** com combate punitivo inspirado em **Souls-like**.

A história acompanha um **humano que se reduz de tamanho** para entrar no organismo de sua esposa, que está em **estado terminal**, com um único objetivo:

> **Destruir as células cancerígenas antes que seja tarde demais.**

Porém, dentro do corpo, nem tudo é simples.

* 🧬 As **células boas** reconhecem o protagonista como uma ameaça invasora
* 🦠 **Vírus e bactérias** (benéficos e nocivos) reagem de formas imprevisíveis
* ⚠️ O ambiente orgânico é hostil, vivo e em constante mutação

O **boss final** representa o **núcleo da doença**, uma entidade que não apenas resiste, mas se adapta.

---

## ⚔️ Gameplay

🎮 **Combate preciso e estratégico**

* Ataques corpo a corpo
* Defesa e agachamento
* Invencibilidade temporária após dano

🧠 **IA inimiga dinâmica**

* Inimigos patrulham, atacam à distância e pulam para alcançar o jogador
* Diferentes comportamentos simulando organismos vivos

❤️ **Sistema de vida estilo Souls**

* Barra de vida baseada em corações
* Erros são punidos, mas aprendizado é recompensado

🗺️ **Exploração Metroidvania** *(em expansão)*

* Plataformas interconectadas
* Ambientes orgânicos únicos

---

## 🕹️ Controles

| Tecla    | Ação                  |
| -------- | --------------------- |
| ← / A    | Mover para esquerda   |
| → / D    | Mover para direita    |
| Z        | Pular                 |
| X        | Atacar                |
| ↓ / S    | Agachar               |
| C / CTRL | Defender              |
| R        | Reiniciar (Game Over) |

---

## 🧪 Tecnologias Utilizadas

* 🐍 **Lua** (última versão)
* ❤️ **LÖVE2D** (engine principal)
* 🧠 Estrutura própria de física, colisão e IA

> O projeto é totalmente autoral e escrito do zero, sem frameworks externos no momento.

---

## 🧩 Estrutura do Código (Exemplo)

O jogo utiliza uma arquitetura simples e clara:

* Sistema de estados (`title`, `playing`, `gameover`)
* Física manual (gravidade, colisão, clamp)
* IA de inimigos com patrulha, salto e ataque à distância
* Sistema de ataque com hitbox dinâmica

📌 *Exemplo retirado do `main.lua`:*

```lua
-- Sistema de ataque do jogador
if k=="x" and player.attackCD<=0 then
    player.attacking=true
    player.attackT=0.25
    player.attackCD=0.4
    player.attackHit=false
end
```

---

## 🚧 Status do Projeto

🚧 **Em desenvolvimento ativo**

Funcionalidades planejadas:

* [ ] Mapas interconectados
* [ ] Bosses orgânicos únicos
* [ ] Trilha sonora atmosférica
* [ ] História contada pelo ambiente
* [ ] Animações e sprites finais

---

## 📦 Como Executar

1. Instale o **LÖVE2D**
2. Clone o repositório:

```bash
git clone https://github.com/RaphaelTW/Invasive-Procedure.git
```

3. Execute o projeto com o LÖVE2D:

```bash
love .
```

---

## 👨‍💻 Créditos

**Desenvolvido por**

* [RaphaelTW](https://github.com/RaphaelTW)
* [MatheusDAGL](https://github.com/MatheusDAGL)

---

## 🧠 Filosofia do Jogo

> *"Nem toda ameaça é maligna. Às vezes, o corpo apenas tenta sobreviver."*

**Invasive Procedure** é sobre sacrifício, invasão, amor e consequências.

---

⭐ Se gostou do projeto, considere deixar uma **estrela no repositório**:
👉 [https://github.com/RaphaelTW/Invasive-Procedure](https://github.com/RaphaelTW/Invasive-Procedure)
