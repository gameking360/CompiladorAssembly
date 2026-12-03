@echo off
setlocal enabledelayedexpansion

if "%~1"=="" (
    echo Uso: compilar.bat ^<caminho_do_codigo.txt^>
    echo      compilar.bat --check-deps
    exit /b 1
)

set "ONLY_CHECK=0"
if /I "%~1"=="--check-deps" set "ONLY_CHECK=1"

set "SCRIPT_DIR=%~dp0"
set "SOURCE_TXT=%~1"
if "%ONLY_CHECK%"=="0" (
    for %%I in ("%~1") do set "SOURCE_TXT=%%~fI"
)

echo ==================================================
echo [DEPENDENCIAS] Verificando toolchain (.NET, NASM, GCC)...
echo ==================================================

call :ENSURE_DOTNET
if errorlevel 1 exit /b 1

call :ENSURE_NASM
if errorlevel 1 exit /b 1

call :ENSURE_GCC
if errorlevel 1 exit /b 1

echo [OK] Todas as dependencias verificadas:
echo      dotnet : %DOTNET_CMD%
echo      nasm   : %NASM_CMD%
echo      gcc    : %GCC_CMD%
echo.

if "%ONLY_CHECK%"=="1" (
    echo === VERIFICACAO DE DEPENDENCIAS CONCLUIDA ===
    exit /b 0
)

if not exist "%SOURCE_TXT%" (
    echo [ERRO] Arquivo fonte nao encontrado: %SOURCE_TXT%
    exit /b 1
)

pushd "%SCRIPT_DIR%" >nul

echo ==================================================
echo [COMPILADOR] Processando arquivo: %SOURCE_TXT%
echo ==================================================

echo [1/4] Compilando via C# (.NET)...
"%DOTNET_CMD%" run -- "%SOURCE_TXT%"
if errorlevel 1 (
    echo [ERRO] Falha na compilacao C#.
    popd >nul
    exit /b 1
)

echo [2/4] Montando com NASM...
"%NASM_CMD%" -f win64 output.asm -o programa.obj
if errorlevel 1 (
    echo [ERRO] Falha na montagem com NASM.
    popd >nul
    exit /b 1
)

echo [3/4] Vinculando com GCC...
"%GCC_CMD%" -m64 -nostdlib -Wl,-e,main -Wl,--subsystem,console programa.obj -lkernel32 -o programa.exe
if errorlevel 1 (
    echo [ERRO] Falha na vinculacao com GCC.
    popd >nul
    exit /b 1
)

echo [4/4] Executando programa.exe:
programa.exe
if errorlevel 1 (
    echo [ERRO] programa.exe encerrou com erro.
    popd >nul
    exit /b 1
)

popd >nul
echo.
echo === CONCLUIDO COM SUCESSO ===
exit /b 0

REM =====================================================================
REM Sub-rotinas de verificacao e instalacao automatica de dependencias
REM =====================================================================

:ENSURE_DOTNET
set "DOTNET_CMD="
call :FIND_DOTNET
if defined DOTNET_CMD (
    "%DOTNET_CMD%" --list-sdks 2>nul | findstr /B "10." >nul
    if not errorlevel 1 exit /b 0
    echo [AVISO] .NET encontrado, mas o SDK 10.0 nao esta instalado.
) else (
    echo [AVISO] .NET SDK 10.0 nao encontrado.
)

call :CHECK_WINGET
if errorlevel 1 (
    echo [ERRO] Instale o .NET 10 SDK manualmente: https://dotnet.microsoft.com/download/dotnet/10.0
    exit /b 1
)

echo [INSTALANDO] .NET 10 SDK via winget...
winget install --id Microsoft.DotNet.SDK.10 -e --source winget --accept-package-agreements --accept-source-agreements
if errorlevel 1 (
    echo [ERRO] Falha ao instalar o .NET 10 SDK via winget.
    exit /b 1
)

call :FIND_DOTNET
if not defined DOTNET_CMD (
    echo [ERRO] .NET 10 SDK instalado, mas nao localizado. Reabra o terminal e tente novamente.
    exit /b 1
)
exit /b 0

:FIND_DOTNET
for /f "delims=" %%P in ('where dotnet 2^>nul') do (
    if not defined DOTNET_CMD set "DOTNET_CMD=%%P"
)
if not defined DOTNET_CMD if exist "%ProgramFiles%\dotnet\dotnet.exe" (
    set "DOTNET_CMD=%ProgramFiles%\dotnet\dotnet.exe"
    set "PATH=%ProgramFiles%\dotnet;%PATH%"
)
exit /b 0

