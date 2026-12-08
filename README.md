# Front-end Alg26

Projeto da segunda avaliação prática de Compiladores (CTCO06). O programa lê
um arquivo Alg26, identifica os tokens com Flex e monta uma árvore sintática
com Bison. A análise semântica usa a tabela de símbolos para verificar
declarações, tipos e índices de vetores.

## Como usar

Você precisa de um compilador C11, GNU Make 4.3 ou superior, Flex e GNU Bison 3.8.

```sh
make
./alg26 exemplos/fatorial.alg
./alg26 exemplos/pesquisa.alg
./alg26 --tokens exemplos/fatorial.alg > fatorial.tokens
make check
```

O modo padrão valida o arquivo. Se houver erro, a mensagem indica a linha, a
coluna e a etapa em que ele ocorreu. O modo `--tokens` gera uma listagem como
a de `exemplos/fatorial.tokens`. O alvo `make check` testa os exemplos e
confere o tratamento de erros léxicos, sintáticos e semânticos.

## Convenções da linguagem

- O primeiro comentário após `PROGRAMA` guarda seu nome. Os demais comentários entre chaves são ignorados.
- Nomes de variáveis usam até sete caracteres, começam com letra minúscula e podem conter dígitos. As declarações vêm antes dos comandos.
- Os blocos aceitam vários comandos. A repetição aceita `FACA` ou `FAÇA`. Mensagens de `ESCREVA` usam aspas simples ou duplas retas e têm até 64 caracteres.
- Literais reais usam vírgula decimal. A divisão entre inteiros tem tipo inteiro. O operador `%` exige inteiros e tem a precedência de `*` e `/`. A precedência booleana é `NAO`, `EE`, `OU`.
- Vetores têm dimensão literal positiva e índice inteiro. A atribuição permite converter um inteiro em real.
