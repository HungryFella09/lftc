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

%token INT FLOAT IF WHILE CIN COUT USING NAMESPACE IOSTREAM INCLUDE STD RETURN MAIN
%token ID CONST
%token ASSIGN PLUS MINUS MUL DIV LT GT LE GE AND OR LSHIFT RSHIFT EQ NEQ
%token SEMI COMMA LPAREN RPAREN LBRACKET RBRACKET LBRACE RBRACE HASH

%left OR
%left AND
%left EQ NEQ
%left LT GT LE GE
%left PLUS MINUS
%left MUL DIV
%right UMINUS UPLUS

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
      instr_compusa
    | instr_declaratie
    | instr_atribuire
    | instr_if
    | instr_while
    | instr_iesire
    | instr_intrare
    | RETURN expr SEMI
;

instr_declaratie:
    tip_data lista_identif SEMI
;

tip_data:
      INT
    | FLOAT
;

lista_identif:
      item_identif
    | item_identif COMMA lista_identif
;

item_identif:
      ID
    | ID ASSIGN expr
    | def_vector
;

def_vector:
    ID LBRACKET CONST RBRACKET
;

instr_atribuire:
    var ASSIGN expr SEMI
;

var:
      ID
    | ID LBRACKET ID RBRACKET
    | ID LBRACKET CONST RBRACKET
;

instr_if:
    IF conditie_compusa instr_compusa
;

conditie_compusa:
    LPAREN conditie_chain RPAREN
;

conditie_chain:
      conditie
    | conditie AND conditie_chain
    | conditie OR conditie_chain
;

conditie:
      expr GT expr
    | expr GE expr
    | expr LT expr
    | expr LE expr
    | expr EQ expr
    | expr NEQ expr
;

instr_while:
    WHILE conditie_compusa instr_compusa
;

instr_iesire:
    COUT LSHIFT expr SEMI
;

instr_intrare:
    CIN RSHIFT var SEMI
;

expr:
      var
    | CONST
    | PLUS expr %prec UPLUS
    | MINUS expr %prec UMINUS
    | LPAREN expr RPAREN
    | expr PLUS expr
    | expr MINUS expr
    | expr MUL expr
    | expr DIV expr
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
        printf("Fisierul este corect din punct de vedere lexical si sintactic.\n");
        return 0;
    }

    printf("Analiza a esuat.\n");
    return 1;
}