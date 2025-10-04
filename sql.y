%{
#include <stdio.h>
#include <stdlib.h>
#include "y.tab.h"

void print_error(const char *msg) {
    fprintf(stderr, "Erreur: %s\n", msg);
}
int is_delete = 0;
int is_update = 0;

%}


%token ID NUM STRING  
%token INSERT INTO VALUES SELECT DISTINCT FROM WHERE
%token  LE GE EQ NE OR AND LIKE GROUP HAVING POUV PFERM
%token ORDER ASC DESC DELETE UPDATE SET
%token CREATE TABLE DATABASE TYPE_INT TYPE_VARCHAR PRIMARY KEY
%token DROP ALTER ADD CONSTRAINT FOREIGN REFERENCES
%token ','
%right '='
%left AND OR
%left '<' '>' LE GE EQ NE
%%

manyline:
         |manyline S
         ;
S: ST1 ';'
| DELETE FROM ID WHERE error ';' {
       print_error("Condition manquante apres WHERE");
       yyerrok;
   }
 | DELETE FROM error ';' {
       print_error("Nom de table manquant apres DELETE FROM");
       yyerrok;
   }
 
 | error ';' {
       yyclearin;
       yyerrok;
   }
 ;

ST1: SELECT listeattribut FROM listetable ST2 {
         printf("Requete SELECT valide REQUETE ACCEPTEE\n");
     }
   | SELECT DISTINCT listeattribut FROM listetable ST2 {
         printf("Requete SELECT DISTINCT valide REQUETE ACCEPTEE\n");
     }
   | SELECT error {
         print_error("Attributs manquants apres SELECT");
         yyerrok;
     }

   | DELETE FROM ID WHERE COND {
         printf("Requete DELETE valide (avec WHERE) REQUETE ACCEPTEE\n");
         is_delete = 1;
     }
   | DELETE FROM ID {
         printf("Requete DELETE valide (sans WHERE) REQUETE ACCEPTE\n");
         is_delete = 1;
      }
   | DELETE FROM error {  
         print_error("Nom de table manquant apres DELETE FROM");
         yyerrok;
     }
   | DELETE error {
         print_error("Syntaxe incorrecte pour DELETE");
         yyerrok;
     }
   
   | UPDATE ID SET liste_assignations WHERE COND {
         printf("Requete UPDATE valide (avec WHERE) REQUETE ACCEPTEE\n");
     }
   | UPDATE ID SET liste_assignations {
         printf("Requete UPDATE valide (sans WHERE) REQUETE ACCEPTEE\n");
     }
   | UPDATE SET error {
         print_error("Nom de table manquant avant SET");
         yyerrok;
     }
 
   | UPDATE ID ID '=' valeur {
         print_error("Mot-clé SET manquant dans UPDATE");
         yyerrok;
     }
   | UPDATE ID SET error {
      print_error("Syntaxe invalide pour la liste d'assignations dans UPDATE");
      yyerrok;
     }
   | UPDATE ID SET ID EQ error {
      print_error("Valeur manquante dans l'assignation de UPDATE");
      yyerrok;
     }
    | UPDATE error {  
         print_error(" requete mal formé Syntaxe incorrecte pour UPDATE");
         yyerrok;
     }
  
| INSERT INTO ID POUV liste_colonnes PFERM VALUES POUV liste_valeurs PFERM {
    printf("Requete INSERT valide (avec liste de colonnes), requête acceptée\n");
}
| INSERT INTO ID VALUES POUV liste_valeurs PFERM {
    printf("Requete INSERT valide (sans liste de colonnes), requête acceptée\n");
}
| INSERT INTO ID POUV liste_colonnes PFERM error {
    print_error("Mot-clé VALUES manquant ou syntaxe incorrecte après INSERT INTO");
    yyerrok;
}
| INSERT INTO ID error {
    print_error("Mot-clé VALUES ou liste de colonnes manquant après INSERT INTO");
    yyerrok;
}
| INSERT INTO error {
    print_error("Nom de table manquant après INSERT INTO");
    yyerrok;
}
| INSERT error {
    print_error("Syntaxe incorrecte pour INSERT");
    yyerrok;
}

;

| DROP TABLE ID {
        printf("Requete DROP TABLE valide REQUETE ACCEPTEE\n");
    }
    | DROP TABLE error {
        fprintf(stderr, "Erreur : Identifiant manquant pour la table à supprimer.\n");
   }

