# IA Além do Hype

> **Construir, integrar, escalar — Engenharia de Software na era da IA**

Workshop prático para estudantes de Engenharia de Software, Ciência da Computação e Análise e Desenvolvimento de Sistemas que querem usar IA em projetos reais — sem hype, sem teoria vazia.

---

## Sobre o Workshop

**Duração:** 3 horas  
**Instrutor:** Thiago Patrick — Fundador da TGB (Tech Growth Business)  
**Contato:** [@tpr.ia](https://instagram.com/tpr.ia) · [TGB no LinkedIn](https://linkedin.com/company/tgb)

Há mais de dois anos, Thiago projeta agentes de IA e softwares em produção em empresas reais. Este workshop compartilha o que funciona no mundo real — ferramentas, arquiteturas e decisões de engenharia que já estão rodando em produção.

---

## O que você vai aprender

- Usar IA no seu fluxo de desenvolvimento (Claude Code, skills, pipelines)
- Preparar aplicações para receber IA (arquitetura, MCPs, tools)
- Conhecer agentes em produção em empresas reais
- Levar materiais, prompts e ferramentas prontas para usar imediatamente

---

## Agenda

| Bloco | Tema |
|-------|------|
| 1 | **Fundamentos** — O que mudou e o que é real |
| 2 | **Desenvolver COM IA** — Claude Code, skills e pipeline |
| 3 | **Desenvolver PARA IA** — Agentes embarcados, MCPs e tools |
| 4 | **Mão na massa** — Prática com materiais prontos |
| 5 | **Fechamento** — Perguntas e próximos passos |

---

## Para quem é

**Perfil ideal:**
- Estudantes de Engenharia de Software, Ciência da Computação ou ADS
- Conhecimento básico de lógica de programação
- Noções de APIs e HTTP

**Não precisa de:**
- Conhecimento prévio de Machine Learning ou IA
- Experiência com frameworks de Deep Learning

---

## Clone este Repositório

### 1. Instale o Git

**Windows:** baixe e instale em [git-scm.com/download/win](https://git-scm.com/download/win)

**macOS:**
```bash
brew install git
```

**Linux (Ubuntu/Debian):**
```bash
sudo apt update && sudo apt install -y git
```

### 2. Clone o repositório

```bash
git clone https://github.com/ThiagoPatrickR/Workshop-IA-ALEM-DO-HYPE.git
cd Workshop-IA-ALEM-DO-HYPE
```

---

## Ferramentas e Recursos

### Reversa — Integre IA em projetos existentes

Biblioteca para adicionar agentes de IA em projetos já em produção.

```bash
npx reversa install
```

Repositório: [github.com/sandeco/reversa](https://github.com/sandeco/reversa)

---

### Skills para Agentes

**aitmpl.com** — Catálogo com 100+ skills curadas para Claude Code

```bash
npx claude-code-templates@latest --skill development/senior-backend,creative-design/ui-ux-pro-max,creative-design/frontend-design
```

Site: [aitmpl.com/skills](https://www.aitmpl.com/skills/)

---

**Antigravity Awesome Skills** — 883+ skills para Claude, Codex, Gemini e Antigravity

```bash
# Instalação global
npx antigravity-awesome-skills --claude
npx antigravity-awesome-skills --codex
npx antigravity-awesome-skills --gemini
npx antigravity-awesome-skills --antigravity

# Instalação no projeto atual
npx antigravity-awesome-skills --path .claude/skills
```

---

**Ralph** — Loop autônomo + skills para PRD e desenvolvimento por etapas

Repositório: [github.com/snarktank/ralph](https://github.com/snarktank/ralph)

---

### Utilitários

**Site Downloader** — Baixe sites de referência para análise e inspiração  
[sd.asimov.academy](https://sd.asimov.academy/)

---

## Setup Rápido (Linux)

Salve como `setup-ia.sh`, dê permissão e execute:

```bash
chmod +x setup-ia.sh && ./setup-ia.sh
```

```bash
#!/bin/bash
echo "Iniciando o Setup Rápido do Ecossistema de IA..."

# 1. Dependências de sistema
sudo apt update && sudo apt install -y jq

# 2. Antigravity Awesome Skills (883+ Skills)
echo "Instalando Awesome Skills..."
npx antigravity-awesome-skills --claude
npx antigravity-awesome-skills --codex
npx antigravity-awesome-skills --gemini
npx antigravity-awesome-skills --antigravity

# Instalação local no projeto
npx antigravity-awesome-skills --path .claude/skills
npx antigravity-awesome-skills --path .codex/skills
npx antigravity-awesome-skills --path .gemini/skills
npx antigravity-awesome-skills --path .agent/skills

# 3. UI UX Pro Max
echo "Instalando UI UX Pro Max..."
npm install -g uipro-cli
uipro init --ai claude
uipro init --ai codex
uipro init --ai gemini
uipro init --ai antigravity

# 4. Ralph (Loop Autônomo e Skills)
echo "Instalando Ralph..."
rm -rf /tmp/ralph
git clone https://github.com/snarktank/ralph.git /tmp/ralph

for dest in .claude/skills .codex/skills .gemini/skills .agent/skills; do
    mkdir -p "$dest"
    cp -r /tmp/ralph/skills/prd "$dest/"
    cp -r /tmp/ralph/skills/ralph "$dest/"
done

mkdir -p scripts/ralph
cp /tmp/ralph/ralph.sh scripts/ralph/
cp /tmp/ralph/CLAUDE.md scripts/ralph/CLAUDE.md
cp /tmp/ralph/CLAUDE.md scripts/ralph/CODEX.md
cp /tmp/ralph/CLAUDE.md scripts/ralph/GEMINI.md
cp /tmp/ralph/CLAUDE.md scripts/ralph/ANTIGRAVITY.md
chmod +x scripts/ralph/ralph.sh

rm -rf /tmp/ralph
echo "Setup concluído com sucesso!"
```

> **Nota:** comandos globais (sem `--path`) valem para todos os projetos. Comandos com `--path` instalam dentro do projeto atual — execute no diretório raiz do projeto.

---

## Prompts Prontos

### Prompt 1 — Landing Page (Design Livre)

Sem referência de design system — deixa o agente criar com instruções gerais de design moderno.

```
Crie uma landing page moderna e responsiva em HTML + Tailwind CSS para
divulgar um workshop chamado "IA Além do Hype".

CONTEXTO DO WORKSHOP:
- Nome: IA Além do Hype
- Subtítulo: Construir, integrar, escalar — Engenharia de Software na era da IA
- Duração: 3 horas
- Público: Estudantes de Engenharia de Software, Ciência da Computação,
  Análise e Desenvolvimento de Sistemas
- Instrutor: Thiago Patrick — Fundador da TGB (Tech Growth Business),
  empresa especializada em implementação de IA. Há mais de dois anos
  projeta agentes de IA e softwares em produção em empresas reais
- Contato: @tpr.ia (Instagram) / TGB (LinkedIn)

CONTEÚDO QUE A PÁGINA PRECISA TER:

1. HERO (topo)
   - Título: IA Além do Hype
   - Subtítulo impactante
   - Botão CTA principal: "Inscrever-se" (link placeholder #inscricao)
   - Texto de apoio sobre o que é o workshop (1-2 frases)

2. PROMESSA — O que você vai aprender
   Quatro cards:
   - Usar IA no seu fluxo de desenvolvimento
   - Preparar aplicações para receber IA
   - Conhecer agentes em produção em empresas reais
   - Levar materiais, prompts e ferramentas prontas

3. AGENDA — Os blocos do workshop
   - Bloco 1: Fundamentos — O que mudou e o que é real
   - Bloco 2: Desenvolver COM IA — Claude Code, skills e pipeline
   - Bloco 3: Desenvolver PARA IA — Agentes embarcados, MCPs e tools
   - Bloco 4: Mão na massa — Prática com materiais prontos
   - Bloco 5: Fechamento e perguntas

4. INSTRUTOR
   - Foto (use placeholder)
   - Nome: Thiago Patrick
   - Cargo: Fundador da TGB
   - Bio curta (4-5 linhas)
   - Projetos: CRM omnichannel com IA, Agentes SDR para qualificação
     de leads via WhatsApp, Assistentes de agendamento para clínicas,
     Arquiteturas multi-agente em produção

5. PARA QUEM É — Pré-requisitos
   - Estudantes de Engenharia de Software e áreas correlatas
   - Conhecimento básico de lógica de programação
   - Noções de APIs e HTTP
   - NÃO precisa: conhecimento prévio de Machine Learning

6. CTA FINAL
   - Reforço do botão de inscrição
   - Datas/local (use placeholder)
   - Contato

7. FOOTER
   - Logo TGB
   - Redes sociais
   - Direitos reservados

REQUISITOS TÉCNICOS:
- HTML5 semântico (header, main, section, footer)
- Tailwind CSS via CDN
- Mobile-first responsivo
- Animações sutis ao scroll (use intersection observer simples)
- Tema escuro moderno com um acento de cor
- Tipografia: combinar uma serifa para títulos com sans-serif para corpo
- Sem dependências externas além do Tailwind
- Acessibilidade: aria-labels, contraste adequado, hierarquia de headings

REQUISITOS DE DESIGN:
- Visual sóbrio e técnico — público é de engenheiros
- Evitar clichês de IA (verde neon, gradientes coloridos, ícones de robô)
- Hierarquia tipográfica clara
- Espaçamento generoso
- Sensação de "livro técnico bem editorado" mais que "produto de startup"

Entregue um único arquivo HTML completo, pronto para abrir no navegador.
```

---

### Prompt 2 — Landing Page (Com Design System)

Use quando quiser controle total sobre a aparência — referencie o arquivo de Design System do repositório no lugar indicado.

> **Como usar:** substitua `[COLE O CONTEÚDO DO DESIGN SYSTEM AQUI]` pelo conteúdo extraído do arquivo `Design System/prompt/Extract HTML Design System.pdf`.

```
Crie uma landing page em HTML + Tailwind CSS para o workshop "IA Além do Hype"
seguindo rigorosamente o Design System abaixo.

DESIGN SYSTEM:
[COLE O CONTEÚDO DO DESIGN SYSTEM AQUI]

CONTEXTO DO WORKSHOP:
[mesmo conteúdo do Prompt 1 acima]

Entregue um único arquivo HTML completo, pronto para abrir no navegador,
respeitando todas as tokens, componentes e padrões definidos no Design System.
```

---

## Licença

Material do workshop **IA Além do Hype** — TGB · Tech Growth Business  
© Thiago Patrick · Todos os direitos reservados
