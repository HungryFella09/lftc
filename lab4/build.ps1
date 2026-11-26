$env:BISON_PKGDATADIR = "C:\PROGRA~2\GnuWin32\share\bison"
bison -d parser.y
flex lexer.l
gcc parser.tab.c lex.yy.c -o parser
.\parser cod_sursa.txt