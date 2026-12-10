%{
   #include <stdio.h>
   #include <iostream>
   #include <vector>
   #include <string>
   #include "Kodea.h"
   #include "Lag.h"

   Kodea kode; 

   using namespace std; 
   extern int yyerrornum;
   extern int yylex();
   extern int yylineno;
   extern char *yytext;
   void yyerror (const char *msg) {
     printf("line %d: %s at '%s'\n", yylineno, msg, yytext) ;
     yyerrornum++;
   }

%}

%union {
    std::string *izena ;
    adi *e ;
    int erref ;
    ErrefLista *cont ;
    IdLista *idlist ;
}

/* 
   Ikurrek izan ditzaketen atributu-mota guztiak eta lotutako izenak
   hemen zehaztu.
   Oharra: union egiturak bakarrik onartzen ditu oinarrizko datu-motak,
   osoko, erreal, karaktere eta erakusleak.
   Adibidez, 'izena' atributua karaktere-katea bada, string erakuslea:

%union {
    string *izena ;
}

*/

/* 
   Tokenak erazagutu. Honek tokens.l fitxategiarekin 
   bat etorri behar du.
   Atributu lexikoak hemen zehaztu behar da.
   Adibidez, identifikadoreek 'izena' atributua izango badute:

%token <izena> TID

   Analisi lexiko eta sintaktikorako atributurik EZ.
*/
//hitz erreserbatuak
%token RFUNC RMAIN 
%token RIN ROUT
%token RIF RTHEN RWHILE RFOREVER RLOOP RELSE RUNTIL REXIT RREAD RPRINTLN RINT RFLOAT RFOR

//Bool

%token TEDO
%token TETA
%token TEZ

//Puntuazioa eta gehiago
%token TLPAREN TRPAREN TRBRACE TLBRACE TASSIG
%token TSEMICOLON //;
%token TCOMMA //,
%token TCOLON //:
%token TLESS TGREAT TLESSEQU TGREATEQU TNEQU TEQU


//Operadoreak
%token TMUL TPLUS TMINUS TDIV 

//literalak
%token <izena> TID TKTE_ERREAL TKTE_OSOKO



/* Hemen atributu sintetizatuak erazagutu. 
   Adibidez, var_id_array ez-bukaerakoak 'izena' atributua izango badu:



%type <izena> var_id_array

   Analisi lexiko eta sintaktikorako atributurik EZ.
*/

%type <e> adierazpena
%type <izena> mota par_klasea
%type <erref> M
%type <idlist> id_besteak id_zerrenda
%type <cont> sententzia sententzia_zerr bloke N


%start programa

%left TEDO
%left TETA
%nonassoc TEQU TNEQU TLESS TGREAT TLESSEQU TGREATEQU
%left TPLUS TMINUS
%left TMUL TDIV
%right TEZ

%%


programa: {kode.agGehitu("prog main");}
         RFUNC RMAIN blokenag 
         {
            kode.agGehitu("end");
            kode.idatzi();
         }
   ;

blokenag: TLBRACE erazagupenak N azpiprogramak M sententzia_zerr TRBRACE
         {
            kode.agOsatu(*$3, $5);
            delete $3;
         }
	;

bloke:     TLBRACE erazagupenak sententzia_zerr TRBRACE

            {
               $$ = $3;
            }
   ;

erazagupenak: mota id_zerrenda TSEMICOLON {

            kode.erazagupenakGehitu(*$2, *$1);
            delete $1;
            delete $2;
         }
         erazagupenak
   |
   ;

id_zerrenda: TID id_besteak {
      IdLista *tmp = new IdLista{*$1};
      $$ = new IdLista(kode.izenakBildu(*tmp, *$2));
      delete tmp;
      delete $1;  
      delete $2; 
   }
   ;

id_besteak: TCOMMA TID id_besteak{
      IdLista *tmp = new IdLista{*$2};
      $$ = new IdLista(kode.izenakBildu(*tmp, *$3));
      delete tmp;
      delete $2;  
      delete $3; 
   }
   |
   {
      $$ = new IdLista;
   }
   ;

mota: RINT 
   {
      $$ = new std::string("int");
   }
   |RFLOAT
   {
      $$ = new std::string("real");
   }
   ;

azpiprogramak: azpiprog_eraz azpiprogramak
   |
   ;

azpiprog_eraz: RFUNC TID {
      kode.agGehitu("proc " + *$2);  
   } 
   argumentuak blokenag
   {
      kode.agGehitu("endproc " + *$2);
      delete $2;
   }
   ;

