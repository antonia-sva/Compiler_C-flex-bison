%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// Δήλωση συναρτήσεων για τον αναλυτή
void yyerror(const char *s);
int yylex(void);
extern int line_num;

// Απλή δομή για τον Πίνακα Συμβόλων
struct Symbol {
    char *name;
    int value;
    struct Symbol *next;
};

struct Symbol *symbol_table = NULL;

// Συναρτήσεις διαχείρισης μεταβλητών
void set_variable(char *name, int val) {
    struct Symbol *curr = symbol_table;
    while (curr != NULL) {
        if (strcmp(curr->name, name) == 0) {
            curr->value = val;
            free(name);
            return;
        }
        curr = curr->next;
    }
    struct Symbol *new_sym = (struct Symbol *)malloc(sizeof(struct Symbol));
    new_sym->name = name;
    new_sym->value = val;
    new_sym->next = symbol_table;
    symbol_table = new_sym;
}

int get_variable(char *name) {
    struct Symbol *curr = symbol_table;
    while (curr != NULL) {
        if (strcmp(curr->name, name) == 0) {
            return curr->value;
        }
        curr = curr->next;
    }
    printf("Σφάλμα Χρόνου Εκτέλεσης: Η μεταβλητή '%s' δεν έχει οριστεί (Γραμμή %d). Επιστροφή 0.\n", name, line_num);
    return 0;
}
%}

/* Ορισμός του yylval (Ένωση τύπων δεδομένων) */
%union {
    int ival;
    char *sval;
}

/* Δήλωση των Tokens και των τύπων τους */
%token SET PRINT SEMICOLON EQUALS
%token <ival> NUMBER
%token <sval> ID STRING
%token LPAREN RPAREN PLUS MINUS MULTPILY DIVIDE

/* Ορισμός Τύπων για τους Κανόνες Παραγωγής */
%type <ival> expr

/* Έλεγχος Προτεραιότητας Τελεστών (Operator Precedence)
   Όσο πιο κάτω είναι ένας τελεστής, τόσο μεγαλύτερη προτεραιότητα έχει.
   Το %left δηλώνει αριστερή προ associativity.
*/
%left PLUS MINUS
%left MULTIPLY DIVIDE

%%

/* Ορισμός Γραμματικής */
program:
    statement_list
    ;

statement_list:
    statement
    | statement_list statement
    ;

statement:
    SET ID EQUALS expr SEMICOLON { 
        set_variable($2, $4); 
    }
    | PRINT expr SEMICOLON { 
        printf("%d\n", $2); 
    }
    | PRINT STRING SEMICOLON { 
        // Αφαίρεση των εισαγωγικών "" από το string κατά την εκτύπωση
        char *str = $2;
        if (str[0] == '"') str++;
        if (str[strlen(str)-1] == '"') str[strlen(str)-1] = '\0';
        printf("%s\n", str);
        free($2);
    }
    /* Κανόνες για Χειρισμό Συντακτικών Λαθών (Error Recovery) */
    | SET error SEMICOLON { 
        yyerrok; /* Ανάρρωση από το σφάλμα, συνέχισε στην επόμενη εντολή */
    }
    | PRINT error SEMICOLON { 
        yyerrok; 
    }
    ;

expr:
    expr PLUS expr           { $$ = $1 + $3; }
    | expr MINUS expr          { $$ = $1 - $3; }
    | expr MULTIPLY expr       { $$ = $1 * $3; }
    | expr DIVIDE expr         { 
                                    if ($3 == 0) {
                                        printf("Σφάλμα: Διαίρεση με το μηδέν στη γραμμή %d!\n", line_num);
                                        $$ = 0;
                                    } else {
                                        $$ = $1 / $3; 
                                    }
                               }
    | LPAREN expr RPAREN       { $$ = $2; }
    | NUMBER                   { $$ = $1; }
    | ID                       { $$ = get_variable($1); free($1); }
    ;

%%

/* Συνάρτηση Διαχείρισης Συντακτικών Λαθών */
void yyerror(const char *s) {
    fprintf(stderr, "Συντακτικό Λάθος: %s στη γραμμή %d\n", s, line_num);
}

int main(void) {
    printf("--- Έναρξη Μεταγλώττισης VAK ---\n");
    return yyparse();
}
