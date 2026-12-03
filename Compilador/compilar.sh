#!/usr/bin/env bash
set -e

if [ -z "$1" ]; then
    echo "Uso: bash compilar.sh <caminho_do_codigo.txt>"
    echo "     bash compilar.sh --check-deps"
    exit 1
fi

ONLY_CHECK=0
if [ "$1" = "--check-deps" ]; then
    ONLY_CHECK=1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_TXT="$1"
if [ "$ONLY_CHECK" -eq 0 ] && [ -f "$SOURCE_TXT" ]; then
    SOURCE_TXT="$(cd "$(dirname "$SOURCE_TXT")" && pwd)/$(basename "$SOURCE_TXT")"
fi

export PATH="/c/Program Files/dotnet:/c/msys64/ucrt64/bin:/c/msys64/mingw64/bin:$PATH"

find_nasm() {
    if command -v nasm >/dev/null 2>&1; then
        command -v nasm
        return 0
    fi
    local candidates=(
        "$LOCALAPPDATA/bin/NASM/nasm.exe"
        "/c/Program Files/NASM/nasm.exe"
        "/c/Program Files (x86)/NASM/nasm.exe"
        "/c/msys64/ucrt64/bin/nasm.exe"
    )
    for c in "${candidates[@]}"; do
        if [ -x "$c" ] || [ -f "$c" ]; then
            echo "$c"
            return 0
        fi
    done
    return 1
}

ensure_winget() {
    if ! command -v winget.exe >/dev/null 2>&1 && ! command -v winget >/dev/null 2>&1; then
        echo "[ERRO] winget nao disponivel para instalacao automatica."
        return 1
    fi
    return 0
}

echo "=================================================="
echo "[DEPENDENCIAS] Verificando toolchain (.NET, NASM, GCC)..."
echo "=================================================="

# 1. .NET 10 SDK
if ! command -v dotnet >/dev/null 2>&1 || ! dotnet --list-sdks 2>/dev/null | grep -q "^10\."; then
    echo "[AVISO] .NET 10 SDK nao encontrado. Instalando via winget..."
    ensure_winget
    winget.exe install --id Microsoft.DotNet.SDK.10 -e --source winget --accept-package-agreements --accept-source-agreements
    export PATH="/c/Program Files/dotnet:$PATH"
fi

# 2. NASM
NASM_BIN="$(find_nasm || true)"
if [ -z "$NASM_BIN" ]; then
    echo "[AVISO] NASM nao encontrado. Instalando via winget..."
    ensure_winget
    winget.exe install --id NASM.NASM -e --source winget --accept-package-agreements --accept-source-agreements
    NASM_BIN="$(find_nasm || true)"
    if [ -z "$NASM_BIN" ]; then
        echo "[ERRO] NASM instalado, mas nao localizado. Reabra o terminal e tente novamente."
        exit 1
    fi
fi

# 3. GCC (MinGW-w64)
if ! command -v gcc >/dev/null 2>&1; then
    echo "[AVISO] GCC (MinGW-w64) nao encontrado."
    if [ -x "/c/msys64/usr/bin/pacman.exe" ]; then
        echo "[INSTALANDO] GCC via MSYS2 pacman..."
        /c/msys64/usr/bin/pacman.exe -S --noconfirm --needed mingw-w64-ucrt-x86_64-gcc
        export PATH="/c/msys64/ucrt64/bin:$PATH"
    else
        echo "[INSTALANDO] MinGW-w64 (WinLibs GCC UCRT) via winget..."
        ensure_winget
        winget.exe install --id BrechtSanders.WinLibs.POSIX.UCRT -e --source winget --accept-package-agreements --accept-source-agreements
        export PATH="$LOCALAPPDATA/Microsoft/WinGet/Links:$PATH"
    fi
    if ! command -v gcc >/dev/null 2>&1; then
        echo "[ERRO] GCC instalado, mas nao localizado no PATH atual. Reabra o terminal e tente novamente."
        exit 1
    fi
fi

echo "[OK] Todas as dependencias verificadas:"
echo "     dotnet : $(command -v dotnet)"
echo "     nasm   : $NASM_BIN"
echo "     gcc    : $(command -v gcc)"
echo ""

if [ "$ONLY_CHECK" -eq 1 ]; then
    echo "=== VERIFICACAO DE DEPENDENCIAS CONCLUIDA ==="
    exit 0
fi

if [ ! -f "$SOURCE_TXT" ]; then
    echo "[ERRO] Arquivo fonte nao encontrado: $SOURCE_TXT"
    exit 1
fi

cd "$SCRIPT_DIR"

echo "=================================================="
echo "[COMPILADOR] Processando arquivo: $SOURCE_TXT"
echo "=================================================="

# 1. Compilar para output.asm via C#
echo "-> [1/4] Compilando via C# (.NET)..."
dotnet run -- "$SOURCE_TXT"

# 2. Montar com NASM
echo "-> [2/4] Montando Assembly com NASM..."
"$NASM_BIN" -f win64 output.asm -o programa.obj

# 3. Vincular com GCC
echo "-> [3/4] Vinculando com GCC e Win32 APIs (kernel32)..."
gcc -m64 -nostdlib -Wl,-e,main -Wl,--subsystem,console programa.obj -lkernel32 -o programa.exe

# 4. Executar
echo "-> [4/4] Executando programa.exe:"
cmd.exe /c programa.exe

echo ""
echo "=== COMPILACAO E EXECUCAO CONCLUIDAS COM SUCESSO ==="
