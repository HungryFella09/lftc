%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int line_nr;
extern int has_lexical_error;
extern int yylex(void);
extern FILE* yyin;

void yyerror(const char* s) {
    fprintf(stderr, "Eroare sintactica la linia %d: %s\n", line_nr, s);
}
%}


%token INT CIN COUT USING NAMESPACE IOSTREAM INCLUDE STD MAIN RETURN
%token ID
%token CONST
%token ASSIGN PLUS MINUS MUL LT GT LSHIFT RSHIFT
%token SEMI COMMA LPAREN RPAREN LBRACE RBRACE HASH

%start program

%%

program:
    def_librarii fct_main_def instr_compusa
;

def_librarii:
    HASH INCLUDE LT IOSTREAM GT USING NAMESPACE STD SEMI
;

fct_main_def:
    INT MAIN LPAREN RPAREN
;

instr_compusa:
    LBRACE lista_instr RBRACE
;

lista_instr:
      instr
    | lista_instr instr
;

instr:
      instr_declaratie
    | instr_atribuire
    | instr_citire
    | instr_scriere
    | RETURN expr SEMI
;

instr_declaratie:
    INT lista_id SEMI
;

lista_id:
      ID
    | lista_id COMMA ID
;

instr_atribuire:
    ID ASSIGN expr SEMI
;

instr_citire:
    CIN RSHIFT ID SEMI
;

instr_scriere:
    COUT LSHIFT ID SEMI
;

expr:
      expr PLUS termen
    | expr MINUS termen
    | termen
;

termen:
      termen MUL factor
    | factor
;

factor:
      ID
    | CONST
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
        printf("Programul este corect din punct de vedere lexical si sintactic.\n");
        return 0;
    }

    printf("Analiza a esuat.\n");
    return 1;
}