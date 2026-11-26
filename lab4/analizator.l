%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>


int line_nr = 1;

typedef struct {
    char name[100];
} TSEntry;

TSEntry ts[10000];
int ts_size = 0;

typedef struct{
    int code;
    int ts_poz;
} FIPEntry;

FIPEntry fip[10000];
int fip_size = 0;

int add_to_ts(char* elem){
    for (int i=0; i<ts_size; i++){
        if (!strcmp(ts[i].name, elem)){
            return i+1;
        }
    }
    strcpy(ts[ts_size].name, elem);
    ts_size++;
    return ts_size; 
}

int get_token_code(const char* token) {
    
    if (strcmp(token, "int") == 0) return 2;
    if (strcmp(token, "float") == 0) return 3;
    if (strcmp(token, "if") == 0) return 4;
    if (strcmp(token, "while") == 0) return 5;
    if (strcmp(token, "cin") == 0) return 6;
    if (strcmp(token, "cout") == 0) return 7;
    if (strcmp(token, "using") == 0) return 8;
    if (strcmp(token, "namespace") == 0) return 9;
    if (strcmp(token, "iostream") == 0) return 10;
    if (strcmp(token, "include") == 0) return 11;
    if (strcmp(token, "std") == 0) return 12;

    
    if (strcmp(token, "=") == 0) return 13;
    if (strcmp(token, "+") == 0) return 14;
    if (strcmp(token, "-") == 0) return 15;
    if (strcmp(token, "*") == 0) return 16;
    if (strcmp(token, "/") == 0) return 17;
    if (strcmp(token, "<") == 0) return 18;
    if (strcmp(token, ">") == 0) return 19;
    if (strcmp(token, "<=") == 0) return 20;
    if (strcmp(token, ">=") == 0) return 21;
    if (strcmp(token, "&&") == 0) return 22;
    if (strcmp(token, "||") == 0) return 23;
    if (strcmp(token, "<<") == 0) return 24;
    if (strcmp(token, ">>") == 0) return 25;
    if (strcmp(token, "==") == 0) return 26;
    if (strcmp(token, "!=") == 0) return 27;

    
    if (strcmp(token, ";") == 0) return 28;
    if (strcmp(token, ",") == 0) return 29;
    if (strcmp(token, "(") == 0) return 30;
    if (strcmp(token, ")") == 0) return 31;
    if (strcmp(token, "[") == 0) return 32;
    if (strcmp(token, "]") == 0) return 33;
    if (strcmp(token, "{") == 0) return 34;
    if (strcmp(token, "}") == 0) return 35;
    if (strcmp(token, "#") == 0) return 36;

    if (strcmp(token, "cattimp") == 0) return 37;
    if (strcmp(token, "executa") == 0) return 38;
    if (strcmp(token, "sfcattimp") == 0) return 39;

    return -1;
}

void add_to_fip(int code, int poz){
    fip[fip_size].code = code;
    fip[fip_size].ts_poz = poz;
    fip_size++;
}

%}

%option noyywrap

DIGIT           [0-9]
NONZERO         [1-9]
OCT_DIGIT       [0-7]
BIN_DIGIT       [01]
HEX_DIGIT       [0-9a-fA-F]

INT_SUFFIX      ([uU]{0,1}[lL]{0,2})
INT_CONST       ((0|0[bB]{BIN_DIGIT}+|0[xX]{HEX_DIGIT}+|0{OCT_DIGIT}*|{NONZERO}{DIGIT}*){INT_SUFFIX})
LETTER          [a-zA-Z]

CUV_CHEIE       "int"|"float"|"if"|"while"|"cin"|"cout"|"using"|"namespace"|"iostream"|"include"|"std"|"cattimp"|"executa"|"sfcattimp" 
OPERATOR        "="|"+"|"-"|"*"|"/"|"<"|">"|"<="|">="|"&&"|"||"|"<<"|">>"|"=="|"!="
DELIMITATOR     ";"|","|"("|")"|"["|"]"|"{"|"}"|"#"

ID              {LETTER}({LETTER}|{DIGIT})*
REAL_CONST      ({NONZERO}{DIGIT}*\.{DIGIT}+|0\.{DIGIT}+)
STRING_CONST    \"[^\n"]*\"            


%%

\n	            { line_nr++; }
[ \t\r]         {}

{CUV_CHEIE}     { add_to_fip(get_token_code(yytext), -1); }
{OPERATOR}      { add_to_fip(get_token_code(yytext), -1); }
{DELIMITATOR}   { add_to_fip(get_token_code(yytext), -1); }

{ID}            { int pos = add_to_ts(yytext); add_to_fip(0, pos); }
{INT_CONST}     { int pos = add_to_ts(yytext); add_to_fip(1, pos); }
{REAL_CONST}    { int pos = add_to_ts(yytext); add_to_fip(1, pos); }
{STRING_CONST}  { int pos = add_to_ts(yytext); add_to_fip(1, pos); }


.	            { printf("eroare la linia %d --  %s\n", line_nr, yytext); }

%%

int main(int argc, char** argv) {
    if (argc > 1) {
        FILE* file = fopen(argv[1], "r");
        if (!file) {
            printf("Eroare: Nu s-a putut deschide fisierul %s\n", argv[1]);
            return 1;
        }
        yyin = file;
    }

    yylex();

    FILE* ts_file = fopen("TS.txt", "w");
    for (int i = 0; i < ts_size; i++) {
        fprintf(ts_file, "%d %s\n", i + 1, ts[i].name);
    }
    fclose(ts_file);

    
    FILE* fip_file = fopen("FIP.txt", "w");
    for (int i = 0; i < fip_size; i++) {
        fprintf(fip_file, "%d %d\n", fip[i].code, fip[i].ts_poz);
    }
    fclose(fip_file);

    printf("succes!\n");

    return 0;
}