:ENSURE_NASM
set "NASM_CMD="
call :FIND_NASM
if defined NASM_CMD exit /b 0

echo [AVISO] NASM nao encontrado.
call :CHECK_WINGET
if errorlevel 1 (
    echo [ERRO] Instale o NASM manualmente: https://www.nasm.us/
    exit /b 1
)

echo [INSTALANDO] NASM via winget...
winget install --id NASM.NASM -e --source winget --accept-package-agreements --accept-source-agreements
if errorlevel 1 (
    echo [ERRO] Falha ao instalar o NASM via winget.
    exit /b 1
)

call :FIND_NASM
if not defined NASM_CMD (
    echo [ERRO] NASM instalado, mas nao localizado. Reabra o terminal e tente novamente.
    exit /b 1
)
exit /b 0

:FIND_NASM
for /f "delims=" %%P in ('where nasm 2^>nul') do (
    if not defined NASM_CMD set "NASM_CMD=%%P"
)
if not defined NASM_CMD if exist "%LOCALAPPDATA%\bin\NASM\nasm.exe" set "NASM_CMD=%LOCALAPPDATA%\bin\NASM\nasm.exe"
if not defined NASM_CMD if exist "%ProgramFiles%\NASM\nasm.exe" set "NASM_CMD=%ProgramFiles%\NASM\nasm.exe"
if not defined NASM_CMD if exist "%ProgramFiles(x86)%\NASM\nasm.exe" set "NASM_CMD=%ProgramFiles(x86)%\NASM\nasm.exe"
if not defined NASM_CMD if exist "C:\msys64\ucrt64\bin\nasm.exe" set "NASM_CMD=C:\msys64\ucrt64\bin\nasm.exe"
exit /b 0

:ENSURE_GCC
set "GCC_CMD="
call :FIND_GCC
if defined GCC_CMD exit /b 0

echo [AVISO] GCC (MinGW-w64) nao encontrado.

if exist "C:\msys64\usr\bin\pacman.exe" (
    echo [INSTALANDO] GCC via MSYS2 pacman (mingw-w64-ucrt-x86_64-gcc)...
    "C:\msys64\usr\bin\pacman.exe" -S --noconfirm --needed mingw-w64-ucrt-x86_64-gcc
    if not errorlevel 1 (
        call :FIND_GCC
        if defined GCC_CMD exit /b 0
    )
)

call :CHECK_WINGET
if errorlevel 1 (
    echo [ERRO] Instale o GCC (MinGW-w64 / MSYS2 UCRT64) manualmente: https://www.msys2.org/
    exit /b 1
)

echo [INSTALANDO] MinGW-w64 (WinLibs GCC UCRT) via winget...
winget install --id BrechtSanders.WinLibs.POSIX.UCRT -e --source winget --accept-package-agreements --accept-source-agreements
if errorlevel 1 (
    echo [ERRO] Falha ao instalar o GCC via winget.
    exit /b 1
)

call :FIND_GCC
if not defined GCC_CMD (
    echo [ERRO] GCC instalado, mas nao localizado no PATH atual. Reabra o terminal e tente novamente.
    exit /b 1
)
exit /b 0

:FIND_GCC
if exist "C:\msys64\ucrt64\bin\gcc.exe" (
    set "PATH=C:\msys64\ucrt64\bin;%PATH%"
    set "GCC_CMD=C:\msys64\ucrt64\bin\gcc.exe"
    exit /b 0
)
if exist "C:\msys64\mingw64\bin\gcc.exe" (
    set "PATH=C:\msys64\mingw64\bin;%PATH%"
    set "GCC_CMD=C:\msys64\mingw64\bin\gcc.exe"
    exit /b 0
)
for /f "delims=" %%P in ('where gcc 2^>nul') do (
    if not defined GCC_CMD set "GCC_CMD=%%P"
)
if not defined GCC_CMD if exist "%LOCALAPPDATA%\Microsoft\WinGet\Links\gcc.exe" (
    set "PATH=%LOCALAPPDATA%\Microsoft\WinGet\Links;%PATH%"
    set "GCC_CMD=%LOCALAPPDATA%\Microsoft\WinGet\Links\gcc.exe"
)
exit /b 0

:CHECK_WINGET
where winget >nul 2>&1
if errorlevel 1 (
    echo [ERRO] winget nao esta disponivel neste sistema para instalacao automatica.
    exit /b 1
)
exit /b 0
