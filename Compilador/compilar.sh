#!/usr/bin/env bash
set -e

# Adicionar caminhos essenciais ao PATH (dotnet e ucrt64)
export PATH="/c/Program Files/dotnet:/c/msys64/ucrt64/bin:$PATH"

if [ -z "$1" ]; then
    echo "Uso: bash compilar.sh <caminho_do_codigo.txt>"
    exit 1
fi

SOURCE_TXT="$1"

echo "=================================================="
echo "[COMPILADOR] Processando arquivo: $SOURCE_TXT"
echo "=================================================="

# 1. Compilar para output.asm via C#
echo "-> [1/4] Compilando via C# (.NET)..."
dotnet run "$SOURCE_TXT"

# 2. Montar com NASM
echo "-> [2/4] Montando Assembly com NASM..."
/c/Users/sogge/AppData/Local/bin/NASM/nasm.exe -f win64 output.asm -o programa.obj

# 3. Vincular com GCC
echo "-> [3/4] Vinculando com GCC e Win32 APIs (kernel32)..."
gcc -m64 -nostdlib -Wl,-e,main -Wl,--subsystem,console programa.obj -lkernel32 -o programa.exe

# 4. Executar
echo "-> [4/4] Executando programa.exe:"
cmd.exe /c programa.exe

echo "=== COMPILAÇÃO E EXECUÇÃO CONCLUÍDAS COM SUCESSO ==="
