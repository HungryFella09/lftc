%{
#include <stdio.h>
#include <stdlib.h>

extern int line_nr;
extern int has_lexical_error;
extern int yylex(void);
extern FILE* yyin;

void yyerror(const char* s) {
    fprintf(stderr, "Eroare sintactica la linia %d: %s\n", line_nr, s);
}
%}

%token a b c d e f g h i j k l m n o p q r s t u v w x y z HASH


%start program

%%

program:
    a program a 
    | b program b
    | c program c
    | d program d
    | e program e
    | f program f
    | g program g
    | h program h
    | i program i
    | j program j
    | k program k
    | l program l
    | m program m
    | n program n
    | o program o
    | p program p
    | q program q
    | r program r
    | s program s
    | t program t
    | u program u
    | v program v
    | w program w
    | x program x
    | y program y
    | z program z
    | HASH
;

%%

int main(int argc, char** argv) {
    if (argc > 1) {
        FILE* file = fopen(argv[1], "r");
        if (!file) {
            perror("Eroare la deschiderea fisierului");
            return 1;
        }
        yyin = file;
    }

    int parse_result = yyparse();

    if (parse_result == 0 && !has_lexical_error) {
        printf("Propozitia este palindrom.\n");
        return 0;
    }

    printf("Analiza a esuat.\n");
    return 1;
}