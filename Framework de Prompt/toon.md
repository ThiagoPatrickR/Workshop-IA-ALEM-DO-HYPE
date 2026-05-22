# TOON: guia técnico completo do formato que reduz tokens para LLMs

**TOON (Token-Oriented Object Notation) é um formato de serialização de dados que codifica o modelo de dados JSON com até 60% menos tokens, alcançando 73.9% de acurácia em benchmarks contra 69.7% do JSON.** Criado por Johann Schopplich sob licença MIT, o formato combina a estrutura de indentação do YAML com o layout tabular do CSV, declarando campos uma única vez e representando registros como linhas compactas. A especificação está na versão 3.0 (Working Draft, 2025-11-24), com implementações oficiais em TypeScript, Python, Go, Rust, .NET, Java, Dart, Julia e Swift, além de mais de 15 implementações comunitárias. Este documento cobre a especificação técnica completa, validação estrutural, engenharia de prompts, comparações detalhadas com JSON e casos de uso educacionais com exemplos concretos.

---

## 1. Fundamentos: por que TOON existe e como funciona

LLMs são sistemas baseados em tokens. Cada símbolo — aspas, chaves, colchetes, dois-pontos repetidos — consome tokens que custam dinheiro e ocupam janela de contexto. JSON foi projetado em 2001 para comunicação Ajax entre navegadores e servidores, **14 anos antes do GPT-1**. Para um array de 100 objetos uniformes, JSON repete o nome de cada campo 100 vezes. TOON declara os campos uma vez no cabeçalho e lista apenas os valores.

O princípio central é simples: **campos declarados uma vez, dados como linhas**. Considere este exemplo canônico:

**JSON (verboso):**
```json
{
  "hikes": [
    {"id": 1, "name": "Blue Lake Trail", "distanceKm": 7.5, "companion": "ana", "wasSunny": true},
    {"id": 2, "name": "Ridge Overlook", "distanceKm": 9.2, "companion": "luis", "wasSunny": false},
    {"id": 3, "name": "Wildflower Loop", "distanceKm": 5.1, "companion": "sam", "wasSunny": true}
  ]
}
```

**TOON (compacto):**
```
hikes[3]{id,name,distanceKm,companion,wasSunny}:
  1,Blue Lake Trail,7.5,ana,true
  2,Ridge Overlook,9.2,luis,false
  3,Wildflower Loop,5.1,sam,true
```

O cabeçalho `hikes[3]{id,name,distanceKm,companion,wasSunny}:` declara: um array de **3 elementos** com **5 campos nomeados**, usando vírgula como delimitador. Cada linha subsequente contém apenas valores na mesma ordem dos campos. Não há aspas, chaves, colchetes ou repetição de nomes de campo.

### Modelo de dados

TOON codifica exatamente o mesmo modelo de dados do JSON: objetos, arrays e primitivos (strings, números, booleanos, null). A conversão é **determinística e lossless** — ida e volta perfeita. Extensão de arquivo: `.toon`. Media type: `text/toon` (provisório). Codificação: sempre UTF-8 com terminação de linha LF.

### Eficiência comprovada por benchmarks

O benchmark oficial testou **209 perguntas × 6 formatos × 4 modelos = 5.016 chamadas LLM**:

| Formato | Acurácia | Tokens médios | Eficiência (acc%/1K tok) |
|---------|----------|---------------|--------------------------|
| **TOON** | **73.9%** | **2.744** | **26.9** |
| JSON compact | 70.7% | 3.081 | 22.9 |
| YAML | 69.0% | 3.719 | 18.6 |
| JSON | 69.7% | 4.545 | 15.3 |
| XML | 67.1% | 5.167 | 13.0 |

TOON não apenas usa menos tokens — ele **melhora a acurácia**. Os guardrails explícitos `[N]` e `{fields}` ajudam modelos a rastrear estrutura. No GPT-5 Nano, TOON alcançou **90.9% de acurácia** com 46% menos tokens.

---

## 2. Especificação técnica completa da sintaxe

### Objetos simples

Objetos usam sintaxe `key: value`, uma propriedade por linha:

```
id: 123
name: Ada Lovelace
active: true
```

**Objetos aninhados** usam indentação (padrão: 2 espaços por nível):

```
user:
  id: 123
  name: Ada
  profile:
    age: 30
    city: Bengaluru
```

**Objeto vazio** na raiz gera um documento vazio (sem linhas). Objeto vazio aninhado é apenas `key:` sem filhos.

