@echo off
setlocal

if "%1"=="" (
    echo Uso: compilar.bat ^<caminho_do_codigo.txt^>
    exit /b 1
)

set SOURCE_TXT=%1
set NASM="C:\Users\sogge\AppData\Local\bin\NASM\nasm.exe"
set PATH=C:\msys64\ucrt64\bin;%PATH%

echo ==================================================
echo [COMPILADOR] Processando arquivo: %SOURCE_TXT%
echo ==================================================

echo [1/4] Compilando via C# (.NET)...
dotnet run %SOURCE_TXT%

echo [2/4] Montando com NASM...
%NASM% -f win64 output.asm -o programa.obj

echo [3/4] Vinculando com GCC...
gcc -m64 -nostdlib -Wl,-e,main -Wl,--subsystem,console programa.obj -lkernel32 -o programa.exe

echo [4/4] Executando programa.exe:
programa.exe

echo === CONCLUIDO COM SUCESSO ===
