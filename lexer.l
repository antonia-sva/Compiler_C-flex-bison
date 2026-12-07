%{
#include "parser.tab.h"
#include <stdio.h>
#include <string.h>

int line_num = 1;
%}

%%

"set"           { return SET; }
"print"         { return PRINT; }

[0-9]+          { yylval.ival = atoi(yytext); return NUMBER; }

[a-zA-Z][a-zA-Z0-9]*   { yylval.sval = strdup(yytext); return ID; }

\"[^\"]*\"      { yylval.sval = strdup(yytext); return STRING; }

"+"             { return PLUS; }
"-"             { return MINUS; }
"*"             { return MULTIPLY; }
"/"             { return DIVIDE; }
"("             { return LPAREN; }
")"             { return RPAREN; }
"="             { return EQUALS; }
";"             { return SEMICOLON; }

[ \t]+          { /* αγνοούμε κενά και tabs */ }
\n              { line_num++; /* μετράμε γραμμές για τα λάθη */ }

.               { printf("Λεκτικό λάθος: άγνωστος χαρακτήρας '%s' στη γραμμή %d\n", yytext, line_num); }

%%

int yywrap() {
    return 1;
}