### Arrays primitivos (inline)

Arrays de valores primitivos são declarados inline com contagem explícita:

```
tags[3]: admin,ops,dev
scores[5]: 98,87,92,85,90
flags[2]: true,false
```

A sintaxe `tags[3]` declara um array de exatamente 3 elementos. O decoder verifica essa contagem em modo strict.

### Arrays tabulares (uniform objects)

Quando **todos** os objetos em um array possuem chaves idênticas e valores exclusivamente primitivos, TOON colapsa em formato tabular:

```
items[2]{sku,qty,price}:
  A1,2,9.99
  B2,1,14.5
```

O cabeçalho `items[2]{sku,qty,price}:` define: 2 objetos, com campos sku, qty e price (nessa ordem). Cada linha é um registro. Este é o mecanismo que produz as maiores economias de tokens.

**Requisitos para formato tabular:**
1. Todos os elementos são objetos
2. Compartilham conjunto idêntico de chaves
3. Ordem das chaves é estável
4. Todos os valores são primitivos (sem arrays/objetos aninhados)

Se qualquer requisito falhar, TOON usa o formato de lista (fallback).

### Arrays mistos (list format)

Arrays com elementos heterogêneos usam marcadores de hífen:

```
items[3]:
  - 1
  - a: 1
  - text
```

**Objetos como itens de lista:**

```
items[2]:
  - id: 1
    name: First
  - id: 2
    name: Second
    extra: true
```

**Quando o primeiro campo de um item-objeto é um array tabular**, o cabeçalho tabular aparece na linha do hífen, com linhas de dados indentadas +2 níveis:

```
items[1]:
  - users[2]{id,name}:
      1,Ada
      2,Bob
    status: active
```

### Arrays de arrays

```
pairs[2]:
  - [2]: 1,2
  - [2]: 3,4
```

### Arrays na raiz

```
[3]: x,y,z

[2]{id,name}:
  1,Alice
  2,Bob
```

### Array vazio

```
items[0]:
```

### Três delimitadores suportados

TOON suporta vírgula (padrão), tab e pipe. O delimitador é declarado no cabeçalho do array e tem escopo local.

**Vírgula (padrão — sem declaração explícita):**
```
items[2]{sku,name,qty,price}:
  A1,Widget,2,9.99
  B2,Gadget,1,14.5
```

**Tab (declarado com \t no cabeçalho):**
```
items[2	]{sku	name	qty	price}:
  A1	Widget	2	9.99
  B2	Gadget	1	14.5
```

**Pipe (declarado com | no cabeçalho):**
```
items[2|]{sku|name|qty|price}:
  A1|Widget|2|9.99
  B2|Gadget|1|14.5
```

Tab é recomendado para eficiência extra de tokens — tabs são caracteres únicos que raramente aparecem em texto natural.

### Regras de quoting

Strings são unquoted por padrão para maximizar eficiência. **Uma string DEVE ser quoted se:**

- É vazia (`""`)
- Tem espaço no início ou final
- Igual a `true`, `false` ou `null` (case-sensitive)
- Parece número: `"42"`, `"-3.14"`, `"1e-6"`, `"05"`
- Contém caracteres especiais: `:`, `"`, `\`, `[`, `]`, `{`, `}`, newline, tab, CR
- Contém o delimitador ativo
- Igual a `"-"` ou começa com `"-"` seguido de qualquer caractere

Caso contrário, strings podem ser unquoted. Unicode, emoji e espaços internos são seguros:

```
message: Hello 世界 👋
note: Isto tem espaços internos
```

### Exemplos de quoting para casos especiais

```
version: "123"           # string que parece número
enabled: "true"          # string que parece booleano
note: "hello, world"     # string com delimitador ativo (vírgula)
message: " padded "      # espaços no início/final
name: ""                 # string vazia
```

### Sequências de escape (apenas 5 válidas)

| Caractere | Escape |
|-----------|--------|
| Backslash (`\`) | `\\` |
| Aspas duplas (`"`) | `\"` |
| Newline (U+000A) | `\n` |
| Carriage return (U+000D) | `\r` |
| Tab (U+0009) | `\t` |

**Qualquer outro escape** (como `\x`, `\u`) é inválido e causa erro em modo strict.

### Conversões de tipo

