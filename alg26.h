#ifndef ALG26_H
#define ALG26_H
#include <stdio.h>

typedef enum { PROGRAM, DECL, ASSIGN, READ, WRITE, IF, LOOP, REF,
               INT_LITERAL, REAL_LITERAL, STRING, BINARY, NOT } Kind;
typedef enum { INVALID, INTEGER, REAL_NUMBER, INT_ARRAY, REAL_ARRAY, BOOLEAN } Type;

typedef struct Node Node;
struct Node {
    Kind kind;
    Type type;
    int line, column, op;
    const char *text;
    Node *left, *right, *body, *otherwise, *next;
    const Node *declaration;
};

typedef struct { Node *first, *last; } Nodes;

extern Node *program;
extern unsigned errors;
Node *node(Kind kind, int line, int column, Node *left, Node *right);
Nodes append(Nodes list, Node *item);
char *copy_text(const char *text, size_t length);
void diagnostic(int line, int column, const char *phase, const char *message);
void analyze(Node *root);
#endif
