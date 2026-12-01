using Compilador;

string caminhoArquivo;

if (args.Length == 0)
{
    if (File.Exists("tests/teste_geral.txt"))
    {
        caminhoArquivo = "tests/teste_geral.txt";
    }
    else
    {
        Console.WriteLine("Uso: dotnet run -- <caminho_do_codigo.txt>");
        Environment.Exit(1);
        return;
    }
}
else
{
    caminhoArquivo = args[0];
}

string conteudo = await FileService.LerArquivo(caminhoArquivo);
Compilador.Compilador compilador = new Compilador.Compilador();
compilador.Compilar(conteudo);