| Input | Output TOON |
|-------|-------------|
| Número finito | Decimal canônico (sem expoente, sem zeros trailing): `1e6` → `1000000` |
| `NaN`, `Infinity`, `-Infinity` | `null` |
| `-0` | `0` |
| BigInt (safe range) | Número |
| BigInt (fora do range) | String quoted: `"9007199254740993"` |
| Date | String ISO quoted: `"2025-01-01T00:00:00.000Z"` |
| `undefined`, `function`, `symbol` | `null` |

### Key folding (opcional)

Cadeias de objetos com chave única podem ser colapsadas em caminhos pontilhados:

```
# Sem folding:
data:
  metadata:
    items[2]: a,b

# Com folding (keyFolding: 'safe'):
data.metadata.items[2]: a,b
```

O decoder restaura a estrutura aninhada com `expandPaths: 'safe'`. Path expansion é desativada por padrão.

---

## 3. Validação estrutural com guardrails `[N]` e `{fields}`

### Como `[N]` detecta arrays truncados

O mecanismo mais poderoso do TOON para integridade é simples: **o cabeçalho declara quantos elementos existem, e o decoder verifica**. Se um LLM gerar 47 linhas mas o cabeçalho declarar `[50]`, o strict mode lança erro imediatamente.

```typescript
import { decode } from '@toon-format/toon'

try {
  const data = decode(modelOutput, { strict: true })
  // ✓ Dados válidos — contagens conferem
} catch (error) {
  // ✗ Output malformado: contagem incompatível, escape inválido, etc.
  console.error('Validação falhou:', error.message)
}
```

### Como `{fields}` detecta campos faltando ou extras

O header `{id,name,role}` define exatamente 3 colunas. Se uma linha de dados tiver 2 ou 4 valores, o decoder detecta **width mismatch**. Se campos forem reordenados, o decoder mantém a semântica correta (valores são posicionais, não nomeados por linha).

### Resultados do benchmark de validação

O benchmark oficial testou 5 datasets de validação estrutural com dados corrompidos intencionalmente:

| Cenário | TOON | JSON compact | CSV | XML |
|---------|------|--------------|-----|-----|
| Dataset válido (controle) | **100%** | 100% | 25% | 0% |
| Array truncado (3 linhas removidas) | 0%* | — | 100% | 100% |
| Linhas extras além do declarado | **75%** | — | 100% | 100% |
| Width mismatch (campo salary ausente) | **100%** | 75% | 75% | — |
| Campos obrigatórios faltando | **75%** | 0% | 100% | 100% |

*O score de 0% no array truncado é **intencional e desejável** — significa que TOON **detectou corretamente** a truncação e reportou erro, enquanto outros formatos aceitaram dados incompletos silenciosamente.

### Implementação de validação via decode/try-catch

**TypeScript:**
```typescript
import { decode } from '@toon-format/toon'

// Validar output de LLM
function validateToonOutput(modelOutput: string): boolean {
  try {
    const data = decode(modelOutput, { strict: true })
    return true  // Estruturalmente válido
  } catch (error) {
    console.error('TOON inválido:', error.message)
    return false  // Truncado, malformado, etc.
  }
}
```

**Python:**
```python
from toon import decode

def validate_toon_output(model_output: str) -> bool:
    try:
        data = decode(model_output)  # strict=True por padrão
        return True
    except Exception as e:
        print(f"TOON inválido: {e}")
        return False
```

**Integração com Pydantic (via toonify):**
```python
from pydantic import BaseModel
from toon import decode_to_pydantic

class User(BaseModel):
    id: int
    name: str
    email: str

# Decodifica TOON e valida contra schema Pydantic
users = decode_to_pydantic(toon_string, User)
# Erro se tipos não conferem ou campos estão faltando
```

### Checklist de validação do decoder (spec §13.3)

O modo strict verifica: conformidade estrutural (headers, indentação, marcadores de lista), invariantes de whitespace, consistência de delimitador, contagens de array `[N]` correspondendo ao real, todas as regras de modo strict do §14.

---

## 4. Engenharia de prompts com TOON: templates e exemplos completos

### O princípio "show, don't describe"

A documentação oficial é enfática: **não explique a sintaxe TOON em detalhes — apenas mostre um exemplo.** Modelos aprendem o padrão a partir do contexto. Um bloco de código com 2-5 linhas é mais efetivo que parágrafos de explicação. A estrutura é autodocumentada — modelos a interpretam naturalmente assim que veem o padrão.

### Template 1: TOON como input (leitura de dados)

