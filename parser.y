%code requires {
#include "alg26.h"
}
%code {
int yylex(void);
void yyerror(const char *message);
#define NEW(kind, loc, left, right) node(kind, (loc).first_line, (loc).first_column, left, right)
}
%define parse.error detailed
%define parse.lac full
%locations
%expect 0
%union {
    char *text;
    Node *node;
    Nodes list;
}
%token PROGRAMA FIMPROG INTEIRO REAL LISTAINT LISTAREAL
%token LEIA ESCREVA SE ENTAO SENAO FIMSE FACA ENQUANTO
%token MA ME IG OU EE NAO ATRIB INVALID_TOKEN
%token <text> NAME ID INT REALNUM TEXT
%type <node> command ref output arithmetic condition comparison
%type <list> declarations ids arrays commands refs outputs
%left OU
%left EE
%precedence NAO
%left '+' '-'
%left '*' '/' '%'
%%
source: PROGRAMA NAME declarations commands FIMPROG {
    program = NEW(PROGRAM, @1, $3.first, $4.first);
    program->text = $2;
};
declarations: %empty { $$ = (Nodes){0}; }
    | declarations INTEIRO ids '.' {
        $$ = $1;
        for (Node *n = $3.first; n;) {
            Node *next = n->next;
            n->type = INTEGER;
            $$ = append($$, n);
            n = next;
        }
    }
    | declarations REAL ids '.' {
        $$ = $1;
        for (Node *n = $3.first; n;) {
            Node *next = n->next;
            n->type = REAL_NUMBER;
            $$ = append($$, n);
            n = next;
        }
    }
    | declarations LISTAINT arrays '.' {
        $$ = $1;
        for (Node *n = $3.first; n;) {
            Node *next = n->next;
            n->type = INT_ARRAY;
            $$ = append($$, n);
            n = next;
        }
    }
    | declarations LISTAREAL arrays '.' {
        $$ = $1;
        for (Node *n = $3.first; n;) {
            Node *next = n->next;
            n->type = REAL_ARRAY;
            $$ = append($$, n);
            n = next;
        }
    }
;
ids: ID { Node *n = NEW(DECL, @1, NULL, NULL); n->text = $1; $$ = append((Nodes){0}, n); }
   | ids ',' ID { Node *n = NEW(DECL, @3, NULL, NULL); n->text = $3; $$ = append($1, n); }
;
arrays: ID '[' INT ']' {
        Node *size = NEW(INT_LITERAL, @3, NULL, NULL); size->text = $3;
        Node *n = NEW(DECL, @1, size, NULL); n->text = $1; $$ = append((Nodes){0}, n);
    }
    | arrays ',' ID '[' INT ']' {
        Node *size = NEW(INT_LITERAL, @5, NULL, NULL); size->text = $5;
        Node *n = NEW(DECL, @3, size, NULL); n->text = $3; $$ = append($1, n);
    }
;
commands: command { $$ = append((Nodes){0}, $1); }
    | commands command { $$ = append($1, $2); }
;
command: ref ATRIB arithmetic '.' { $$ = NEW(ASSIGN, @1, $1, $3); }
    | LEIA refs '.' { $$ = NEW(READ, @1, $2.first, NULL); }
    | ESCREVA outputs '.' { $$ = NEW(WRITE, @1, $2.first, NULL); }
    | SE condition ENTAO commands FIMSE {
        $$ = NEW(IF, @1, $2, NULL); $$->body = $4.first;
    }
    | SE condition ENTAO commands SENAO commands FIMSE {
        $$ = NEW(IF, @1, $2, NULL); $$->body = $4.first; $$->otherwise = $6.first;
    }
    | SE error FIMSE { $$ = NULL; yyerrok; }
    | FACA commands ENQUANTO condition {
        $$ = NEW(LOOP, @1, $4, NULL); $$->body = $2.first;
    }
    | error '.' { $$ = NULL; yyerrok; }
;
refs: ref { $$ = append((Nodes){0}, $1); }
    | refs ',' ref { $$ = append($1, $3); }
;
outputs: output { $$ = append((Nodes){0}, $1); }
    | outputs ',' output { $$ = append($1, $3); }
;
output: ref
    | TEXT { $$ = NEW(STRING, @1, NULL, NULL); $$->text = $1; }
;
ref: ID { $$ = NEW(REF, @1, NULL, NULL); $$->text = $1; }
   | ID '[' arithmetic ']' { $$ = NEW(REF, @1, $3, NULL); $$->text = $1; }
;
arithmetic: ref
    | INT { $$ = NEW(INT_LITERAL, @1, NULL, NULL); $$->text = $1; }
    | REALNUM { $$ = NEW(REAL_LITERAL, @1, NULL, NULL); $$->text = $1; }
    | '(' arithmetic ')' { $$ = $2; }
    | arithmetic '+' arithmetic { $$ = NEW(BINARY, @2, $1, $3); $$->op = '+'; }
    | arithmetic '-' arithmetic { $$ = NEW(BINARY, @2, $1, $3); $$->op = '-'; }
    | arithmetic '*' arithmetic { $$ = NEW(BINARY, @2, $1, $3); $$->op = '*'; }
    | arithmetic '/' arithmetic { $$ = NEW(BINARY, @2, $1, $3); $$->op = '/'; }
    | arithmetic '%' arithmetic { $$ = NEW(BINARY, @2, $1, $3); $$->op = '%'; }
;
comparison: arithmetic MA arithmetic { $$ = NEW(BINARY, @2, $1, $3); $$->op = MA; }
    | arithmetic ME arithmetic { $$ = NEW(BINARY, @2, $1, $3); $$->op = ME; }
    | arithmetic IG arithmetic { $$ = NEW(BINARY, @2, $1, $3); $$->op = IG; }
;
condition: comparison
    | '(' condition ')' { $$ = $2; }
    | NAO condition { $$ = NEW(NOT, @1, $2, NULL); }
    | condition OU condition { $$ = NEW(BINARY, @2, $1, $3); $$->op = OU; }
    | condition EE condition { $$ = NEW(BINARY, @2, $1, $3); $$->op = EE; }
;
%%
void yyerror(const char *message)
{
    if (yychar != INVALID_TOKEN)
        diagnostic(yylloc.first_line, yylloc.first_column, "sintático", message);
}
