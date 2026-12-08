#include <errno.h>
#include <stdlib.h>
#include <string.h>
#include "parser.h"

/* A ordem das declarações é preservada na AST. A tabela indexa seus nós. */
typedef struct Symbol Symbol;
struct Symbol {
    const Node *declaration;
    Symbol *next;
};

enum { BUCKETS = 127 };
typedef struct { Symbol *buckets[BUCKETS]; } Symbols;

static unsigned bucket(const char *name)
{
    unsigned hash = 0;
    for (; *name; ++name)
        hash = hash * 31u + (unsigned char)*name;
    return hash % BUCKETS;
}

static const Node *lookup(const Symbols *symbols, const char *name)
{
    for (Symbol *symbol = symbols->buckets[bucket(name)]; symbol; symbol = symbol->next)
        if (strcmp(symbol->declaration->text, name) == 0)
            return symbol->declaration;
    return NULL;
}

static void error_at(const Node *n, const char *message)
{
    diagnostic(n->line, n->column, "semântico", message);
}

static void named_error(const Node *n, const char *message)
{
    char buffer[128];
    snprintf(buffer, sizeof(buffer), "%s '%s'", message, n->text);
    error_at(n, buffer);
}

static void register_declarations(Symbols *symbols, const Node *declaration)
{
    for (; declaration; declaration = declaration->next) {
        if (declaration->left) {
            errno = 0;
            unsigned long long size = strtoull(declaration->left->text, NULL, 10);
            if (errno == ERANGE || size == 0)
                error_at(declaration->left, "dimensão do vetor deve ser um inteiro positivo representável");
            declaration->left->type = INTEGER;
        }
        if (lookup(symbols, declaration->text)) {
            named_error(declaration, "variável redeclarada:");
            continue;
        }
        Symbol *entry = malloc(sizeof(*entry));
        if (!entry) {
            fputs("Memória insuficiente.\n", stderr);
            exit(EXIT_FAILURE);
        }
        unsigned index = bucket(declaration->text);
        *entry = (Symbol){declaration, symbols->buckets[index]};
        symbols->buckets[index] = entry;
    }
}

static Type expression(const Symbols *symbols, Node *n);

static Type reference(const Symbols *symbols, Node *n)
{
    Type index = n->left ? expression(symbols, n->left) : INVALID;
    const Node *declaration = lookup(symbols, n->text);
    if (!declaration) {
        named_error(n, "variável não declarada:");
        return INVALID;
    }
    n->declaration = declaration;
    Type type = declaration->type;
    int array = type == INT_ARRAY || type == REAL_ARRAY;
    if (array && !n->left) {
        named_error(n, "vetor exige índice:");
        return INVALID;
    }
    if (!array && n->left) {
        named_error(n, "variável escalar não aceita índice:");
        return INVALID;
    }
    if (!array)
        return type;
    if (index == INVALID)
        return INVALID;
    if (index != INTEGER) {
        error_at(n->left, "índice do vetor deve ser inteiro");
        return INVALID;
    }
    return type == INT_ARRAY ? INTEGER : REAL_NUMBER;
}

static Type binary(Node *n, Type left, Type right)
{
    if (left == INVALID || right == INVALID)
        return INVALID;
    switch (n->op) {
    case OU: case EE: case MA: case ME: case IG:
        return BOOLEAN;
    case '%':
        if (left != INTEGER || right != INTEGER) {
            error_at(n, "o operador % exige dois operandos inteiros");
            return INVALID;
        }
        return INTEGER;
    default:
        return left == REAL_NUMBER || right == REAL_NUMBER ? REAL_NUMBER : INTEGER;
    }
}

static Type expression(const Symbols *symbols, Node *n)
{
    switch (n->kind) {
    case REF: n->type = reference(symbols, n); break;
    case INT_LITERAL: n->type = INTEGER; break;
    case REAL_LITERAL: n->type = REAL_NUMBER; break;
    case NOT: n->type = expression(symbols, n->left); break;
    case BINARY: {
        Type left = expression(symbols, n->left);
        Type right = expression(symbols, n->right);
        n->type = binary(n, left, right);
        break;
    }
    default: break;
    }
    return n->type;
}

static void commands(const Symbols *symbols, Node *n)
{
    for (; n; n = n->next) {
        switch (n->kind) {
        case ASSIGN: {
            Type target = expression(symbols, n->left);
            Type value = expression(symbols, n->right);
            if (target == INTEGER && value == REAL_NUMBER)
                error_at(n, "atribuição de real a inteiro");
            break;
        }
        case READ: case WRITE:
            for (Node *argument = n->left; argument; argument = argument->next)
                if (argument->kind == REF)
                    expression(symbols, argument);
            break;
        case IF: case LOOP:
            expression(symbols, n->left);
            commands(symbols, n->body);
            commands(symbols, n->otherwise);
            break;
        default: break;
        }
    }
}

void analyze(Node *root)
{
    Symbols symbols = {0};
    register_declarations(&symbols, root->left);
    commands(&symbols, root->right);
    for (unsigned i = 0; i < BUCKETS; ++i) {
        Symbol *entry = symbols.buckets[i];
        while (entry) {
            Symbol *next = entry->next;
            free(entry);
            entry = next;
        }
    }
}
