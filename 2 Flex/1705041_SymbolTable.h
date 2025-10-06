#include <bits/stdc++.h>
#include <string>
#include <iterator>
#include <iostream>
using namespace std;

class SymbolInfo{

private:
    string name;
    string type;
    SymbolInfo* child;

public:
    SymbolInfo(string a, string b){
        name = b;
        type = a;
        child = NULL;
    }

    SymbolInfo(string a, string b, SymbolInfo* bleh){
        name = b;
        type = a;
        child = bleh;
    }

    string getName() {
        return name;
    }

    string getType() {
        return type;
    }

    SymbolInfo* getChild() {
        return child;
    }

    void setName(string a){
        name = a;
    }

    void setType(string a){
        type = a;
    }

    void setChild(SymbolInfo* a){
        child = a;
    }

    ~SymbolInfo(){
        child = NULL;
    }
};

class ScopeTable{

private:
    static int maxLevel;
    static vector<int> countLevel;

    string id;
    ScopeTable* parent;
    SymbolInfo** table;
    int level;
    int cnt;
    int bucketSize;



    int hashFunction(string name){
        int sum = 0;
        for(int i=0; i<name.size(); i++){
            sum += (int) name[i];
        }
        return (sum % bucketSize);
    }
    void editCountLevel(){
        countLevel.push_back(1);
    }
    void shrinkCountLevel(){
        maxLevel = level;
        while(countLevel.size() > maxLevel+1) countLevel.pop_back();
    }

public:
    ScopeTable(int b){
        level = 0;
        parent = NULL;
        bucketSize = b;

        table = new SymbolInfo*[bucketSize];
        for(int i=0; i<bucketSize; i++) table[i] = NULL;

        if(level > maxLevel){
            maxLevel = level;
            editCountLevel();
        }
        else countLevel[level]++;

        id = to_string(countLevel[level]);
    }

    ScopeTable(int b, ScopeTable* par){

        level = par -> getLevel() + 1;
        parent = par;
        bucketSize = b;

        table = new SymbolInfo*[bucketSize];
        for(int i=0; i<bucketSize; i++) table[i] = NULL;

        if(level > maxLevel){
            maxLevel = level;
            editCountLevel();
        }
        else countLevel[level]++;

        id = par->getId() + "." + to_string(countLevel[level]);
    }


    bool insert(SymbolInfo* a){

        if(lookUp(a->getName()) == NULL){

            int k = hashFunction(a->getName());

            SymbolInfo* cur = table[k];

            int p = 0;

            if(cur == NULL){
                table[k] = a;
                a->setChild(NULL);
                //cout << "Inserted in ScopeTable# " << id << " at position " << k << ", " << p << endl << endl;

                return true;
            }

            while(cur->getChild() != NULL) {
                cur = cur->getChild();
                p++;
            }

            cur->setChild(a);
            a->setChild(NULL);
            p++;

            //cout << "Inserted in ScopeTable# " << id << " at position " << k << ", " << p << endl << endl;

            return true;
        }
        else return false;
    }

    SymbolInfo* lookUp(string a){

        int k = hashFunction(a);
        SymbolInfo* cur = table[k];

        int p = 0;

        while(cur != NULL){
            if(cur->getName() == a) {
                //cout << "Found in ScopeTable# " << id << " at position " << k << ", " << p << endl << endl;
                return cur;
            }
            cur = cur->getChild();
            p++;
        }

        //cout << "Not found" << endl << endl;

        return NULL;
    }

    bool del(string a){

        SymbolInfo* ret = lookUp(a);

        if(ret == NULL) return false;
        else{
            int k = hashFunction(a);
            int p =0;

            if(table[k]->getName() == a){
                table[k] = table[k]->getChild();

                //cout << "Deleted Entry " << k << ", " << p << " from current ScopeTable" << endl << endl;
                delete ret;
                return true;
            }
            SymbolInfo* cur = table[k];
            while(1){

                if(cur->getChild()->getName() == a){
                    cur->setChild(cur->getChild()->getChild());
                    p++;
                    break;
                }
                else cur = cur->getChild();
                p++;
            }

            //cout << "Deleted Entry " << k << ", " << p << " from current ScopeTable" << endl << endl;
            delete ret;
            return true;
        }
    }

