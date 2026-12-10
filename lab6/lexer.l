%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"

int line_nr = 1;
int has_lexical_error = 0;
%}

%option noyywrap

DIGIT       [0-9]
NONZERO     [1-9]
LETTER      [a-zA-Z]
INT_CONST   (0|{NONZERO}{DIGIT}*)
ID          {LETTER}({LETTER}|{DIGIT})*

%%

\r\n            { line_nr++; }
\n              { line_nr++; }
[ \t\r]+        { }

"int"           { return INT; }
"cin"           { return CIN; }
"cout"          { return COUT; }
"using"         { return USING; }
"namespace"     { return NAMESPACE; }
"iostream"      { return IOSTREAM; }
"include"       { return INCLUDE; }
"std"           { return STD; }
"main"          { return MAIN; }
"return"        { return RETURN; }

"<<"            { return LSHIFT; }
">>"            { return RSHIFT; }
"="             { return ASSIGN; }
"+"             { return PLUS; }
"-"             { return MINUS; }
"*"             { return MUL; }
"<"             { return LT; }
">"             { return GT; }

";"             { return SEMI; }
","             { return COMMA; }
"("             { return LPAREN; }
")"             { return RPAREN; }
"{"             { return LBRACE; }
"}"             { return RBRACE; }
"#"             { return HASH; }

{INT_CONST}     { return CONST; }
{ID}            { return ID; }

.               {
                    printf("Eroare lexicala la linia %d: caracter invalid '%s'\n", line_nr, yytext);
                    has_lexical_error = 1;
                    return yytext[0];
                }

%%