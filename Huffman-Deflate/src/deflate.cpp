#include "header/deflate.h"
#include <string>
#include <cmath>
#include <iostream>
#include <algorithm>
#include <stdexcept>

map<char,string>* huffmanchooser(string metin)
{
    long long int fixedboyut,variableboyut;
    map<char,int> tablo = frekansbulucu(metin);
    fixedboyut= variableboyut = tablo.size()*8;
    map<char,string> *fixedcodetable = new  map<char,string>();
    map<char,string> *variablecodetable = new map<char,string>();
    fixedtableolusturucu(tablo,fixedcodetable);
    huffmannodeolusturucu(variablecodetable,tablo);

    for (const auto& x : tablo)
    {
        fixedboyut+=((*fixedcodetable)[x.first].size())*x.second;
        variableboyut+=((*variablecodetable)[x.first].size())*x.second;
    }

    if(fixedboyut<variableboyut)
    {
       delete variablecodetable;
       return fixedcodetable;
    }

    delete fixedcodetable;
    return variablecodetable;
}
void deflate(string metin,int lz77bufferSize,int minhuffmanblocksize,string output)
{
    ofstream myfile;
    myfile.open(output);
    if (!myfile.is_open())
        throw runtime_error("Çıkış dosyası açılamadı: " + output);
    cout<<"basladi"<<endl;

    vector<deflateTableAndvalues *> deflatecompresseddata;
    vector<lz77out *> * tablo =  tolz77(metin,lz77bufferSize);
    string block = "";
    string block2 = "";
    int min = minhuffmanblocksize;
    int boyut = (int)tablo->size();
    int start = 0;
    int dynamicsize = std::min(min, boyut);
    double oran1;

    // Bütün token'lar bir bloğa yazılana kadar
    while (start < boyut)
    {
        block = DeflateParser(tablo, start, dynamicsize);
        oran1 = karhesaplayici(block);

        if (oran1 == -1000)
        {
            if ((dynamicsize - start) <= 10)
            {
                deflatecompresseddata.push_back(new deflateTableAndvalues);
                deflatecompresseddata.back()->table = NULL;
                deflatecompresseddata.back()->compressed_data
                    = DeflateParsernoncompress(tablo, start, dynamicsize);

                start = dynamicsize;
                dynamicsize = std::min(start + min, boyut);
            }
            else
            {
                dynamicsize -= 5;
            }
            continue;
        }
        block2 = DeflateParser(tablo, start, dynamicsize + 20);

        if (oran1 >= karhesaplayici(block2))
        {
            start = dynamicsize;
            dynamicsize = std::min(start + min, boyut);
            deflatecompresseddata.push_back(new deflateTableAndvalues);
            deflatecompresseddata.back()->table = huffmanchooser(block);
            deflatecompresseddata.back()->compressed_data = deflateprint(block, *deflatecompresseddata.back()->table);
        }
        else
        {
            dynamicsize = std::min(dynamicsize + 20, boyut);
        }
    }

    cout<<"bitti"<<endl;
    string c="";
    for(size_t i =0;i<deflatecompresseddata.size();i++){
        if(deflatecompresseddata.at(i)->table !=NULL)
        {
            for (const auto& x : *(deflatecompresseddata.at(i)->table))
            {
                c+=x.first;
            }
        }
    }

    // Hiçbir blok sıkışmadıysa (kısa metin) tabloyu bütün token'lardan çıkar
    if(c.empty())
    {
        c = DeflateParser(tablo, 0, boyut);
    }

    map<char,string>* bigtable = huffmanchooser(c);

    myfile <<"char      "<< "ascii       " << "code" <<endl;

    for (const auto& x : *bigtable)
    {
        if((int)x.first<0)
        {
            myfile << x.first << "  " <<256+((int)x.first) <<"     " << x.second <<endl;
            continue;
        }
        myfile << x.first << "  " <<(int)x.first <<"     " << x.second <<endl;
    }
    myfile.close();
    bool yazildi = !myfile.fail();

    delete bigtable;
    for (auto* x : deflatecompresseddata)
    {
        delete x->table;
        delete x;
    }
    for (auto* x : *tablo)
    {
        delete x;
    }
    delete tablo;

    if (!yazildi)
        throw runtime_error("Çıkış dosyası yazılamadı: " + output);
}

string deflateprint(string metin,map<char,string> table)
{
    string gonderi = "";
    for (size_t i = 0; i + 2 < metin.size();)
    {
        gonderi+="("+table[metin[i]]+","+table[metin[(i+1)]]+","+table[metin[(i+2)]]+")";
        i +=3;
    }
    return gonderi;
}

string DeflateParser(vector<lz77out *> *tablo,int startindex,int lastindex)
{
    string a = "";

    if(lastindex>(int)tablo->size())
    {
        lastindex=(int)tablo->size();
    }

    for(int i =startindex;i<lastindex;i++)
    {
        a += (char)tablo->at(i)->x;
        a += (char)tablo->at(i)->y;
        a+= tablo->at(i)->z;
    }

    return  a;
}

string DeflateParsernoncompress(vector<lz77out *> *tablo,int startindex,int lastindex)
{
    string a = "";
    if(lastindex>(int)tablo->size())
    {
        lastindex=(int)tablo->size();
    }
    for(int i =startindex;i<lastindex;i++)
    {
       a+='(';
       a += to_string(tablo->at(i)->x) ;
       a+= ',';
       a += to_string(tablo->at(i)->y);
       a+= ',';
       a+= tablo->at(i)->z;
       a+= ')';
    }
    return  a;
}

double karhesaplayici(string metin)
{
    double fixedboyut,variableboyut;
    map<char,int> tablo = frekansbulucu(metin);

    fixedboyut= variableboyut = tablo.size()*8;

    map<char,string> fixedcodetable;
    map<char,string> variablecodetable;

    fixedtableolusturucu(tablo,&fixedcodetable);
    huffmannodeolusturucu(&variablecodetable,tablo);

    for (const auto& x : tablo)
    {
        fixedboyut+=(fixedcodetable[x.first].size())*x.second;
        variableboyut+=(variablecodetable[x.first].size())*x.second;
    }

    if(((metin.size()*8)<fixedboyut)||((metin.size()*8)<variableboyut))
    {
        return -1000;
    }

    if(fixedboyut>variableboyut)
    {
        return (((metin.size()*8)-variableboyut)/(metin.size()*8))*100;
    }

    if(fixedboyut<variableboyut)
    {
        return (((metin.size()*8)-fixedboyut)/(metin.size()*8))*100;
    }

    else
    {
        return (((metin.size()*8)-variableboyut)/(metin.size()*8))*100;
    }
}
