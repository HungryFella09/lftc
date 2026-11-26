%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"

int line_nr = 1;
int has_lexical_error = 0;


%}

%option noyywrap

DIGIT         [0-9]
NONZERO       [1-9]
OCT_DIGIT     [0-7]
BIN_DIGIT     [01]
HEX_DIGIT     [0-9a-fA-F]

INT_SUFFIX    ([uU]([lL]{0,2})|([lL]{1,2}[uU]?))?
INT_CONST     ((0|0[bB]{BIN_DIGIT}+|0[xX]{HEX_DIGIT}+|0{OCT_DIGIT}*|{NONZERO}{DIGIT}*){INT_SUFFIX})
REAL_CONST    ({NONZERO}{DIGIT}*\.{DIGIT}+|0\.{DIGIT}+)
STRING_CONST  \"[^\n"]*\"

LETTER        [a-zA-Z]
ID            {LETTER}({LETTER}|{DIGIT})*

%%

\r\n            { line_nr++; }
\n              { line_nr++; }
[ \t\r]+        {  }

"int"           { return INT; }
"float"         { return FLOAT; }
"if"            { return IF; }
"while"         { return WHILE; }
"cin"           { return CIN; }
"cout"          { return COUT; }
"using"         { return USING; }
"namespace"     { return NAMESPACE; }
"iostream"      { return IOSTREAM; }
"include"       { return INCLUDE; }
"std"           { return STD; }
"main"          { return MAIN; }
"return"        { return RETURN; }

"=="            { return EQ; }
"!="            { return NEQ; }
"<="            { return LE; }
">="            { return GE; }
"&&"            { return AND; }
"||"            { return OR; }
"<<"            { return LSHIFT; }
">>"            { return RSHIFT; }

"="             { return ASSIGN; }
"+"             { return PLUS; }
"-"             { return MINUS; }
"*"             { return MUL; }
"/"             { return DIV; }
"<"             { return LT; }
">"             { return GT; }

";"             { return SEMI; }
","             { return COMMA; }
"("             { return LPAREN; }
")"             { return RPAREN; }
"["             { return LBRACKET; }
"]"             { return RBRACKET; }
"{"             { return LBRACE; }
"}"             { return RBRACE; }
"#"             { return HASH; }

{ID}            { return ID; }
{INT_CONST}     { return CONST; }
{REAL_CONST}    { return CONST; }
{STRING_CONST}  { return CONST; }

.               {
                    printf("Eroare lexicala la linia %d: caracter invalid '%s'\n", line_nr, yytext);
                    has_lexical_error = 1;
                    return yytext[0];
                }

%%