argumentuak:   TLPAREN param_zerrenda TRPAREN
   |
   ;

param_zerrenda:   mota id_zerrenda TCOLON par_klasea 
   {
      kode.ag_definitu_parametroak(kode, *$1, *$4, *$2);
      delete $1; 
      delete $2; 
      delete $4;
   } 
   param_besteak
   |
   ;
               
par_klasea:       RIN 
   {
      $$ = new std::string("in");
   }
   |ROUT
   {
      $$ = new std::string("out");
   } 
   |RIN ROUT
   {
      $$ = new std::string("in out");
   }
   ;

param_besteak:    TSEMICOLON mota id_zerrenda TCOLON par_klasea 
   {
      kode.ag_definitu_parametroak(kode, *$2, *$5, *$3);
      delete $2; 
      delete $3; 
      delete $5;
   } 
   param_besteak
   |
   ;

sententzia_zerr:  sententzia sententzia_zerr 
   {
      $$ = new ErrefLista(kode.bildu(*$1, *$2));
      delete $1;
      delete $2;
   }
   |
   {
      $$ = new ErrefLista;
   }
   ;

sententzia: TID TASSIG adierazpena TSEMICOLON
   {
      kode.agGehitu(*$1 + " := " + $3->izena);
      $$ = new ErrefLista;
      delete $1;
      delete $3;
   }
   |RIF adierazpena RTHEN M bloke M TSEMICOLON
   {
      kode.agOsatu($2->trueL, $4);
      kode.agOsatu($2->falseL, $6);
      $$ = $5;
      delete $2;
   }
   |RWHILE M RFOREVER bloke M TSEMICOLON
   {
      kode.agGehitu("goto " + to_string($2));
      kode.agOsatu(*$4, $5 + 1);
      $$ = new ErrefLista;
      delete $4;
   }
   |RWHILE M adierazpena RLOOP M bloke N RELSE M bloke M TSEMICOLON
   {
      kode.agOsatu($3->trueL, $5);
      kode.agOsatu(*$7, $2);
      kode.agOsatu($3->falseL, $9);
      kode.agOsatu(*$6, $9);
      $$ = new ErrefLista;
      delete $3;
      delete $6;
      delete $7;
   }
   |RUNTIL M adierazpena RLOOP M bloke M TSEMICOLON
   {
      kode.agOsatu($3->trueL, $7 + 1);
      kode.agOsatu($3->falseL, $5);
      kode.agGehitu("goto " + to_string($2));
      kode.agOsatu(*$6, $7 + 1);
      $$ = new ErrefLista;
      delete $3;
      delete $6;
   }
   |REXIT RIF adierazpena M TSEMICOLON
   {
      kode.agOsatu($3->falseL, $4);
      $$ = new ErrefLista($3->trueL);
      delete $3;
   }
   |RREAD TLPAREN TID TRPAREN TSEMICOLON
   {
      kode.agGehitu("read " + *$3);
      $$ = new ErrefLista;
      delete $3;
   }
   |RPRINTLN TLPAREN adierazpena TRPAREN TSEMICOLON
   {
      kode.agGehitu("write " + $3->izena);
      kode.agGehitu("writeln");
      $$ = new ErrefLista;
      delete $3;
   }


   |RFOR TLPAREN TID TASSIG adierazpena TSEMICOLON
    { kode.agGehitu(*$3 + " := " + $5->izena); 
    delete $3; 
    delete $5; }
    M adierazpena TSEMICOLON TID TASSIG adierazpena TRPAREN M bloke TSEMICOLON
    {
      kode.agOsatu($9->trueL, $15);
      kode.agGehitu(*$11 + " := " + $13->izena);
      kode.agGehitu("goto " + to_string($8));
      int azken_lerroa = kode.lortuErref();
      kode.agOsatu($9->falseL, azken_lerroa);
      kode.agOsatu(*$16, azken_lerroa);

      delete $9;
      delete $11;
      delete $13;
      delete $16;

      $$ = new ErrefLista();
    }
   ;

