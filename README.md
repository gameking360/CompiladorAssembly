# Compilador Assembly Customizado (C# & x86_64 NASM)

Compilador desenvolvido em **C# (.NET 10)** que traduz uma linguagem de programação própria de alto nível (com foco em **inteiros**) diretamente para **Assembly x86_64 (NASM)**, gerando **executáveis nativos de 64 bits para Windows (`.exe`)** sem depender de interpretadores ou da biblioteca padrão C (`-nostdlib`), comunicando-se diretamente com a API do Windows (`kernel32.dll`).

---

## Como Iniciar

### Pré-requisitos
O compilador utiliza três ferramentas no Windows:
1. **.NET 10 SDK** (compilador em C#)
2. **NASM** (montador x86_64 `win64`)
3. **GCC / MinGW-w64** (linker para gerar o `.exe` PE32+)

> **Instalação automática:** você **não precisa configurar caminhos manualmente**. Os scripts `compilar.bat` e `compilar.sh` detectam automaticamente as ferramentas em qualquer máquina Windows e instalam o que estiver faltando via `winget` (ou MSYS2 `pacman`).

### Opção 1 — Usando o Script Automatizado (Recomendado)

**No Prompt de Comando (CMD) ou PowerShell:**
```bat
:: 1. (Opcional) Apenas verificar e instalar dependencias faltantes
Compilador\compilar.bat --check-deps

:: 2. Compilar, montar, vincular e executar um arquivo .txt
Compilador\compilar.bat Compilador\tests\teste_geral.txt

:: 3. Rodar o mini sistema bancario interativo (exemplo completo)
Compilador\compilar.bat Compilador\tests\sisteminha_banco.txt

:: 4. Rodar toda a suite de testes automatizados
Compilador\run_tests.bat
```

**No Git Bash:**
```bash
bash Compilador/compilar.sh --check-deps
bash Compilador/compilar.sh Compilador/tests/teste_geral.txt
bash Compilador/run_tests.sh
```

### Opção 2 — Passo a Passo Manual (Comando por Comando, sem o Script)

Se preferir executar cada etapa do pipeline manualmente no terminal:

**1. Entre na pasta do compilador:**
```bat
cd Compilador
```

**2. Compile o código-fonte `.txt` para Assembly x86_64 (`output.asm`):**
```bat
dotnet run -- tests/teste_geral.txt
```

**3. Monte o `output.asm` em arquivo objeto 64-bit (`programa.obj`) com o NASM:**
```bat
nasm -f win64 output.asm -o programa.obj
```
*(Caso o `nasm` não esteja no `PATH`, use `"%LOCALAPPDATA%\bin\NASM\nasm.exe" -f win64 output.asm -o programa.obj`.)*

**4. Vincule o `programa.obj` com a `kernel32` do Windows para gerar o executável (`programa.exe`) com o GCC:**
```bat
gcc -m64 -nostdlib -Wl,-e,main -Wl,--subsystem,console programa.obj -lkernel32 -o programa.exe
```
*(No CMD, se o GCC estiver no MSYS2 e fora do `PATH`, rode antes: `set PATH=C:\msys64\ucrt64\bin;%PATH%`.)*

**5. Execute o binário gerado:**
```bat
programa.exe
```

---

## Como Escrever Código na Linguagem

Crie qualquer arquivo `.txt` (por exemplo `meu_programa.txt`) e execute com `Compilador\compilar.bat meu_programa.txt`.

### 1. Variáveis e Atribuições (`int`)
O foco da linguagem para cálculos e expressões é em inteiros de 32 bits (`int`). Toda instrução termina com `;`.

```c
int a = 10;
int b = 20;
int copia = a;

a = 42;
b = a + 8;
```

### 2. Operadores Aritméticos, Parênteses e Menos Unário
Suporta `+`, `-`, `*`, `/` (divisão inteira), `%` (módulo/resto), precedência padrão (`*`, `/`, `%` antes de `+`, `-`), parênteses aninhados `(...)`, expressões sem espaço e menos unário (`-5`, `-x`, `-(a + b)`):

```c
int resultado = (5 + 10) * 2;
int resto = 17 % 5;
int negativo = -resultado;
int compacto = (10+20)*3-5;
```

### 3. Entrada e Saída (`Print` e `Read`)
- **`Print(...)`**: imprime strings UTF-16 (com suporte a `\n`), variáveis (`int` ou `string`) e literais inteiros.
- **`Read(...)`**: exibe um texto opcional e lê a entrada do usuário no console (como `int` ou `string`).

```c
string nome = Read("Digite seu nome: ");
int idade = Read("Digite sua idade: ");

Print("\nOla, ");
Print(nome);
Print("! Ano que vem voce tera: ");
int proxima = idade + 1;
Print(proxima);
Print("\nLiteral direto: ");
Print(2026);
```

### 4. Condicionais (`if`)
Operadores relacionais suportados: `>`, `<`, `==`, `!=`. Aceita **comando único** ou **bloco `{ ... }`**:

```c
int x = 15;

if (x > 10) Print("Maior que 10\n");

if (x == 15) {
    Print("X vale exatamente 15\n");
    x = x + 5;
}
```

### 5. Repetições (`while`)
Aceita **comando único**, **bloco `{ ... }`** e **aninhamento** (`if` dentro de `while`, `while` dentro de `while`):

```c
int i = 0;
while (i < 6) {
    if (i % 2 == 0) {
        Print(i);
        Print(" ");
    }
    i = i + 1;
}
```

### 6. Funções (`func` e `Call`)
Sub-rotinas podem ser escritas em **bloco `{ ... }`** ou **linha única**, podem chamar outras funções e suportam **recursão**:

```c
func saudacao Print("Iniciando calculo...\n");

int n = 5;
int soma = 0;
func somarAteZero {
    if (n > 0) {
        soma = soma + n;
        n = n - 1;
        Call(somarAteZero);
    }
}

Call(saudacao);
Call(somarAteZero);
Print("Soma 5..1 = ");
Print(soma);
```

---

## Nossas Implementações

### Pipeline de Compilação
```mermaid
flowchart LR
    A["codigo.txt"] -->|"C# (.NET 10)"| B["output.asm (NASM x86_64)"]
    B -->|"NASM -f win64"| C["programa.obj (COFF)"]
    C -->|"GCC -nostdlib -lkernel32"| D["programa.exe (PE32+)"]
    D -->|"Windows Loader"| E["Execucao Nativa x64"]
```

### Principais Funcionalidades Implementadas
- **Análise Léxica segura ([LexicoService.cs](Compilador/Lexico/LexicoService.cs)):** leitura de palavras completas antes de checar palavras reservadas (evitando conflitos de prefixo como `format`/`if_flag`), separação automática de operadores de 1 e 2 caracteres (`==`, `!=`, `+`, `-`, `*`, `/`, `%`, `<`, `>`, `=`) mesmo sem espaços e contador de profundidade para parênteses aninhados.
- **Parser de Expressões com AST ([VariavelService.cs](Compilador/Semantico/VariavelService.cs)) e Gerador x86_64 ([ExpressaoService.cs](Compilador/Util/ExpressaoService.cs)):** árvore de expressão com precedência correta (`comparação` → `+`/`-` → `*`/`/`/`%` → primário/parênteses/menos unário) compilada diretamente para instruções x86_64 (`add`, `sub`, `imul`, `cdq`/`idiv`, `cmp`/`set*`).
- **Pilha Unificada de Blocos ([SemanticoService.cs](Compilador/Semantico/SemanticoService.cs)):** suporte consistente a comando único (`;`), blocos `{ ... }` e aninhamento arbitrário em `if`, `while` e `func` (incluindo recursão e reinicialização em runtime de variáveis declaradas dentro de loops/funções).
- **Isolamento de Símbolos no Assembly (`var_` e `fn_`):** todas as variáveis e funções do usuário recebem prefixos no NASM, eliminando colisões com mnemônicos x86 (`sub`, `div`, `neg`, `add`, `dec`, etc.).
- **Runtime Nativo Windows x64 (ABI x64 + `kernel32`):** rotinas Assembly embutidas (`Print`, `Read`, `ReadInt`, `ConverterInt`) com alinhamento de pilha em 16 bytes, strings Unicode UTF-16 terminadas em nulo (`0, 0`), preservação individual de tamanho de string (`var_<nome>_len`) e encerramento limpo via `ExitProcess(0)`.
- **Automação Portável ([compilar.bat](Compilador/compilar.bat) / [compilar.sh](Compilador/compilar.sh)):** detecção dinâmica de dependências (sem caminhos fixos de máquina) e instalação automática via `winget` / MSYS2 `pacman`.

---

## Estrutura do Projeto

```text
CompiladorAssembly/
├── Compilador.slnx                      # Solution .NET
├── README.md                            # Guia principal do projeto
└── Compilador/
    ├── Program.cs                       # Entrada CLI
    ├── Compilador.cs                    # Orquestrador do pipeline
    ├── FileService.cs                   # Leitura/escrita de arquivos
    ├── Constantes/                      # Tokens reservados, códigos e tipos
    ├── Lexico/LexicoService.cs          # Análise léxica
    ├── Sintatico/SintaticoService.cs    # Roteamento sintático
    ├── Semantico/                       # Geração de Assembly NASM e parser de expressões
    ├── Tokens/                          # Token e nós da AST de expressões
    ├── Util/ExpressaoService.cs         # Tradução de AST para x86_64
    ├── compilar.bat / compilar.sh       # Compilação + auto-instalação de dependências
    ├── run_tests.bat / run_tests.sh     # Execução da suíte de testes
    ├── tests/                           # Suíte organizada por componente + mini sistema
    ├── DICIONARIO.md                    # Referência de sintaxe
    ├── TEORIA_SISTEMAS_OPERACIONAIS.md  # Teoria de SO (do .txt ao processo x64)
    └── Executar_instrucoes.txt          # Comandos manuais de referência
```

---

## Suíte de Testes ([Compilador/tests/](Compilador/tests/))

| Arquivo | O que valida |
| :--- | :--- |
| [teste_aritmetica.txt](Compilador/tests/teste_aritmetica.txt) | Operadores `+`, `-`, `*`, `/`, `%`, parênteses, menos unário e nomes que antes conflitavam com NASM (`sub`, `div`, `neg`) |
| [teste_atribuicao.txt](Compilador/tests/teste_atribuicao.txt) | Declaração, reatribuição de literal, cópia de variável e expressões sem espaços |
| [teste_if.txt](Compilador/tests/teste_if.txt) | Condicionais com `<`, `>`, `==`, `!=`, comando único e blocos `{ ... }` |
| [teste_while.txt](Compilador/tests/teste_while.txt) | Laços de comando único, blocos `{ ... }`, aninhamento com `if` e reinicialização de variáveis no loop |
| [teste_funcao.txt](Compilador/tests/teste_funcao.txt) | Funções `func`/`Call` em linha única, bloco `{ ... }` e recursão |
| [teste_geral.txt](Compilador/tests/teste_geral.txt) | Integração completa (números primos, Fibonacci, funções, loops aninhados e `Print` de literais/variáveis) |
| [sisteminha_banco.txt](Compilador/tests/sisteminha_banco.txt) | **Mini Sistema Bancário Interativo** (menu em `while`, depósito, saque com validação, simulação de rendimento e extrato) |

---

## Documentação Complementar
- [Teoria de Sistemas Operacionais — Do `.txt` ao `.exe`](Compilador/TEORIA_SISTEMAS_OPERACIONAIS.md)
- [Dicionário da Linguagem](Compilador/DICIONARIO.md)
