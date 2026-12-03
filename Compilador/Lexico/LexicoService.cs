using System.Text;
using Compilador.Constantes;
using Compilador.Tokens;

namespace Compilador.Lexico
{
    internal ref struct LexicoService
    {
        private ReadOnlySpan<char> Input;
        private int Position;

        public LexicoService()
        {
            this.Position = 0;
        }

        public void SetInput(string input)
        {
            this.Input = input.AsSpan();
        }


        public Token GetProximoToken()
        {
            EscanearEspacosEmBranco();

            if (!TemEntrada())
                return null;

            var atual = this.Input[Position++];

            // Literal string
            if (atual == '"')
            {
                StringBuilder sbStr = new StringBuilder();
                sbStr.Append(atual);

                while (TemEntrada() && this.Input[Position] != '"')
                {
                    sbStr.Append(this.Input[Position++]);
                }

                if (TemEntrada() && this.Input[Position] == '"')
                {
                    sbStr.Append(this.Input[Position++]);
                }

                return GetToken(sbStr.ToString());
            }

            // Delimitadores de 1 caractere
            if (atual == ';' || atual == '(' || atual == ')' || atual == '{' || atual == '}')
            {
                return GetToken(atual.ToString());
            }

            // Operadores de 2 caracteres (==, !=)
            if ((atual == '=' || atual == '!') && TemEntrada() && this.Input[Position] == '=')
            {
                Position++;
                return GetToken($"{atual}=");
            }

            // Operadores de 1 caractere
            if (atual == '+' || atual == '-' || atual == '*' || atual == '/' || atual == '%' ||
                atual == '=' || atual == '<' || atual == '>')
            {
                return GetToken(atual.ToString());
            }

            // Literais numéricos (int ou decimal)
            if (char.IsDigit(atual))
            {
                StringBuilder sbNum = new StringBuilder();
                sbNum.Append(atual);

                while (TemEntrada() && (char.IsDigit(this.Input[Position]) || this.Input[Position] == '.'))
                {
                    sbNum.Append(this.Input[Position++]);
                }

                return GetToken(sbNum.ToString());
            }

            // Identificadores e palavras reservadas (lê palavra completa respeitando fronteiras)
            StringBuilder sb = new StringBuilder();
            sb.Append(atual);

            while (TemEntrada() && (char.IsLetterOrDigit(this.Input[Position]) || this.Input[Position] == '_'))
            {
                sb.Append(this.Input[Position++]);
            }

            var lexeme = sb.ToString();
            var token = GetToken(lexeme);

            if (Constants.TOKENS_RESERVADOS.ContainsKey(lexeme))
            {
                if (token.GetTokenType() == (int)CodigosEnum.CODIGO_FUNC)
                {
                    EscanearEspacosEmBranco();
                    var proximo = GetProximoToken();
                    if (proximo != null)
                    {
                        token.Enqueue(proximo);
                    }
                    return token;
                }

                if (Constants.NECESSITA_PARENTESES.IndexOf(token.GetLexeme()) >= 0)
                {
                    return ProcessarParenteses(token);
                }
            }

            return token;
        }

        private Token ProcessarParenteses(Token token)
        {
            EscanearEspacosEmBranco();
            if (TemEntrada() && this.Input[Position] == '(')
            {
                Position++;
            }

            int profundidade = 1;
            while (TemEntrada())
            {
                EscanearEspacosEmBranco();
                if (!TemEntrada()) break;

                if (this.Input[Position] == '(')
                {
                    profundidade++;
                    Position++;
                    token.Enqueue(GetToken("("));
                    continue;
                }

                if (this.Input[Position] == ')')
                {
                    Position++;
                    profundidade--;
                    if (profundidade == 0) break;
                    token.Enqueue(GetToken(")"));
                    continue;
                }

                var proximo = GetProximoToken();
                if (proximo == null) break;
                token.Enqueue(proximo);
            }
            return token;
        }

        


        private Token GetToken( string lexeme)
        {
            return new Token(Token.GetTokenTypeByLexeme(lexeme), lexeme);
        }
        private bool TemEntrada() => (Position) < (Input.Length);
        
        public void EscanearEspacosEmBranco()
        {
            while (TemEntrada() && char.IsWhiteSpace(this.Input[this.Position])) this.Position++; 
        }
    }
}