adierazpena: adierazpena TEQU adierazpena
   {
      $$ = new adi();
      $$->izena = "";
      $$->trueL = kode.hasi_lista(kode.lortuErref());
      kode.agGehitu("if " + $1->izena + " == " + $3->izena + " goto");
      $$->falseL = kode.hasi_lista(kode.lortuErref());
      kode.agGehitu("goto");      
      delete $1;
      delete $3;
   }
   |adierazpena TGREAT adierazpena
   {
      $$ = new adi();
      $$->izena = "";
      $$->trueL = kode.hasi_lista(kode.lortuErref());
      kode.agGehitu("if " + $1->izena + " > " + $3->izena + " goto");
      $$->falseL = kode.hasi_lista(kode.lortuErref());
      kode.agGehitu("goto");      
      delete $1;
      delete $3;

   }
   |adierazpena TLESS adierazpena
   {
      $$ = new adi();
      $$->izena = "";
      $$->trueL = kode.hasi_lista(kode.lortuErref());
      kode.agGehitu("if " + $1->izena + " < " + $3->izena + " goto");
      $$->falseL = kode.hasi_lista(kode.lortuErref());
      kode.agGehitu("goto");      
      delete $1;
      delete $3;

   }
   |adierazpena TGREATEQU adierazpena
   {
      $$ = new adi();
      $$->izena = "";
      $$->trueL = kode.hasi_lista(kode.lortuErref());
      kode.agGehitu("if " + $1->izena + " >= " + $3->izena + " goto");
      $$->falseL = kode.hasi_lista(kode.lortuErref());
      kode.agGehitu("goto");      
      delete $1;
      delete $3;

   }
   |adierazpena TLESSEQU adierazpena
   {
      $$ = new adi();
      $$->izena = "";
      $$->trueL = kode.hasi_lista(kode.lortuErref());
      kode.agGehitu("if " + $1->izena + " <= " + $3->izena + " goto");
      $$->falseL = kode.hasi_lista(kode.lortuErref());
      kode.agGehitu("goto");      
      delete $1;
      delete $3;

   }
   |adierazpena TNEQU adierazpena
   {
      $$ = new adi();
      $$->izena = "";
      $$->trueL = kode.hasi_lista(kode.lortuErref());
      kode.agGehitu("if " + $1->izena + " /= " + $3->izena + " goto");
      $$->falseL = kode.hasi_lista(kode.lortuErref());
      kode.agGehitu("goto");      
      delete $1;
      delete $3;

   }
   |adierazpena TPLUS adierazpena
   {
      $$ = new adi();
      $$->izena = kode.idBerria();
      kode.agGehitu($$->izena + " := " + $1->izena + " + " + $3->izena);
      delete $1;
      delete $3;

   }
   |adierazpena TMINUS adierazpena
   {
      $$ = new adi();
      $$->izena = kode.idBerria();
      kode.agGehitu($$->izena + " := " + $1->izena + " - " + $3->izena);
      delete $1;
      delete $3;

   }
   |adierazpena TMUL adierazpena
   {
      $$ = new adi();
      $$->izena = kode.idBerria();
      kode.agGehitu($$->izena + " := " + $1->izena + " * " + $3->izena);
      delete $1;
      delete $3;

   }
   |adierazpena TDIV adierazpena
   {
      $$ = new adi();
      $$->izena = kode.idBerria();
      kode.agGehitu($$->izena + " := " + $1->izena + " / " + $3->izena);
      delete $1;
      delete $3;

   }
   | adierazpena TEDO M adierazpena
   {
      kode.agOsatu($1->falseL, $3);
      $$ = new adi();
      $$->izena = "";
      $$->trueL = kode.bildu($1->trueL, $4->trueL);
      $$->falseL = $4->falseL;
      delete $1;
      delete $4;
   }
   | adierazpena TETA M adierazpena
   {
      kode.agOsatu($1->trueL, $3);
      $$ = new adi();
      $$->izena = "";
      $$->trueL = $4->trueL;
      $$->falseL = kode.bildu($1->falseL, $4->falseL);
      delete $1;
      delete $4;
   }
   | TEZ adierazpena
   {
      $$ = new adi();
      $$->izena = "";
      $$->trueL = $2->falseL;
      $$->falseL = $2->trueL;
      delete $2;
  }
   |TID
   {
      $$ = new adi();
      $$->izena = *$1;
      delete $1;
   }
   |TKTE_OSOKO
   {
      $$ = new adi();
      $$->izena = *$1;
      delete $1;
   }
   |TKTE_ERREAL
   {
      $$ = new adi();
      $$->izena = *$1;
      delete $1;
   }
   |TLPAREN adierazpena TRPAREN
   {
      $$ = $2;
   }
   ;

M: {$$ = kode.lortuErref();};

N: {
      ErrefLista *hur = new ErrefLista();
      hur->push_back(kode.lortuErref()); 
      kode.agGehitu("goto");
      $$ = hur;
   };

%%

