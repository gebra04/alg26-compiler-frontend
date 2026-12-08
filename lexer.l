%option noyywrap noinput nounput never-interactive nodefault
%x HEADER
%{
#include <string.h>
#include "parser.h"

static int line = 1, column = 1;
const char *token_name;

#define YY_USER_ACTION locate(yytext, yyleng);
#define TOKEN(name) do { token_name = #name; return name; } while (0)

static void locate(const char *text, int length)
{
    yylloc.first_line = line;
    yylloc.first_column = column;
    for (int i = 0; i < length; ++i) {
        if (text[i] == '\n') {
            ++line;
            column = 1;
        } else if (((unsigned char)text[i] & 0xc0) != 0x80) {
            ++column;
        }
    }
    yylloc.last_line = line;
    yylloc.last_column = column;
}

static int invalid(const char *message)
{
    diagnostic(yylloc.first_line, yylloc.first_column, "léxico", message);
    TOKEN(INVALID_TOKEN);
}

static int quoted(const char *text, size_t length)
{
    size_t characters = 0;
    for (size_t i = 1; i + 1 < length; ++i)
        if (((unsigned char)text[i] & 0xc0) != 0x80)
            ++characters;
    if (characters > 64)
        return invalid("mensagem com mais de 64 caracteres");
    yylval.text = copy_text(text + 1, length - 2);
    TOKEN(TEXT);
}
%}
%%
<INITIAL,HEADER>[ \t\r\n]+    ;
"PROGRAMA"                   { BEGIN(HEADER); TOKEN(PROGRAMA); }
<HEADER>"{"[^}]*"}"          {
    BEGIN(INITIAL);
    if (strspn(yytext + 1, " \t\r\n") == (size_t)yyleng - 2)
        return invalid("nome do programa vazio");
    yylval.text = copy_text(yytext + 1, yyleng - 2);
    TOKEN(NAME);
}
"{"[^}]*"}"                  ;
<INITIAL,HEADER>"{"[^}]*     { BEGIN(INITIAL); return invalid("comentário sem fechamento"); }
<HEADER>.                    { BEGIN(INITIAL); return invalid("esperado o nome do programa entre chaves"); }
<HEADER><<EOF>>              {
    BEGIN(INITIAL);
    locate("", 0);
    return invalid("esperado o nome do programa entre chaves");
}
<<EOF>>                      { locate("", 0); return 0; }
"FIMPROG"                    { TOKEN(FIMPROG); }
"INTEIRO"                    { TOKEN(INTEIRO); }
"REAL"                       { TOKEN(REAL); }
"LISTAINT"                   { TOKEN(LISTAINT); }
"LISTAREAL"                  { TOKEN(LISTAREAL); }
"LEIA"                       { TOKEN(LEIA); }
"ESCREVA"                    { TOKEN(ESCREVA); }
"SE"                        { TOKEN(SE); }
"ENTAO"                      { TOKEN(ENTAO); }
"SENAO"                      { TOKEN(SENAO); }
"FIMSE"                      { TOKEN(FIMSE); }
"FACA"|"FAÇA"                { TOKEN(FACA); }
"ENQUANTO"                   { TOKEN(ENQUANTO); }
"MA"                        { TOKEN(MA); }
"ME"                        { TOKEN(ME); }
"IG"                        { TOKEN(IG); }
"OU"                        { TOKEN(OU); }
"EE"                        { TOKEN(EE); }
"NAO"                       { TOKEN(NAO); }
":="                        { TOKEN(ATRIB); }
[a-z][a-z0-9]{0,6}          { yylval.text = copy_text(yytext, yyleng); TOKEN(ID); }
[a-zA-Z][a-zA-Z0-9_]*       { return invalid("identificador ou palavra reservada inválida"); }
[0-9]+,[0-9]+               { yylval.text = copy_text(yytext, yyleng); TOKEN(REALNUM); }
[0-9]+                      { yylval.text = copy_text(yytext, yyleng); TOKEN(INT); }
\"[^\"\r\n]*\"              { return quoted(yytext, yyleng); }
\'[^\'\r\n]*\'              { return quoted(yytext, yyleng); }
\"[^\"\r\n]*|\'[^\'\r\n]*    { return invalid("mensagem sem fechamento"); }
[-+*/%.,()\[\]]             { token_name = "SÍMBOLO"; return (unsigned char)yytext[0]; }
.                            { return invalid("caractere inválido"); }
%%
