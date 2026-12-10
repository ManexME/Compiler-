#include "Kodea.h"

using namespace std;


/*****************/
/* Eraikitzailea */
/*****************/

Kodea::Kodea() {
  hurId = 1;
}


/************/
/* idBerria */
/************/

string Kodea::idBerria() {
    string idBe("%t");
    idBe += to_string(hurId++);
    return idBe;
}


/************/
/* agGehitu */
/************/

void Kodea::agGehitu(const string &agKatea) {
  string agindua;
  agindua = to_string(lortuErref()) + ": " + agKatea;
  aginduak.push_back(agindua);
}

/**********************/
/* erazagupenakGehitu */
/**********************/

void Kodea::erazagupenakGehitu(const IdLista &idIzenak, const string &motaIzena) {
  IdLista::const_iterator iter;
  for (iter=idIzenak.begin(); iter!=idIzenak.end(); iter++) {
    agGehitu(motaIzena + " " + *iter);
  }
}

/**********************/
/* parametroakGehitu  */
/**********************/

void Kodea::parametroakGehitu(const IdLista &idIzenak, const string &parMotaIzena, const string &motaIzena){ 
  IdLista::const_iterator iter;
  for (iter=idIzenak.begin(); iter!=idIzenak.end(); iter++) {
    agGehitu(parMotaIzena + "_" + motaIzena + " " + *iter);
  }
}

void Kodea::ag_definitu_parametroak(Kodea &kode,
                             const std::string &mota,
                             const std::string &par_mota,
                             const IdLista &izenak) {
    std::string lehenZatia;   // "val" edo "ref"
    std::string bigarrenZatia; // "int" edo "real"

    if (par_mota == "in") {
      lehenZatia = "val";
    }
    else {
      lehenZatia = "ref";   // "out" eta "in out" ref modura artzen dira
    }

    if (mota == "int") {
      bigarrenZatia = "int";
    }
    else{
      bigarrenZatia = "real";
    }

    kode.parametroakGehitu(izenak, lehenZatia, bigarrenZatia);
}

/***********/
/* agOsatu */
/***********/

void Kodea::agOsatu(ErrefLista &agZenbakiak, const int balioa) {
  string erref = " " + to_string(balioa);
  ErrefLista::iterator iter;
  for (iter = agZenbakiak.begin(); iter != agZenbakiak.end(); iter++) {
    aginduak[*iter-1].append(erref);
  }
}


/**********/
/* idatzi */
/**********/

void Kodea::idatzi() {
  vector<string>::const_iterator iter;
  for (iter = aginduak.begin(); iter != aginduak.end(); iter++) {
    cout << *iter << endl;
  }
}


/**************/
/* lortuErref */
/**************/

int Kodea::lortuErref() const {
    return aginduak.size() + 1;
}

IdLista Kodea::hasi_izen_lista(const std::string &izena){
  return IdLista{izena};
} 

IdLista Kodea::izen_lista_hutsa(){
  return IdLista{};
} 

IdLista Kodea::izenakBildu(const IdLista &a, const IdLista &b){
  IdLista bildura = a;
  bildura.insert(bildura.end(), b.begin(), b.end());
  return bildura;
}

ErrefLista Kodea::hasi_lista(const int ref){
  return ErrefLista{ref};
}

ErrefLista Kodea::lista_hutsa(){
  return ErrefLista();
}

ErrefLista Kodea::bildu(const ErrefLista &a, const ErrefLista &b){
  ErrefLista bildura = a;
  bildura.insert(bildura.end(), b.begin(), b.end());
  return bildura;
}





