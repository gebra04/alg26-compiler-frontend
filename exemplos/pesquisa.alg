PROGRAMA {pesquisa o X na lista}
    INTEIRO n, x, posicao, achei.
    LISTAINT a[20].
    ESCREVA 'quantos números vai armazenar na lista?'.
    LEIA n.
    posicao := 0.
    FACA
        ESCREVA 'digite o próximo número da lista: '.
        posicao := posicao + 1.
        LEIA a[posicao].
    ENQUANTO posicao ME n
    ESCREVA "digite o número para pesquisar na lista".
    LEIA x.
    posicao := 0.
    achei := 0.
    FAÇA
        SE a[posicao] IG x ENTAO
            achei := posicao.
            posicao := n.
        SENAO
            posicao := posicao + 1.
        FIMSE
    ENQUANTO posicao ME n
    SE achei MA 0 ENTAO
        ESCREVA 'x = ', x, "é o", achei, " numero da lista".
    SENAO
        ESCREVA 'x =', x, "não foi encontrado na lista".
    FIMSE
FIMPROG