```
Data is in TOON format (2-space indent, arrays show length and fields).

```toon
users[3]{id,name,role,lastLogin}:
  1,Alice,admin,2025-01-15T10:30:00Z
  2,Bob,user,2025-01-14T15:22:00Z
  3,Charlie,user,2025-01-13T09:45:00Z
```

Task: Summarize the user roles and their last activity.
```

A indentação e headers são suficientes — modelos tratam TOON como YAML ou CSV familiar. Os comprimentos explícitos `[N]` e headers `{fields}` ajudam o modelo a rastrear estrutura, especialmente em tabelas grandes.

### Template 2: pedindo ao LLM que gere TOON (output estruturado)

```
Data is in TOON format (2-space indent, arrays show length and fields).

```toon
users[3]{id,name,role,lastLogin}:
  1,Alice,admin,2025-01-15T10:30:00Z
  2,Bob,user,2025-01-14T15:22:00Z
  3,Charlie,user,2025-01-13T09:45:00Z
```

Task: Return only users with role "user" as TOON. Use the same header format. 
Set [N] to match the row count. Output only the code block.
```

**Output esperado (modelo ajusta `[N]` para 2):**
```toon
users[2]{id,name,role,lastLogin}:
  2,Bob,user,2025-01-14T15:22:00Z
  3,Charlie,user,2025-01-13T09:45:00Z
```

### Template 3: dados tab-separated com validação (workflow completo)

```
System logs in TOON format (tab-separated):

```toon
events[4	]{id	level	message	timestamp}:
  1	error	Connection timeout	2025-01-15T10:00:00Z
  2	warn	Slow query	2025-01-15T10:05:00Z
  3	info	User login	2025-01-15T10:10:00Z
  4	error	Database error	2025-01-15T10:15:00Z
```

Task: Return only error-level events as TOON. Use the same format.
```

**Validação do response:**
```typescript
import { decode } from '@toon-format/toon'

const modelResponse = `events[2\t]{id\tlevel\tmessage\ttimestamp}:
  1\terror\tConnection timeout\t2025-01-15T10:00:00Z
  4\terror\tDatabase error\t2025-01-15T10:15:00Z`

const filtered = decode(modelResponse, { strict: true })
// ✓ Validado — modelo filtrou corretamente e ajustou [N] para 2
```

### Template 4: few-shot com classificação de sentimento

```
task: "Classify customer sentiment from support tickets"

examples[3]{ticket_text,sentiment,confidence}:
  "Your product is amazing! Solved our problem perfectly.",positive,0.95
  "The interface is confusing and slow. Very frustrated.",negative,0.88
  "It works okay, but could use some improvements.",neutral,0.72

# Now classify this ticket:
new_ticket: "Been using your service for 6 months. Generally satisfied but recent updates broke some features."
```

### Template 5: análise chain-of-thought com dados TOON

```
sales_data[4]{month,revenue,new_customers,churn}:
  Jan,45000,120,15
  Feb,52000,145,18
  Mar,48000,110,22
  Apr,61000,180,12

task: |
  Analyze the sales trend and explain:
  1. Which months show positive momentum?
  2. What's the relationship between new customers and revenue?
  3. Should we be concerned about the March churn spike?
  Think step-by-step and show your reasoning.
```

### Template 6: RAG com contexto recuperado em TOON

```
user_query: "How do I reset my password?"

relevant_docs[3]{doc_id,title,content_snippet,relevance_score}:
  D1,Password Reset Guide,"Navigate to Settings > Security > Reset Password...",0.94
  D2,Account Security FAQ,"For password issues contact support@...",0.78
  D3,Login Troubleshooting,"If you can't login try the forgot password link...",0.71

instruction: "Using the relevant documents above, provide a clear answer to the user's question. Cite document IDs in your response."
```

A vantagem em RAG é concreta: em uma janela de contexto de 8K tokens, JSON comporta **15-20 documentos** enquanto TOON comporta **30-40 documentos** — o dobro de contexto recuperado.

### Template 7: system prompt com dados estruturados

```
system: You are a customer service assistant. Use the following customer data and policy rules.

customer:
  id: C-12345
  name: Sarah Mitchell
  plan: premium
  tenure_months: 24
  support_tickets_open: 3

policies[3]{rule_id,category,description,applies_to}:
  R1,refund,Full refund within 30 days of purchase,all
  R2,upgrade,Free tier upgrade for customers > 12 months,premium
  R3,priority,Priority support queue for premium users,premium

instruction: Answer the customer's question using their data and applicable policies.
```

