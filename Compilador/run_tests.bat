@echo off
setlocal enabledelayedexpansion

set "SCRIPT_DIR=%~dp0"
pushd "%SCRIPT_DIR%" >nul

call "%SCRIPT_DIR%compilar.bat" --check-deps
if errorlevel 1 (
    popd >nul
    exit /b 1
)

set "NASM_CMD="
for /f "delims=" %%P in ('where nasm 2^>nul') do if not defined NASM_CMD set "NASM_CMD=%%P"
if not defined NASM_CMD if exist "%LOCALAPPDATA%\bin\NASM\nasm.exe" set "NASM_CMD=%LOCALAPPDATA%\bin\NASM\nasm.exe"
if not defined NASM_CMD if exist "%ProgramFiles%\NASM\nasm.exe" set "NASM_CMD=%ProgramFiles%\NASM\nasm.exe"
if not defined NASM_CMD if exist "%ProgramFiles(x86)%\NASM\nasm.exe" set "NASM_CMD=%ProgramFiles(x86)%\NASM\nasm.exe"

set "PATH=C:\msys64\ucrt64\bin;C:\msys64\mingw64\bin;%LOCALAPPDATA%\Microsoft\WinGet\Links;%PATH%"

set TESTS=tests/teste_aritmetica.txt tests/teste_atribuicao.txt tests/teste_if.txt tests/teste_while.txt tests/teste_funcao.txt tests/teste_geral.txt

echo === COMPILANDO PROJETO C# ===
dotnet build --no-restore Compilador.csproj
if errorlevel 1 (
    popd >nul
    exit /b 1
)

for %%T in (%TESTS%) do (
    echo ==================================================
    echo [TESTE] %%T
    echo ==================================================
    dotnet run --no-build -- %%T
    if errorlevel 1 (
        echo [ERRO] Falha na compilacao C# de %%T
        popd >nul
        exit /b 1
    )
    "%NASM_CMD%" -f win64 output.asm -o programa.obj
    if errorlevel 1 (
        echo [ERRO] Falha no NASM em %%T
        popd >nul
        exit /b 1
    )
    gcc -m64 -nostdlib -Wl,-e,main -Wl,--subsystem,console programa.obj -lkernel32 -o programa.exe
    if errorlevel 1 (
        echo [ERRO] Falha no GCC em %%T
        popd >nul
        exit /b 1
    )
    programa.exe
    if errorlevel 1 (
        echo [ERRO] Falha na execucao de %%T
        popd >nul
        exit /b 1
    )
    echo.
)

popd >nul
echo === TODOS OS TESTES CONCLUIDOS COM SUCESSO ===
