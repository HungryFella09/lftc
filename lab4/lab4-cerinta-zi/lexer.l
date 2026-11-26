%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"

int line_nr = 1;
int has_lexical_error = 0;


%}

%option noyywrap


LETTER        [a-zA-Z]

%%

\r\n            {  }
\n              {  }
[ \t\r]+        {  }
[.,;-]             { }
"#"             { return HASH; }

[aA]            { return a; }
[bB]            { return b; }
[cC]            { return c; }
[dD]            { return d; }
[eE]            { return e; }
[fF]            { return f; }
[gG]            { return g; }
[hH]            { return h; }
[iI]            { return i; }
[jJ]            { return j; }
[kK]            { return k; }
[lL]            { return l; }
[mM]            { return m; }
[nN]            { return n; }
[oO]            { return o; }
[pP]            { return p; }
[qQ]            { return q; }
[rR]            { return r; }
[sS]            { return s; }
[tT]            { return t; }
[uU]            { return u; }
[vV]            { return v; }
[wW]            { return w; }
[xX]            { return x; }
[yY]            { return y; }
[zZ]            { return z; }



.               {
                    printf("Eroare lexicala la linia %d: caracter invalid '%s'\n", line_nr, yytext);
                    has_lexical_error = 1;
                    return yytext[0];
                }

%%