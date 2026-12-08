#include <stddef.h>
#include <stdlib.h>
#include <string.h>
#include "parser.h"

typedef struct Allocation Allocation;
struct Allocation {
    Allocation *next;
    max_align_t alignment;
};

static Allocation *allocations;
static const char *filename;
unsigned errors;
Node *program;

extern FILE *yyin;
extern char *yytext;
extern int yyleng;
extern const char *token_name;
int yylex(void);
int yylex_destroy(void);

static void *allocate(size_t bytes)
{
    Allocation *allocation = malloc(sizeof(*allocation) + bytes);
    if (!allocation) {
        fputs("Memória insuficiente.\n", stderr);
        exit(EXIT_FAILURE);
    }
    allocation->next = allocations;
    allocations = allocation;
    return allocation + 1;
}

char *copy_text(const char *text, size_t length)
{
    char *copy = allocate(length + 1);
    memcpy(copy, text, length);
    copy[length] = '\0';
    return copy;
}

Node *node(Kind kind, int line, int column, Node *left, Node *right)
{
    Node *value = allocate(sizeof(*value));
    *value = (Node){.kind = kind, .line = line, .column = column,
                    .left = left, .right = right};
    return value;
}

Nodes append(Nodes list, Node *item)
{
    if (!item)
        return list;
    item->next = NULL;
    if (list.last)
        list.last->next = item;
    else
        list.first = item;
    list.last = item;
    return list;
}

void diagnostic(int line, int column, const char *phase, const char *message)
{
    fprintf(stderr, "%s:%d:%d: erro %s: %s\n", filename, line, column, phase, message);
    ++errors;
}

static void dump_tokens(void)
{
    int token;
    while ((token = yylex()) != 0) {
        if (token == INVALID_TOKEN)
            continue;
        printf("%d:%d\t%s\t", yylloc.first_line, yylloc.first_column, token_name);
        for (int i = 0; i < yyleng; ++i) {
            switch (yytext[i]) {
            case '\n': fputs("\\n", stdout); break;
            case '\r': fputs("\\r", stdout); break;
            case '\t': fputs("\\t", stdout); break;
            case '\\': fputs("\\\\", stdout); break;
            default: putchar((unsigned char)yytext[i]); break;
            }
        }
        putchar('\n');
    }
}

int main(int argc, char **argv)
{
    int tokens = argc == 3 && strcmp(argv[1], "--tokens") == 0;
    if ((!tokens && argc != 2) || strcmp(argv[argc - 1], "--tokens") == 0) {
        fputs("Uso: alg26 [--tokens] entrada.alg\n", stderr);
        return EXIT_FAILURE;
    }
    filename = argv[argc - 1];
    yyin = fopen(filename, "rb");
    if (!yyin) {
        perror(filename);
        return EXIT_FAILURE;
    }

    int parse_status = 0;
    if (tokens)
        dump_tokens();
    else {
        parse_status = yyparse();
        if (!parse_status && !errors)
            analyze(program);
    }

    if (ferror(yyin)) {
        perror(filename);
        ++errors;
    }
    if (tokens && fflush(stdout) == EOF) {
        perror("stdout");
        ++errors;
    }
    fclose(yyin);
    yylex_destroy();
    while (allocations) {
        Allocation *allocation = allocations;
        allocations = allocation->next;
        free(allocation);
    }
    return parse_status || errors ? EXIT_FAILURE : EXIT_SUCCESS;
}
