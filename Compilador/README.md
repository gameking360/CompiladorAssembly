# Compilador Assembly Customizado (C# & x86_64 NASM)

Este projeto consiste em um **compilador de linguagem de programação de alto nível para Assembly x86_64**, desenvolvido em C# (.NET). O compilador analisa um código-fonte personalizado, processa a análise léxica, sintática e semântica, e gera um arquivo em linguagem Assembly NASM (`output.asm`). Posteriormente, esse arquivo é montado via **NASM** e vinculado via **GCC** (`mingw-w64`) para produzir um executável nativo de 64 bits para Windows (`.exe`).

---

## 🏗️ Arquitetura do Projeto

O projeto está estruturado nos seguintes diretórios e módulos principais:

- **`Compilador.cs`**: Classe principal que orquestra o processo de compilação chamando os serviços léxico, sintático, semântico e de arquivos.
- **`Program.cs`**: Ponto de entrada da aplicação CLI em C#, responsável por ler o arquivo de entrada (código-fonte) e disparar a compilação.
- **`Lexico/`**: Contém `LexicoService.cs`, responsável por escanear o código-fonte e convertê-lo em tokens (palavras-reservadas, identificadores, literais, operadores).
- **`Sintatico/`**: Contém `SintaticoService.cs`, responsável por analisar a estrutura gramatical dos tokens e acionar as regras semânticas correspondentes.
- **`Semantico/`**: Contém `SemanticoService.cs`, `VariavelService.cs` e `StringSemanticoService.cs`. Responsável pela validação de tipos, tabela de símbolos, gerenciamento de constantes/variáveis e **geração de código Assembly NASM** (incluindo rotinas nativas de I/O, condicionais `if` e loops `while`).
- **`Util/`**: Contém `ExpressaoService.cs`, responsável por compilar árvores de expressão aritmética e relacional para instruções Assembly.
- **`Constantes/`**: Contém definições de tipos (`Tipos.cs`), códigos e constantes globais (`Constants.cs`, `CodigosEnum.cs`).
- **`tests/`**: Suíte de testes automatizados (`teste_aritmetica.txt`, `teste_if.txt`, `teste_while.txt`, etc.).
- **`FileService.cs`**: Serviço utilitário para leitura e escrita de arquivos em disco.

---

## 📝 Linguagem Suportada & Novas Funcionalidades (Condicionais e Loops)

A linguagem suporta declaração de variáveis inteiras (`int`), leitura/escrita (`Read`/`Print`), operações aritméticas, além das estruturas de controle **`if`** e **`while`**:

### Exemplo com `if` e `while`:
```c
int i = 0;
while (i < 3) {
    i = i + 1;
}
if (i == 3) {
    Print("Concluido!");
}
```

---

## 🛠️ Pré-requisitos

Para compilar e executar o projeto completo, você precisará de:
1. **.NET SDK** (para rodar o compilador em C#).
2. **NASM** (Netwide Assembler) instalado em seu sistema (ex: `C:\Users\sogge\AppData\Local\bin\NASM\nasm.exe`).
3. **GCC / MinGW-w64** (com suporte a 64 bits e bibliotecas Windows como `kernel32`).

---

## 🚀 Como Executar o Processo de Compilação

Siga os passos abaixo (conforme especificado em `Executar_instrucoes.txt`):

### 1. Compilar o Código-Fonte e Gerar o Assembly (`output.asm`)
Execute o compilador C# passando o arquivo de entrada desejado:
```bash
dotnet run testeTI.txt
```
Isso gerará o arquivo `output.asm` no diretório.

### 2. Gerar o Objeto Assembly (`programa.obj`)
Utilize o **NASM** para montar o arquivo Assembly em um arquivo objeto compatível com o Windows de 64 bits (`win64`):
```bash
C:\Users\sogge\AppData\Local\bin\NASM\nasm.exe -f win64 output.asm -o programa.obj
```

### 3. Vincular e Gerar o Executável (`programa.exe`)
Utilize o **GCC** para vincular o objeto com as APIs nativas do Windows (`kernel32`):
```bash
export PATH="/c/msys64/ucrt64/bin:$PATH"
gcc -m64 -nostdlib -Wl,-e,main -Wl,--subsystem,console programa.obj -lkernel32 -o programa.exe
```

### 4. Executar o Programa
```bash
./programa.exe
```

---

## 🔍 Detalhes Técnicos do Assembly Gerado
- **ABI Windows x64**: O código gerado segue rigorosamente a convenção de chamada do Windows x64 (`rcx`, `rdx`, `r8`, `r9`, pilha para 5º argumento em diante, alinhamento de 32 bytes de `rsp` antes de chamadas de API).
- **APIs do Windows Utilizadas**:
  - `GetStdHandle`: Obtenção de handlers para entrada/saída padrão do console.
  - `WriteConsoleW`: Escrita de caracteres Unicode (UTF-16) no console.
  - `ReadConsoleW`: Leitura de entrada do usuário a partir do console.
  - `ExitProcess`: Encerramento limpo do processo.
- **Funções Auxiliares Embutidas**: O compilador injeta automaticamente funções de conversão e manipulação (`ConverterInt`, `ConverterDecimal`, `ReadInt`, `ReadDecimal`, `Read`, `Print`) para dar suporte transparente aos tipos da linguagem de alto nível.
