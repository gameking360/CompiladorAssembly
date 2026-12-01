#!/usr/bin/env bash
set -e

# Adicionar caminhos essenciais ao PATH (dotnet e ucrt64)
export PATH="/c/Program Files/dotnet:/c/msys64/ucrt64/bin:$PATH"

run_pipeline() {
    local source_txt="$1"
    echo "=================================================="
    echo "[PIPELINE] Processando TXT inicial: $source_txt"
    echo "=================================================="

    # 1. Compilar código-fonte customizado (.txt) para Assembly (output.asm)
    echo "-> [1/4] Compilando via C# (.NET)..."
    dotnet run "$source_txt"

    # 2. Montar Assembly com NASM (output.asm -> programa.obj)
    echo "-> [2/4] Montando com NASM (win64)..."
    /c/Users/sogge/AppData/Local/bin/NASM/nasm.exe -f win64 output.asm -o programa.obj

    # 3. Vincular com GCC (programa.obj -> programa.exe)
    echo "-> [3/4] Vinculando com GCC e Win32 APIs (kernel32)..."
    export PATH="/c/msys64/ucrt64/bin:$PATH"
    gcc -m64 -nostdlib -Wl,-e,main -Wl,--subsystem,console programa.obj -lkernel32 -o programa.exe

    # 4. Executar o executável gerado (.exe)
    echo "-> [4/4] Executando o .exe gerado:"
    cmd.exe /c programa.exe
    echo -e "\n--------------------------------------------------\n"
}

if [ $# -eq 1 ]; then
    run_pipeline "$1"
else
    echo "=== EXECUTANDO TODOS OS TESTES DA SUÍTE ==="
    for test_file in tests/*.txt; do
        run_pipeline "$test_file"
    done
    echo "=== TODOS OS TESTES FORAM PROCESSADOS COM SUCESSO ==="
fi