    string print(){

        string ret = "";
        ret += "ScopeTable # " + id + "\n";
        //cout << "ScopeTable # " << id << endl;

        SymbolInfo* cur;
        for(int i=0; i<bucketSize; i++){
            //cout << (i+1) << " -->  " ;

            cur = table[i];

            if(cur == NULL) continue;

            ret += " ";
            ret += to_string(i) + " --> "; 

            while(cur != NULL){
                //cout << "< " << cur->getName() << " : " << cur->getType() << " >  ";
                
                ret += "< " + cur->getName() + " : " + cur->getType() + "> ";
                cur = cur->getChild();
            }
            ret += "\n";
            //cout << endl;
        }
        ret += "\n\n";
        //cout << endl << endl;

        return ret;
    }

    //getter and setters!

    int getLevel(){
        return level;
    }

    string getId(){
        return id;
    }

    int getBucketSize(){
        return bucketSize;
    }

    ScopeTable* getParent(){
        return parent;
    }

    SymbolInfo** getTable(){
        return table;
    }

    void setLevel(int i){
        level = i;
    }

    void setId(string a){
        id = a;
    }

    void setBucketSize(int a){
        bucketSize = a;
    }

    void setParent(ScopeTable* par){
        parent = par;
        level = par -> getLevel() + 1;
    }

    void setTable(SymbolInfo** t){
        table = t;
    }

    ~ScopeTable(){

        SymbolInfo *temp, *cur;
        for(int i=0; i<bucketSize; i++){

            cur = table[i];
            while(cur != NULL){
                temp = cur->getChild();
                delete cur;
                cur = temp;
            }
        }
        delete[] table;
        shrinkCountLevel();
    }

    void printV(){
        cout << "printing the array " << countLevel.size() << endl;
        for(int i=0; i<countLevel.size(); i++) cout << countLevel[i] << " " ;
        cout << endl << endl;
    }
};

int ScopeTable::maxLevel = -1;
vector<int> ScopeTable::countLevel(0);

class SymbolTable{

private:
    int level;
    int bucketsize;
    ScopeTable* current;

public:
    SymbolTable(int b){
        level = 1;
        bucketsize = b;
        current = new ScopeTable(bucketsize);
    }

    bool enterScope(){
        level++;
        ScopeTable* temp = current;

        if(temp == NULL) current = new ScopeTable(bucketsize);
        else current = new ScopeTable(bucketsize, temp);

        //cout << "New ScopeTable with id " << current->getId() << " created" << endl << endl;

        return true;
    }

    bool exitScope(){

        if(current == NULL) return false;

        ScopeTable* temp = current;

        level--;
        current = current->getParent();

        //cout << "ScopeTable with id " << temp->getId() << " removed" << endl << endl;

        delete temp;

        if(current == NULL){
            level = 1;
            current = new ScopeTable(bucketsize);
        }
        return true;
    }

    bool insert(string token, string name){

        SymbolInfo *a = new SymbolInfo(token, name);

        if(current == NULL) return false;
        return current->insert(a);
    }
    
    bool insert(SymbolInfo* a){
        if(current == NULL) return false;
        return current->insert(a);
    }

    bool remove(string a){
        if(current == NULL) return false;
        return current->del(a);
    }

    SymbolInfo* lookUp(string a){

        SymbolInfo* ret = NULL;
        ScopeTable* cur = current;

        while(cur != NULL){
            ret = cur->lookUp(a);

            if(ret != NULL) break;
            else cur = cur->getParent();
        }
        return ret;
    }

    void printCurrentScope(){

        if(current != NULL) current->print();
    }

    string printAllScope(){
        //cout << "Printing all scope tables: " << endl;

        string s = "";

        ScopeTable* cur = current;
        while(cur != NULL){
            s += cur->print();
            cur = cur->getParent();
        }
        return s;
    }

    //getter and setters

    int getBucketSize(){
        return bucketsize;
    }

    int getLevel(){
        return level;
    }

    ScopeTable* getCurrent(){
        return current;
    }

    void setLevel(int l){
        level = l;
    }

    void setCurrent(ScopeTable* a){
        current = a;
    }

    void setBucketSize(int b){
        bucketsize = b;
    }

    ~SymbolTable(){
        while(current != NULL){
            ScopeTable* temp = current->getParent();
            delete current;
            current = temp;
        }
    }

};

