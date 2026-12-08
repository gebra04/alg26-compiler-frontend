#!/bin/sh
set -eu
export LC_ALL=C
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

./alg26 exemplos/fatorial.alg
./alg26 exemplos/pesquisa.alg
./alg26 --tokens exemplos/fatorial.alg > "$tmp/fatorial.tokens"
diff -u exemplos/fatorial.tokens "$tmp/fatorial.tokens"

cat > "$tmp/expressoes.alg" <<'ALG'
PROGRAMA {expressões}
    REAL r.
    LISTAREAL v[2].
    INTEIRO i.
    i := 2 + 3 * 5 % 2.
    r := 3,14 + i / 2.
    v[i - 1] := r.
    SE NAO ((i + 1) MA 2) OU i ME 1 EE i IG 0 ENTAO
        LEIA v[0], i.
        ESCREVA "teste", r.
    FIMSE
FIMPROG
ALG
./alg26 "$tmp/expressoes.alg"

cat > "$tmp/semantico.alg" <<'ALG'
PROGRAMA {erros independentes}
    INTEIRO i, i.
    LISTAINT a[0].
    i := 1,5.
    i := 1 % 2,5.
    LEIA ausente, a, i[0], a[1,5].
FIMPROG
ALG
cat > "$tmp/sintatico.alg" <<'ALG'
PROGRAMA {comandos inválidos}
    INTEIRO i.
    i := .
    ESCREVA .
FIMPROG
ALG
cat > "$tmp/lexico.alg" <<'ALG'
PROGRAMA {caractere inválido}
    @
    ESCREVA 'sem fechamento
    LEIA i.
FIMPROG
ALG

reject() {
    if ./alg26 "$tmp/$1.alg" 2> "$tmp/$1.err"; then
        echo "Entrada inválida aceita: $1" >&2
        exit 1
    fi
}

reject semantico
test "$(grep -c 'erro semântico' "$tmp/semantico.err")" -eq 8
grep -q ':4:5: erro semântico' "$tmp/semantico.err"
reject sintatico
test "$(grep -c 'erro sintático' "$tmp/sintatico.err")" -eq 2
if ./alg26 --tokens "$tmp/lexico.alg" > "$tmp/lexico.tokens" 2> "$tmp/lexico.err"; then
    echo "Erro léxico não sinalizado" >&2
    exit 1
fi
test "$(grep -c 'erro léxico' "$tmp/lexico.err")" -eq 2
grep -q 'LEIA' "$tmp/lexico.tokens"
