CC ?= cc
BISON ?= bison
FLEX ?= flex
CFLAGS ?= -std=c11 -O2 -Wall -Wextra -Wpedantic

alg26: main.o semantic.o parser.o lexer.o
	$(CC) $(LDFLAGS) -o $@ $^ $(LDLIBS)

parser.c parser.h &: parser.y
	$(BISON) -Wall --defines=parser.h -o parser.c parser.y

lexer.c: lexer.l parser.h
	$(FLEX) -o $@ lexer.l

main.o semantic.o parser.o lexer.o: alg26.h parser.h

clean:
	rm -f alg26 *.o parser.c parser.h lexer.c

.PHONY: clean

check: alg26
	sh tests/check.sh

.PHONY: check