### Template 8: contexto misto (objeto + array + tabela)

```
context:
  task: Quarterly performance review
  department: Engineering
  quarter: Q4-2024

team_leads[3]: Alice,Bob,Charlie

metrics[4]{engineer,commits,pr_reviews,bugs_fixed,satisfaction}:
  Alice,142,89,23,4.8
  Bob,98,67,31,4.5
  Charlie,167,45,12,4.9
  Diana,73,112,8,4.2

instruction: Identify the top performer and areas for team improvement.
```

### Instruindo LLMs a gerar TOON (quando necessário)

Para output, seja mais explícito. Mostre o header esperado e declare as regras:

```
Respond using TOON format (Token-Oriented Object Notation).
Use key: value syntax, indentation for nesting, and tabular format 
[N]{fields}: for uniform arrays.

Rules:
- 2-space indent per nesting level
- No trailing spaces
- [N] must match actual row count
- Wrap output in ```toon code block

Example:
users[2]{id,name}:
  1,Alice
  2,Bob
```

**Geração de templates a partir de Pydantic (para instruir o LLM):**
```python
from pydantic import BaseModel, Field
from toon import generate_structure_from_pydantic

class Product(BaseModel):
    name: str = Field(description="product name")
    price: float = Field(description="price in USD")
    in_stock: bool = Field(description="availability status")

template = generate_structure_from_pydantic(Product)
# Output:
# name: <product name>
# price: <price in USD>
# in_stock: <availability status>
```

---

## 5. Comparações detalhadas JSON vs TOON com contagem de tokens

### Comparação 1: dataset de animais (DigitalOcean)

**JSON — 172 tokens:**
```json
{"animals":[{"name":"African Elephant","category":"mammal","habitat":"savanna","diet":"herbivore"},{"name":"Red-Eyed Tree Frog","category":"amphibian","habitat":"rainforest","diet":"carnivore"},{"name":"Bald Eagle","category":"bird","habitat":"forests near water","diet":"carnivore"},{"name":"Great White Shark","category":"fish","habitat":"ocean","diet":"carnivore"}]}
```

**TOON — 71 tokens (59% de redução):**
```
animals[4]{name,category,habitat,diet}:
  African Elephant,mammal,savanna,herbivore
  Red-Eyed Tree Frog,amphibian,rainforest,carnivore
  Bald Eagle,bird,forests near water,carnivore
  Great White Shark,fish,ocean,carnivore
```

Ambos produzem output idêntico quando usados em prompt: "Great White Shark".

### Comparação 2: e-commerce items

**JSON — 117 tokens:**
```json
{"items":[{"sku":"A1","name":"Widget","qty":2,"price":9.99},{"sku":"B2","name":"Gadget","qty":1,"price":14.5},{"sku":"C3","name":"Doohickey","qty":5,"price":7.25}]}
```

**TOON — 49 tokens (58% de redução):**
```
items[3]{sku,name,qty,price}:
  A1,Widget,2,9.99
  B2,Gadget,1,14.5
  C3,Doohickey,5,7.25
```

### Comparação 3: 100 registros de employees

O dataset completo de 100 funcionários:
- **JSON formatado**: 6.360 tokens → **TOON**: 2.518 tokens (**60.4% de redução**)
- **JSON compact**: 3.953 tokens → **TOON**: 2.518 tokens (**36.3% de redução**)
- **CSV**: 2.352 tokens → **TOON**: 2.518 tokens (TOON usa **7% a mais** — overhead de headers)

### Por que tokenizadores BPE favorecem TOON

Tokenizadores BPE/unigram quebram caracteres estruturais do JSON em subwords separados. Aspas são tokenizadas como `"` mais os primeiros 1-2 caracteres da chave. Chaves viram fragmentos únicos não reutilizados. TOON aproveita: chaves alfanuméricas viram tokens únicos; indentação e quebras de linha são whitespace de baixo custo; padrões CSV-like têm alta reutilização no tokenizador.

### Tabela completa de eficiência por dataset

| Dataset | Tabular | TOON tokens | JSON tokens | Redução vs JSON | vs compact |
|---------|---------|-------------|-------------|-----------------|------------|
| Employees (100 linhas) | 100% | 2.518 | 6.360 | **-60.4%** | -36.3% |
| Analytics (60 linhas) | 100% | 9.120 | 22.250 | **-59.0%** | -35.8% |
| GitHub repos (100) | 100% | 8.744 | 15.144 | **-42.3%** | -23.7% |
| E-commerce (50 pedidos) | 33% | 72.771 | 108.806 | **-33.1%** | +5.5% |
| Event logs (75) | 50% | 153.211 | 180.176 | **-15.0%** | +19.9% |
| Config aninhado | 0% | 631 | 919 | **-31.3%** | +11.9% |

