# Bug Report: Falha na Inicialização de Variáveis do Tipo String com Literais

## Descrição
Ao declarar uma variável do tipo string acompanhada de um valor literal inicial (ex: `string nome = "Hermes";`), o analisador semântico (`SemanticoService.cs`) trata o tipo `string` alocando espaço estático não inicializado na seção `.bss` (`resw 257`).

## Sintoma
O valor literal fornecido na declaração (`"Hermes"`) é completamente ignorado e descartado pelo compilador, resultando em uma string vazia ou não inicializada na memória.

## Comportamento Esperado
O compilador deveria armazenar o literal string na seção `.data` e inicializar ou referenciar corretamente a variável na seção `.bss`/`.data`.
