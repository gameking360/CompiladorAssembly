using System;
using System.Collections.Generic;
using System.Text;
using Compilador.Constantes;

namespace Compilador.Tokens
{
    public class Token
    {
        private int tokenType;
        private string lexeme;

        private Stack<Token> pilha;
        
        private Queue<Token> fila;

        public Token(int tokenType, string lexeme)
        {
            this.tokenType = tokenType;
            this.lexeme = lexeme;
            this.pilha = new Stack<Token>();
            this.fila = new Queue<Token>();

        }


        public string GetLexeme()
        {
            return this.lexeme;
        }

        public int GetTokenType()
        {
            return this.tokenType;
        }

        public Tipos GetTipoToken()
        {
            var tipo = GetTokenType();
            switch (tipo)
            {
                case (int)CodigosEnum.CODIGO_LITERAL_INT:
                    return Tipos.INT;
                case (int)CodigosEnum.CODIGO_LITERAL_BOOL:
                    return Tipos.BOOL;
                case (int)CodigosEnum.CODIGO_LITERAL_STRING:
                    return Tipos.STRING;
                case (int)CodigosEnum.CODIGO_LITERAL_DECIMAL:
                    return Tipos.DECIMAL;
                default:
                    throw new InvalidOperationException("Token não é um token de tipo");

            }

        }

        public static int GetTokenTypeByLexeme(string lexeme)
        {
            if (Constants.TOKENS_RESERVADOS.ContainsKey(lexeme))
            {
                return Constants.TOKENS_RESERVADOS[lexeme];
            }
            
            else if(int.TryParse(lexeme, out _))
            {
                return (int)CodigosEnum.CODIGO_LITERAL_INT; // Integer literal
            }
            else if (lexeme.StartsWith("\"") && lexeme.EndsWith("\""))
            {
                return (int)CodigosEnum.CODIGO_LITERAL_STRING; // String literal
            }
            else if(decimal.TryParse(lexeme, out _))
            {
                return (int)CodigosEnum.CODIGO_LITERAL_DECIMAL; // Decimal literal
            }
            else if (lexeme == "true" || lexeme == "false")
            {
                return (int)CodigosEnum.CODIGO_LITERAL_BOOL; // Boolean literal
            }
            return (int)CodigosEnum.CODIGO_IDENTIFIER; // Identifier
        }
    
        public void Push(Token token)
        {
            this.pilha.Push(token);
        }


        public bool IsEmpty()
        {
            return this.pilha.Count == 0;
        }

        public bool IsQueueEmpty()
        {
            return this.fila.Count == 0;
        }

        public Token Pop()
        {
            return this.pilha.Pop();
            
        }


        /// <summary>
        /// Adiciona um item na fila
        /// </summary>
        /// <param name="token"></param>
        public void Enqueue(Token token)
        {
            this.fila.Enqueue(token);
        }



        /// <summary>
        /// Retira um item da fila e o retorna. Se a fila estiver vazia, lança uma exceção.
        /// </summary>
        /// <returns></returns>
        public Token Dequeue()
        {
            return this.fila.Dequeue();
        }

        public List<Token> GetQueueCopy()
        {
            return new List<Token>(this.fila);
        }

        public void MostrarCodigos()
        {
            Console.WriteLine($"Token: {this.lexeme} | Tipo: {this.tokenType} - PILHA");
            foreach (var token in this.pilha)
            {
                token.MostrarCodigos();
            }
        }
    }
}