A tendência é clara: **quanto maior a eligibilidade tabular, maior a economia**. Para dados 100% tabulares, TOON economiza 40-60% vs JSON. Para dados mistos, a economia diminui. Para dados não-uniformes, JSON compact pode ser mais eficiente.

---

## 6. Quando TOON é pior que JSON: limites e anti-patterns

TOON não é substituto universal do JSON. Existem cenários onde JSON é superior:

**Dados profundamente aninhados (eligibilidade tabular ≈ 0%):** Configurações com múltiplos níveis de aninhamento sem arrays uniformes. JSON compact frequentemente usa menos tokens nesse cenário. No benchmark, o dataset de configuração aninhada mostrou TOON com +11.9% mais tokens que JSON compact.

**Arrays semi-uniformes (40-60% de eligibilidade tabular):** Quando metade dos elementos tem estrutura diferente, as economias diminuem drasticamente. Event logs com 50% de eligibilidade mostraram TOON com **+19.9% mais tokens** que JSON compact.

**Dados puramente tabulares sem contexto:** CSV é **5-10% menor** que TOON para tabelas planas. O overhead vem das declarações `[N]`, headers `{fields}` e delimitador. Em troca, TOON oferece guardrails de validação que CSV não tem.

**Aplicações com latência crítica:** Alguns deploys (especialmente modelos locais/quantizados como Ollama) processam JSON compact mais rápido apesar do maior número de tokens. Meça TTFT, tokens/sec e tempo total antes de migrar.

**Dados irregulares com shapes variados:** Quando objetos em um array têm campos diferentes, TOON não pode usar formato tabular e perde sua principal vantagem.

**Casos não-AI:** Para APIs, troca de dados entre serviços e programação geral, JSON permanece superior. TOON é especificamente uma otimização para input de LLMs.

### Anti-patterns a evitar

- Não converta TOON para output de LLM em produção sem testar extensivamente — modelos ainda não foram treinados com volume significativo de TOON
- Não use TOON para dados que mudam de schema frequentemente
- Não force formato tabular em dados naturalmente heterogêneos
- Não omita validação strict ao decodificar output de modelos

---

## 7. Casos de uso educacionais com exemplos completos

### Caso 1: dataset de employees (100% tabular)

```
department: Engineering
fiscal_year: 2025

employees[5]{id,name,title,salary,start_date,active}:
  1001,Alice Chen,Senior Engineer,125000,2019-03-15,true
  1002,Bob Smith,Staff Engineer,145000,2017-08-22,true
  1003,Charlie Kim,Junior Engineer,85000,2024-01-10,true
  1004,Diana Patel,Engineering Manager,160000,2016-05-03,true
  1005,Eve Johnson,Intern,45000,2025-01-06,false
```

**Prompt educacional:**
```
The following employee data is in TOON format:

```toon
employees[5]{id,name,title,salary,start_date,active}:
  1001,Alice Chen,Senior Engineer,125000,2019-03-15,true
  1002,Bob Smith,Staff Engineer,145000,2017-08-22,true
  1003,Charlie Kim,Junior Engineer,85000,2024-01-10,true
  1004,Diana Patel,Engineering Manager,160000,2016-05-03,true
  1005,Eve Johnson,Intern,45000,2025-01-06,false
```

Questions:
1. What is the average salary of active employees?
2. Who has been at the company the longest?
3. How many employees have "Engineer" in their title?
```

### Caso 2: e-commerce com estruturas aninhadas (33% tabular)

```
order:
  id: ORD-2025-001
  status: shipped
  created: 2025-01-15T14:30:00Z
  customer:
    id: C-456
    name: Maria Santos
    email: maria@example.com
  items[3]{sku,name,qty,unit_price}:
    SKU-A1,Wireless Mouse,2,29.99
    SKU-B2,USB-C Hub,1,49.99
    SKU-C3,Monitor Stand,1,79.99
  shipping:
    method: express
    cost: 12.99
    tracking: TRK-789456
  payment:
    method: credit_card
    last4: 4242
    total: 202.95
```

