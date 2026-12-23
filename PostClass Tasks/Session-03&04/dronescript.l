%{
/* DroneScript lexical analyzer (CSA14 Compiler Design)
 * Build : flex dronescript.l && gcc lex.yy.c -o dronelex
 * Run   : ./dronelex sample.drone        (prints tokens and errors)
 *         ./dronelex -q big_file.drone   (errors and summary only)
 */
#include <stdio.h>
#include <string.h>

static long tokens = 0, errors = 0;
static int quiet = 0;

static void token(const char *type);
static void error(const char *msg);
%}

%option noyywrap yylineno nounput noinput

DIGIT   [0-9]
LETTER  [A-Za-z_]
ID      {LETTER}({LETTER}|{DIGIT})*
INT     {DIGIT}+
FLOAT   -?{DIGIT}+"."{DIGIT}+
TIME    ([01]?[0-9]|2[0-3]):[0-5][0-9]

%%

[ \t\r\n]+                  { /* skip white space */ }
"#".*                       { /* skip comment */ }
"//".*                      { /* skip comment */ }

"MISSION"                   { token("KEYWORD"); }
"IF"                        { token("KEYWORD"); }
"AND"                       { token("KEYWORD"); }
"OR"                        { token("KEYWORD"); }
"THEN"                      { token("KEYWORD"); }
"GOTO"                      { token("KEYWORD"); }
"ALT"                       { token("KEYWORD"); }
"LOG"                       { token("KEYWORD"); }
"LAND"                      { token("KEYWORD"); }
"RETURN"                    { token("KEYWORD"); }

{ID}                        { token("IDENTIFIER"); }

{TIME}                      { token("TIME"); }
{INT}":"{INT}               { error("invalid time"); }
{FLOAT}                     { token("DECIMAL"); }
{INT}                       { token("INTEGER"); }
{INT}{ID}                   { error("invalid identifier or number"); }
-?{INT}("."{INT}*){2,}      { error("malformed number"); }
-?{INT}"."                  { error("malformed number"); }

\"[^"\n]*\"                 { token("STRING"); }
\"[^"\n]*                   { error("unterminated string"); }

">="|"<="|"=="|"!="|">"|"<" { token("RELOP"); }
";"                         { token("SEMICOLON"); }

.                           { error("illegal character"); }

%%

static void token(const char *type)
{
    tokens++;
    if (!quiet)
        printf("Line %-6d %-12s %s\n", yylineno, type, yytext);
}

static void error(const char *msg)
{
    errors++;
    printf("Line %-6d LEXICAL ERROR: %s '%s'\n", yylineno, msg, yytext);
}

int main(int argc, char *argv[])
{
    int i = 1;

    if (i < argc && strcmp(argv[i], "-q") == 0) {
        quiet = 1;
        i++;
    }
    if (i < argc) {
        yyin = fopen(argv[i], "r");
        if (!yyin) {
            perror(argv[i]);
            return 2;
        }
    }
    yylex();
    printf("\nTotal tokens: %ld, lexical errors: %ld\n", tokens, errors);
    return errors ? 1 : 0;
}