|CREATE TABLE ID POUV liste_colonnes_type POUV {printf("Requete create table  correcte: \t table crée avec succès\n");}
   |CREATE TABLE error {printf("syntax error : \t nom du table manquant pour la création ou bien type des attributs manquant !!!\n");};


    | CREATE DATABASE ID {
        printf("Requête CREATE DATABASE valide : REQUETE ACCEPTEE\n");
    }
    | CREATE DATABASE error {
        fprintf(stderr, "Erreur : Identifiant manquant pour la base de données à créer.\n");
    }

    | error {
        fprintf(stderr, " Erreur : Type manquant .\n");
    }
    ;
| ALTER TABLE ID  ADD PRIMARY KEY '('ID')' {printf("Requete correcte:\t clé primaire ajoutée \n");}
   |ALTER TABLE error {printf("syntax error : \t nom du table manquant !!!\n");}
   |DROP TABLE ID  error {printf("syntax error : \t requette manquante !!!\n");}
   |ALTER TABLE ID  ADD CONSTRAINT ID PRIMARY KEY'('listeattribut')' {printf("Requete correcte:\t liste des clés primaires modifiée \n");}
   |ALTER TABLE ID ADD FOREIGN KEY '('ID')' REFERENCES ID'('ID')' {printf("Requete correcte:\t clé étrangère ajoutée \n");}
   |ALTER TABLE ID DROP PRIMARY KEY {printf("Requete correcte:\t clé primaire supprimée \n");}
   |ALTER TABLE ID DROP CONSTRAINT ID {printf("Requete correcte:\t clé supprimée \n");}

   
liste_colonnes:
    ID
    | ID ',' liste_colonnes
    ;

liste_valeurs:
    valeur
    | valeur ',' liste_valeurs
    ;

valeur:
    ID
    | NUM
    | STRING
    ;



liste_assignations: assignation
                 | liste_assignations ',' assignation
                 ;

assignation: ID EQ valeur {
};
liste_colonnes_type: colonne_type
                   | liste_colonnes_type ',' colonne_type
                   ;

liste_colonnes_type:
    colonne_type
    | liste_colonnes_type ',' colonne_type
    ;

colonne_type:
    ID TYPE_INT {
       // printf("Colonne type INT - %s\n", $1);
    }
    | ID TYPE_VARCHAR '(' NUM ')' {
       // printf("Colonne type VARCHAR - %s(%d)\n", $1, $4);
    }
    | ID TYPE_INT PRIMARY KEY {
       // printf("Colonne type INT PRIMARY KEY - %s\n", $1);
    }
    | ID TYPE_VARCHAR '(' NUM ')' PRIMARY KEY {
       // printf("Colonne type VARCHAR PRIMARY KEY - %s(%d)\n", $1, $4);
    }
    | ID TYPE_VARCHAR {
       // printf("Colonne type VARCHAR (no length specified) - %s\n", $1);
    }
    | ID TYPE_INT {
       // printf("Colonne type INT (no length specified) - %s\n", $1);
    }
    | ID error {
       // print_error("Type manquant ");
       // yyerrok;
    }
    ;



ST2   : WHERE COND ST3
      |
      ;
ST3   : GROUP listeattribut ST4
      |
      ;
ST4   : HAVING COND ST5
      | ST5
      ;

ST5   : ORDER listeattribut ST6
      |
      ;
ST6   : DESC    
      | ASC
      |
      ;
                 
listeattribut: ID ','  listeattribut
               | '*'
               | ID
               ;

listetable: ID ',' listetable
               | ID
               ;

COND: COND OR COND
    | COND AND COND
    | E
    | POUV COND PFERM
    ;

E: F '=' F
 | F '<' F
 | F '>' F
 | F LE F
 | F GE F
 | F EQ F
 | F NE F
 | F LIKE F
 ;

F: ID
 | NUM
 | STRING
 ;

%%
int yyerror(const char *s) {
    //printf("Erreur de syntaxe dans la requête SQL\n");
    return 0;
}

extern FILE *yyin;

int main(int argc, char *argv[]) {
    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (!yyin) {
            perror("Erreur d'ouverture du fichier");
            return 1;
        }
    } else {
        yyin = stdin;
    }
   
    yyparse();
   
    if (yyin != stdin) fclose(yyin);
   
    return 0;
}
