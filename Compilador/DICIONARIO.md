# 📖 Dicionário da Linguagem de Programação Customizada

Este documento apresenta a referência de sintaxe e o "dicionário" de comandos suportados pelo compilador customizado para Assembly x86_64.

---

## 1. Tipos de Dados
A linguagem suporta os seguintes tipos primitivos:
- **`int`**: Números inteiros de 32 bits (mapeados para `dd` no Assembly).
- **`decimal`**: Números de ponto flutuante de precisão simples/dupla (mapeados para `dq`).
- **`string`**: Cadeias de caracteres terminadas em nulo (UTF-16).
- **`bool`**: Valores lógicos booleans (`db`).

---

## 2. Declaração e Atribuição de Variáveis
As variáveis são declaradas informando o tipo, o identificador e opcionalmente um valor ou expressão inicial.

```c
int idade = 25;
decimal preco = 19.99;
string nome = "Hermes";
bool ativo = true;

// Reatribuição posterior
idade = idade + 1;
```

---

## 3. Entrada e Saída (I/O)
Funções nativas embutidas para interagir com o console do Windows:

- **`Print(...)`**: Exibe no console o valor de uma variável, literal inteiro, decimal ou string.
  ```c
  Print("Olá, mundo!");
  Print(idade);
  ```

- **`Read(...)` / `ReadInt(...)` / `ReadDecimal(...)`**: Lê a entrada digitada pelo usuário no console.
  ```c
  int valor = Read("Digite um número: ");
  ```

---

## 4. Operadores Aritméticos
Suportados em expressões matemáticas com precedência padrão (multiplicação/divisão antes de soma/subtração):
- **`+`**: Adição
- **`-`**: Subtração
- **`*`**: Multiplicação
- **`/`**: Divisão inteira
- **`%`**: Resto da divisão (módulo)

Exemplo:
```c
int resultado = (5 + 10) * 2;
```

---

## 5. Operadores Relacionais (Comparações)
Utilizados principalmente em condições (`if` e `while`):
- **`>`**: Maior que
- **`<`**: Menor que
- **`==`**: Igual a
- **`!=`**: Diferente de

---

## 6. Estruturas de Controle de Fluxo

### A. Condicional (`if`)
Executa uma instrução caso a condição booleana/relacional seja verdadeira (`1`).
```c
int x = 10;
int y = 20;
if (x < y) Print("X é menor que Y");
```

### B. Laço de Repetição (`while`)
Repete a execução da instrução enquanto a condição for verdadeira.
```c
int i = 0;
while (i < 5) {
    i = i + 1;
}
Print(i);
```

---

## 7. Exemplo Completo de Código-Fonte

```c
int limite = Read("Digite o limite do contador: ");
int contador = 0;

Print("\nIniciando contagem...\n");

while (contador < limite) {
    Print(contador);
    contador = contador + 1;
}

Print("Contagem finalizada!");
```
