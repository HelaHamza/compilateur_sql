%{
#include <stdio.h>
#include "y.tab.h"
%}
alpha [A-Za-z]
digit [0-9]
%%
[ \t\n]    ;

"select"   return SELECT;
"alter" return ALTER;
"references" return REFERENCES;
"foreign" return FOREIGN;
"constraint" return CONSTRAINT;
"from"     return FROM;
"distinct" return DISTINCT;
"where"    return WHERE;
"asc"      return ASC;
"group by" return GROUP;
"having"   return HAVING;
"order by" return ORDER;
"and"      return AND;
"or"       return OR;
"delete"   return DELETE;
"update"   return UPDATE;
"set"      return SET;
"insert"    return INSERT;
"into"      return INTO;
"values"    return VALUES; 
"'"[^']*"'"     return STRING;
"create"    return CREATE;
"table"     return TABLE;
"drop"      return DROP;

"database" return DATABASE;
"int"           { return TYPE_INT; }
"varchar"       { return TYPE_VARCHAR; }
"primary"       { return PRIMARY; }
"key"           { return KEY; }
"("        return POUV;
")"        return PFERM;
"<="       return LE ;
">="       return GE ;
"="        return EQ;
"!="       return NE;
"like"     return LIKE;
","        return ',';
";"        return ';';
'[^']*'    { return STRING; }
\"[^"]*\"  { return STRING; }
{digit}+   { return NUM; }
{alpha}({alpha}|{digit})* { return ID; }
.          {  return yytext[0]; }



%%
int yywrap(){
return 0;
}