Este exemplo mostra TOON com dados mistos: objeto raiz com sub-objetos (customer, shipping, payment) e um array tabular (items). O array de items aproveita formato tabular enquanto os sub-objetos usam indentação.

### Caso 3: time-series analytics (100% tabular)

```
report:
  metric: daily_active_users
  start: 2025-01-01
  end: 2025-01-07

data[7]{date,dau,sessions,avg_duration_min,bounce_rate,conversions}:
  2025-01-01,12450,34200,8.3,0.42,890
  2025-01-02,13100,36800,7.9,0.39,945
  2025-01-03,11800,31500,9.1,0.44,812
  2025-01-04,9200,24100,10.5,0.38,678
  2025-01-05,8900,22800,11.2,0.36,651
  2025-01-06,13500,38200,7.6,0.41,980
  2025-01-07,14200,40100,7.2,0.37,1050
```

### Caso 4: event logs semi-uniformes (50% tabular)

```
service: payment-gateway
level: mixed

events[4]:
  - type: transaction
    transactions[2]{tx_id,amount,currency,status}:
      TX-001,150.00,USD,completed
      TX-002,89.50,EUR,pending
  - type: error
    error:
      code: E-504
      message: Gateway timeout
      stack: "at PaymentService.process (line 142)"
      retry_count: 3
  - type: transaction
    transactions[1]{tx_id,amount,currency,status}:
      TX-003,200.00,USD,completed
  - type: metric
    metric:
      name: response_time_p99
      value: 342
      unit: ms
```

Este exemplo demonstra o fallback para list format quando a estrutura não é uniforme. Cada evento tem formato diferente — o TOON usa marcadores `-` e indentação.

### Caso 5: configuração profundamente aninhada (0% tabular)

```
app:
  name: MyService
  version: 2.1.0
  server:
    host: 0.0.0.0
    port: 8080
    tls:
      enabled: true
      cert: /etc/ssl/cert.pem
      key: /etc/ssl/key.pem
  database:
    primary:
      host: db-primary.internal
      port: 5432
      pool_size: 20
    replica:
      host: db-replica.internal
      port: 5432
      pool_size: 10
  cache:
    provider: redis
    url: redis://cache.internal:6379
    ttl_seconds: 3600
  logging:
    level: info
    format: json
    outputs[2]: stdout,/var/log/app.log
```

**Este é o pior caso para TOON** — dados 100% aninhados sem arrays tabulares. TOON ainda economiza vs JSON formatado (por eliminar chaves e aspas), mas JSON compact pode ser menor. O benchmark mostrou TOON com 631 tokens vs JSON compact com 574 tokens (+11.9%).

---

## 8. Ecossistema de implementação e uso prático

### TypeScript/JavaScript (implementação de referência)

```typescript
import { encode, decode, encodeLines } from '@toon-format/toon'

// Encoding básico
const data = {
  users: [
    { id: 1, name: 'Alice', role: 'admin' },
    { id: 2, name: 'Bob', role: 'user' }
  ]
}
console.log(encode(data))
// users[2]{id,name,role}:
//   1,Alice,admin
//   2,Bob,user

// Decoding com strict mode
const restored = decode(toonString, { strict: true })

// Encoding com opções
const toon = encode(data, {
  delimiter: '\t',           // Tab-separated
  indent: 2,                 // 2 espaços (padrão)
  keyFolding: 'safe',        // Colapsar cadeias de chave única
  lengthMarker: '#',         // Usar [#N] em vez de [N]
})

// Streaming para datasets grandes
for (const line of encodeLines(largeData, { delimiter: '\t' })) {
  process.stdout.write(`${line}\n`)
}

// Replacer para omitir campos sensíveis
const safe = encode(user, {
  replacer: (key, value) => key === 'password' ? undefined : value
})

// Streaming de output de LLM
const lines: string[] = []
let buffer = ''
for await (const chunk of modelStream) {
  buffer += chunk
  let index: number
  while ((index = buffer.indexOf('\n')) !== -1) {
    lines.push(buffer.slice(0, index))
    buffer = buffer.slice(index + 1)
  }
}
const result = decodeFromLines(lines)
```

### Python

```python
from toon_format import encode, decode, estimate_savings

# Encoding
data = {"users": [{"id": 1, "name": "Alice"}, {"id": 2, "name": "Bob"}]}
print(encode(data))
# users[2]{id,name}:
#   1,Alice
#   2,Bob

# Decoding
result = decode("users[2]{id,name}:\n  1,Alice\n  2,Bob")

# Estimativa de economia
savings = estimate_savings(data["users"])
print(f"Economia: {savings['savings_percent']:.1f}%")
```

