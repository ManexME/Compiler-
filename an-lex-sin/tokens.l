
%{
 #include <string>
 #include "Lag.h"
 #include "parser.h" 

 #define TOKEN(t) return t
 #define TOKENAME(t) { yylval.izena = new std::string(yytext); return t; }

 extern int yyerror(const char *); 

%}


%%
func		TOKEN(RFUNC) ;
main	    TOKEN(RMAIN) ;
in       TOKEN(RIN)   ;
out      TOKEN(ROUT)  ;
if       TOKEN(RIF)   ;
then     TOKEN(RTHEN) ;
while    TOKEN(RWHILE);
forever  TOKEN(RFOREVER);
loop     TOKEN(RLOOP) ;
else     TOKEN(RELSE) ;
until    TOKEN(RUNTIL);
exit     TOKEN(REXIT) ;
read     TOKEN(RREAD) ;
println  TOKEN(RPRINTLN);
int      TOKEN(RINT);
float    TOKEN(RFLOAT);
for      TOKEN(RFOR);




=		TOKEN(TASSIG) ;
\(		TOKEN(TLPAREN) ;
\)		TOKEN(TRPAREN) ;
\{		TOKEN(TLBRACE) ;
\}		TOKEN(TRBRACE) ;
\;    TOKEN(TSEMICOLON);
\,    TOKEN(TCOMMA)  ;
\:    TOKEN(TCOLON)  ;
\<    TOKEN(TLESS)   ;
\>    TOKEN(TGREAT)  ;
\<=   TOKEN(TLESSEQU);
\>=   TOKEN(TGREATEQU);
\==   TOKEN(TEQU)    ;
\/=   TOKEN(TNEQU)   ;
\|\|  TOKEN(TEDO);
\&\&  TOKEN(TETA);
\!    TOKEN(TEZ);



\+    TOKEN(TPLUS)   ;
\-    TOKEN(TMINUS)  ;
\*		TOKEN(TMUL)    ;
\/    TOKEN(TDIV)    ;


[ \t\n]                 ;


\(\*([^*]|\*+[^)*])*\*+\)   ;
\-\-[^\-\n]*\n?                     ;



[a-zA-Z](_?[a-zA-Z0-9])*_?   TOKENAME(TID) ; 
(0|[1-9][0-9]*)\.(0|[0-9]*[1-9])([Ee][-+]?(0|[1-9][0-9]*))?          TOKENAME(TKTE_ERREAL);
0|[1-9][0-9]*                  TOKENAME(TKTE_OSOKO); 

.                       { yyerror("Unknown token");}
%%

