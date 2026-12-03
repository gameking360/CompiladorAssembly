#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Garante que todas as dependencias (.NET, NASM, GCC) estao instaladas
bash "$SCRIPT_DIR/compilar.sh" --check-deps

export PATH="/c/Program Files/dotnet:/c/msys64/ucrt64/bin:/c/msys64/mingw64/bin:$LOCALAPPDATA/Microsoft/WinGet/Links:$PATH"

NASM_BIN="$(command -v nasm 2>/dev/null || true)"
if [ -z "$NASM_BIN" ]; then
    for c in "$LOCALAPPDATA/bin/NASM/nasm.exe" "/c/Program Files/NASM/nasm.exe" "/c/Program Files (x86)/NASM/nasm.exe" "/c/msys64/ucrt64/bin/nasm.exe"; do
        if [ -f "$c" ]; then
            NASM_BIN="$c"
            break
        fi
    done
fi

run_pipeline() {
    local source_txt="$1"
    echo "=================================================="
    echo "[PIPELINE] Processando TXT inicial: $source_txt"
    echo "=================================================="

    # 1. Compilar código-fonte customizado (.txt) para Assembly (output.asm)
    echo "-> [1/4] Compilando via C# (.NET)..."
    dotnet run -- "$source_txt"

    # 2. Montar Assembly com NASM (output.asm -> programa.obj)
    echo "-> [2/4] Montando com NASM (win64)..."
    "$NASM_BIN" -f win64 output.asm -o programa.obj

    # 3. Vincular com GCC (programa.obj -> programa.exe)
    echo "-> [3/4] Vinculando com GCC e Win32 APIs (kernel32)..."
    gcc -m64 -nostdlib -Wl,-e,main -Wl,--subsystem,console programa.obj -lkernel32 -o programa.exe

    # 4. Executar o executável gerado (.exe)
    echo "-> [4/4] Executando o .exe gerado:"
    cmd.exe /c programa.exe
    echo -e "\n--------------------------------------------------\n"
}

if [ $# -eq 1 ]; then
    run_pipeline "$1"
else
    echo "=== EXECUTANDO TODOS OS TESTES NAO-INTERATIVOS DA SUITE ==="
    for test_file in tests/teste_aritmetica.txt tests/teste_atribuicao.txt tests/teste_if.txt tests/teste_while.txt tests/teste_funcao.txt tests/teste_geral.txt; do
        run_pipeline "$test_file"
    done
    echo "=== TODOS OS TESTES FORAM PROCESSADOS COM SUCESSO ==="
fi