### CLI

```bash
# JSON → TOON
npx @toon-format/cli input.json -o output.toon

# TOON → JSON
npx @toon-format/cli data.toon -o output.json

# Com estatísticas de tokens
npx @toon-format/cli data.json --stats

# Tab delimiter
npx @toon-format/cli data.json --delimiter "\t" -o output.toon

# Pipe via stdin
cat data.json | npx @toon-format/cli
```

---

## 9. Princípios pedagógicos e decisão de adoção

### Por que TOON é mais fácil para LLMs

Três fatores convergem: **menor ruído sintático** (menos aspas, chaves e repetição de nomes remove tokens que não carregam informação), **estrutura explícita** (headers `[N]{fields}` declaram antecipadamente o que vem a seguir, permitindo ao modelo antecipar a estrutura), e **padrões CSV-like** que tokenizadores BPE processam eficientemente por serem bem representados nos dados de treino.

O benchmark de Structure Awareness confirma: TOON alcançou **88.0%** vs JSON's 83.0% em perguntas sobre a estrutura dos dados. Em Structural Validation (detectar dados corrompidos), TOON alcançou **70.0%** vs JSON's 50.0%.

### Árvore de decisão: quando usar TOON

1. **Os dados são para input de LLM?** Se não → use JSON
2. **Contêm arrays uniformes de objetos?** Se sim → TOON oferece 30-60% de economia
3. **Eligibilidade tabular > 60%?** Se sim → forte candidato
4. **Eligibilidade tabular 40-60%?** → Marginal; teste com seus dados específicos
5. **Eligibilidade tabular < 40%?** → JSON compact provavelmente é melhor
6. **Dados puramente tabulares sem contexto?** → CSV é mais compacto (TOON adiciona ~5-10%)
7. **Latência é mais crítica que custo?** → Meça TTFT e tokens/sec em ambos os formatos

### Checklist de adoção para produção

- Identifique datasets candidatos: arrays uniformes de objetos (resultados de banco, respostas de API, analytics)
- Meça eligibilidade tabular dos dados reais
- Instale a biblioteca TOON na linguagem do projeto
- Converta JSON→TOON **apenas no estágio de construção de prompt** (mantenha JSON no resto do pipeline)
- Envolva dados TOON em code blocks com label ` ```toon `
- Valide outputs de LLM com `decode(output, { strict: true })`
- Use tab delimiter para economia extra quando strings não contêm tabs
- Compare token counts, acurácia e latência no seu caso específico
- Monitore economia de tokens ao longo do tempo
- TOON é uma camada de tradução, não um substituto — **mantenha JSON no codebase**

### Estimativa de impacto financeiro

Um pipeline RAG processando 1.000 prompts/dia com dataset de 500 linhas: JSON consome **11.842 tokens** por prompt vs TOON com **4.617 tokens** — redução de **61%**. Com GPT-4o a $2.50/1M tokens de input, isso representa economia de aproximadamente **$1.740/mês** neste cenário específico.

---

## Conclusão: TOON como camada de otimização para a era dos LLMs

TOON resolve um problema real e mensurável: JSON desperdiça tokens em repetição sintática quando alimenta LLMs. Os benchmarks demonstram que a economia de 30-60% em tokens vem acompanhada de melhoria de acurácia (73.9% vs 69.7%), graças aos guardrails explícitos `[N]` e `{fields}` que servem como validadores estruturais bidirecionais — protegem tanto a integridade do input quanto detectam truncação no output.

O insight não-óbvio dos dados é que TOON não compete com JSON no ecossistema de software — ele ocupa um nicho específico como **camada de tradução no boundary do LLM**. O padrão arquitetural correto é: `[App Logic] → [JSON] → [TOON Encoder] → [LLM] → [TOON Decoder] → [Validação] → [JSON]`. Dados continuam sendo armazenados, transmitidos e processados em JSON; TOON aparece apenas no momento da serialização para o prompt.

A principal limitação é quantificada com precisão: para dados com **menos de 40% de eligibilidade tabular**, JSON compact é frequentemente mais eficiente. E para dados puramente planos, CSV ainda vence por 5-10%. O valor ideal do TOON está em datasets com estrutura mista (objetos + arrays uniformes) que precisam de guardrails de integridade — exatamente o cenário mais comum em pipelines RAG e sistemas de agentes.