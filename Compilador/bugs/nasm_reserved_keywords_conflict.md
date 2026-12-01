# Bug Report: Conflito com Instruções Reservadas do NASM

## Descrição
Quando uma variável no código-fonte da linguagem customizada é nomeada com o mesmo mnemônico de uma instrução Assembly x86/NASM (como `sub`, `div`, `dec`, `add`, `mov`), o compilador gera código Assembly diretamente utilizando esse nome como rótulo (ex: `sub dq ...` ou `sub dd 0`).

## Sintoma
O NASM falha durante a montagem com erros como:
```text
output.asm:17: error: comma, colon, decorator or end of line expected after operand
output.asm:17: error: invalid combination of opcode and operands
```

## Workaround / Solução Contornada
Evitar o uso de palavras-chave reservadas do conjunto de instruções x86 como identificadores de variáveis (ex: utilizar `subtracao` em vez de `sub`, `divisao` em vez de `div`).
