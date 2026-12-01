@echo off
setlocal

set NASM="C:\Users\sogge\AppData\Local\bin\NASM\nasm.exe"
set PATH=C:\msys64\ucrt64\bin;%PATH%

echo ==================================================
echo [TESTE 1] Aritmetica (tests/teste_aritmetica.txt)
echo ==================================================
dotnet run tests/teste_aritmetica.txt
%NASM% -f win64 output.asm -o programa.obj
gcc -m64 -nostdlib -Wl,-e,main -Wl,--subsystem,console programa.obj -lkernel32 -o programa.exe
programa.exe
echo.

echo ==================================================
echo [TESTE 2] Atribuicao (tests/teste_atribuicao.txt)
echo ==================================================
dotnet run tests/teste_atribuicao.txt
%NASM% -f win64 output.asm -o programa.obj
gcc -m64 -nostdlib -Wl,-e,main -Wl,--subsystem,console programa.obj -lkernel32 -o programa.exe
programa.exe
echo.

echo === TODOS OS TESTES CONCLUIDOS ===
pause
