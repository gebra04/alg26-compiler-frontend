PROGRAMA {fatorial_exemplo}
    { Declarações }
    INTEIRO arg, fat.
    { Algoritmo }
    LEIA arg.
    fat := 1.
    SE arg MA 0 ENTAO
        FACA
            fat := fat * arg.
            arg := arg - 1.
        ENQUANTO arg MA 1
    FIMSE
    ESCREVA 'fatorial = ', fat.
FIMPROG
