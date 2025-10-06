%{
#include <bits/stdc++.h>
#include <iostream>
#include <stdlib.h>
#include <string>
#include "1705041_SymbolTable.h"
#define YYSTYPE SymbolInfo*

using namespace std;

    int yyparse(void);
    int yylex(void);
    extern FILE *yyin;

    FILE *f_in;
    FILE *f_log;
    FILE *f_error;


    int ScopeTable::maxLevel = -1;
    vector<int> ScopeTable::countLevel(0);
    
    SymbolTable *symbolTable = new SymbolTable(7);

    int line_count = 1;
    int error_count = 0;

    vector<SymbolInfo*> func_param;
    vector<SymbolInfo*> var_list;

    string retType = "";
    int specifying_func = 1;
    int var = 0;

    void yyerror(char *s)
    {
        
        fprintf(f_log, "Error at line %d: syntax error\n", line_count);
        fprintf(f_error, "Error at line %d: syntax error\n", line_count);
        error_count++;
    }

    void printError(string a){
        fprintf(f_error, "%s", a.c_str());
    }

    string toLowerCase(string s){
        string ret = "";

        for(int i=0; i<s.size(); i++) {
            if(s[i] >= 'A' && s[i] <= 'Z') ret += ( s[i] + 32 );
            else ret += s[i];
        }
        return ret;
    }

    void makeNegative(SymbolInfo *s){

        string v = s->getInfo()->getValue();
        string ret = s->getInfo()->getReturnType();

        if(ret == "int" || ret == ""){
            int val = (-1) * stoi(v);
            v = to_string(val);
        }
        else if(ret == "float"){
            float val = (-1) * stof(v);
            v = to_string(val);
        }        
        s->getInfo()->setValue(v);
    }

    void makeNot(SymbolInfo *s){

        string v = s->getInfo()->getValue();
        string ret = s->getInfo()->getReturnType();

        if(ret == "int" || ret == ""){
            int val = stoi(v);
            val = !val;
            v = to_string(val);
        }
        else if(ret == "float"){
            float val = stof(v);
            val = !val;
            v = to_string(val);
        }        
        s->getInfo()->setValue(v);
        s->getInfo()->setReturnType("int");
    }

    string compare(SymbolInfo *a, SymbolInfo *b, string oprtr){
        
        int v;

        if(a->getInfo()->getReturnType() == "float" || b->getInfo()->getReturnType() == "float"){

            float v1 = stof( a->getInfo()->getValue() );
            float v2 = stof( b->getInfo()->getValue() );

            if(oprtr == "<") v = v1 < v2;
            else if(oprtr == "<=") v = v1 <= v2;
            else if(oprtr == ">") v = v1 > v2;
            else if(oprtr == ">=") v = v1 >= v2;
            else if(oprtr == "==") v = v1 == v2;
            else if(oprtr == "!=") v = v1 != v2;
        }
        else {

            int v1 = stoi( a->getInfo()->getValue() );
            int v2 = stoi( b->getInfo()->getValue() );

            if(oprtr == "<") v = v1 < v2;
            else if(oprtr == "<=") v = v1 <= v2;
            else if(oprtr == ">") v = v1 > v2;
            else if(oprtr == ">=") v = v1 >= v2;
            else if(oprtr == "==") v = v1 == v2;
            else if(oprtr == "!=") v = v1 != v2;

        }

        return to_string(v);
    }

    string logicOperator(SymbolInfo *a, SymbolInfo *b, string oprtr){

        int v;

        if(a->getInfo()->getReturnType() == "float" || b->getInfo()->getReturnType() == "float"){

            float v1 = stof( a->getInfo()->getValue() );
            float v2 = stof( b->getInfo()->getValue() );

            if(oprtr == "&&") v = v1 && v2;
            else if(oprtr == "||") v = v1 || v2;
        }
        else {

            int v1 = stoi( a->getInfo()->getValue() );
            int v2 = stoi( b->getInfo()->getValue() );

            if(oprtr == "&&") v = v1 && v2;
            else if(oprtr == "||") v = v1 || v2;
        }

        return to_string(v);
    }

    void checkVoid(SymbolInfo *a, SymbolInfo *b){

        bool voidAse = false;

        if(a->getInfo()->getOkay() && a->getInfo()->getReturnType() == "void"){
            a->getInfo()->setOkay(false);
            voidAse = true;
        }

        if(b->getInfo()->getOkay() && b->getInfo()->getReturnType() == "void"){
            b->getInfo()->setOkay(false);
            voidAse = true;
        }

        if(voidAse){
                
            //show error
            fprintf(f_log, "Error at line %d: Void function used in expression\n\n", line_count);
            printError("Error at line " + to_string(line_count) + ": Void function used in expression" + "\n\n") ;
            error_count++;
        }

    }

    bool checkParameterList(){

        string xx = func_param[func_param.size()-1]->getName();
        for(int i=0; i<func_param.size()-1; i++){

            string x = func_param[i]->getName();
            if(x == xx) return false;
        }
        return true;
    }

%}

%token IF ELSE FOR WHILE DO BREAK INT CHAR FLOAT DOUBLE VOID RETURN SWITCH CASE DEFAULT CONTINUE ADDOP MULOP INCOP RELOP ASSIGNOP LOGICOP NOT LPAREN RPAREN LCURL RCURL LTHIRD RTHIRD COMMA SEMICOLON ID STRING CONST_INT CONST_CHAR CONST_FLOAT PRINTLN DECOP
%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE

%%

start: 
    program {
                fprintf(f_log, "Line %d: start : program\n", line_count);
                fprintf(f_log, "\n\n\n");
                symbolTable->printAllScope();                
            }
;


program: 
    program unit {
            $$ = new SymbolInfo("PROGRAM", $1->getName() + $2->getName());
            
            fprintf(f_log, "Line %d: program : program unit\n\n", line_count);
            fprintf(f_log, "%s\n", $$->getName().c_str());

        }
    | unit {
            $$ = new SymbolInfo("PROGRAM", $1->getName());
            
            fprintf(f_log, "Line %d: program : unit\n\n", line_count);
            fprintf(f_log, "%s\n", $$->getName().c_str());
        }
;



unit: 
    var_declaration {

            $$ = new SymbolInfo("UNIT", $1->getName());
            
            fprintf(f_log, "Line %d: unit : var_declaration\n\n", line_count);
            fprintf(f_log, "%s\n", $$->getName().c_str());

        }
    | func_declaration {

            $$ = new SymbolInfo("UNIT", $1->getName());
            
            fprintf(f_log, "Line %d: unit : func_declaration\n\n", line_count);
            fprintf(f_log, "%s\n", $$->getName().c_str());

        }
    | func_definition {

            $$ = new SymbolInfo("UNIT", $1->getName());
            
            fprintf(f_log, "Line %d: unit : func_definition\n\n", line_count);
            fprintf(f_log, "%s\n", $$->getName().c_str());

    }
;



func_declaration: 
    type_specifier ID LPAREN parameter_list RPAREN SEMICOLON {

                retType = "";
                bool okay = $4->getInfo()->getOkay();

                string listString = "";
                vector< SymbolInfo* > param_list;
                
                int index = 0;
                for(SymbolInfo* x : func_param){

                    listString += toLowerCase(x->getInfo()->getReturnType());
                    if(x->getName() != "") listString += " " + x->getName();
                    if(index != func_param.size() - 1) listString += ",";

                    param_list.push_back(x);
                    index++;
                }
                Info *info = new Info("function", $1->getName(), param_list, false);
                SymbolInfo *s = new SymbolInfo("FUNCTION", $2->getName(), info);

                func_param.clear();

                if(okay){
                    SymbolInfo *loc = symbolTable->lookUp(s);
                    
                    if(loc == NULL && $4->getInfo()->getOkay()) symbolTable->insert(s);
                    else if(loc != NULL) {

                        //AGE EKBAR DECLARE KORA ASE
                        fprintf(f_log, "Error at line %d: Multiple declaration of %s\n\n", line_count, $2->getName().c_str());
                        printError("Error at line " + to_string(line_count) + ": Multiple declaration of " + $2->getName() + "\n\n") ;
                        error_count++;
                    }
                }

                string line = $1->getName() + " " + $2->getName() + "(" + listString + ");\n";
                $$ = new SymbolInfo("FUNC_DECLARATION", line);
                $$->getInfo()->setOkay(false);

                fprintf(f_log, "Line %d: func_declaration : type_specifier ID LPAREN parameter_list RPAREN SEMICOLON\n\n", line_count);
                fprintf(f_log, "%s\n\n", $$->getName().c_str());
            }
    | type_specifier ID LPAREN RPAREN SEMICOLON {

                retType = "";

                string listString = "";
                vector< SymbolInfo* > param_list;
                
                Info *info = new Info("function", $1->getName(), param_list, false);
                SymbolInfo *s = new SymbolInfo("FUNCTION", $2->getName(), info);

                func_param.clear();

                SymbolInfo *loc = symbolTable->lookUp(s);

                if(loc == NULL) symbolTable->insert(s);
                else{

                    //AGE EKBAR DECLARE KORA ASE
                    fprintf(f_log, "Error at line %d: Multiple declaration of %s\n\n", line_count, $2->getName().c_str());
                    printError("Error at line " + to_string(line_count) + ": Multiple declaration of " + $2->getName() + "\n\n") ;
                    error_count++;
                }
                string line = $1->getName() + " " + $2->getName() + "(" + listString + ");\n";
                $$ = new SymbolInfo("FUNC_DECLARATION", line);

                fprintf(f_log, "Line %d: func_declaration : type_specifier ID LPAREN RPAREN SEMICOLON\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());                
            }
;


func_definition: 
    type_specifier ID LPAREN parameter_list RPAREN {

                var = line_count;
                bool okay = $4->getInfo()->getOkay();

                vector<SymbolInfo*> param_list;
                for(SymbolInfo* x : func_param) param_list.push_back(x);
                
                Info *info = new Info("function", $1->getName(), param_list, true);
                SymbolInfo *s = new SymbolInfo("FUNCTION", $2->getName(), info);

                if(!okay) specifying_func = -3;

                SymbolInfo *loc = symbolTable->lookUp(s);

                if(loc == NULL && okay){
                    specifying_func = 1;
                    symbolTable->insert(s);

                    symbolTable->enterScope();
                    for(SymbolInfo* x: param_list) symbolTable->insert(new SymbolInfo(x));
                }
                else if(okay){
                        //AGE DECLARE KORA HOISE
                    if(loc->getType() != "FUNCTION"){

                        //FUNCTION I NA
                        specifying_func = -4;
                    }
                    else if(loc->getInfo()->getSpecified()  && okay){

                        //AGE SPECIFIED ALREADY
                        specifying_func = 0;
                    }
                    else if(loc->getInfo()->getReturnType() != s->getInfo()->getReturnType()  && okay){

                        //RETURN TYPE MILE NAI
                        specifying_func = -2;
                    }
                    else if(! ( param_list.size() == loc->getInfo()->getParameterList().size() )){

                        //PARAMETER COUNT MILE NAI
                        specifying_func = -5;
                    }
                    else{

                        //AGE SPECIFIED NA
                        //PARAMETER CHECK

                        bool check = true;

                        check = ( param_list.size() == loc->getInfo()->getParameterList().size() );

                        if(check){

                            vector<SymbolInfo *> temp = loc->getInfo()->getParameterList();

                            for(int i=0; i<param_list.size(); i++){
                                check = check & (param_list[i]->getInfo()->getReturnType() == temp[i]->getInfo()->getReturnType());

                                if(!check) break;
                            }
                        }

                        if(check) {
                            specifying_func = 1;
                            loc->getInfo()->setSpecified(true);

                            symbolTable->enterScope();
                            for(SymbolInfo* x: param_list) symbolTable->insert(new SymbolInfo(x));
                        }
                        else specifying_func = -1;
                    }

                }
            } 
            compound_statement {

                if(specifying_func == 0){

                    //ALREADY SPECIFIED
                    fprintf(f_log, "Error at line %d: Multiple specification of %s\n\n", var, $2->getName().c_str());
                    printError("Error at line " + to_string(var) + ": Multiple specification of " + $2->getName() + "\n\n") ;
                    error_count++;

                }
                else if(specifying_func == -1){

                    //PARAMETER MILE NAI
                    fprintf(f_log, "Error at line %d: Parameters mismatch of %s\n\n", var, $2->getName().c_str());
                    printError("Error at line " + to_string(var) + ": Parameters mismatch of " + $2->getName() + "\n\n") ;
                    error_count++;

                }
                else if(specifying_func == -2){

                    //RETURN TYPE MILE NAI
                    fprintf(f_log, "Error at line %d: Return type mismatch with function declaration in function %s\n\n", var, $2->getName().c_str());
                    printError("Error at line " + to_string(var) + ": Return type mismatch with function declaration in function " + $2->getName() + "\n\n") ;
                    error_count++;

                }
                else if(specifying_func == -4){

                    //FUNCTION I NA
                    fprintf(f_log, "Error at line %d: Multiple declaration of %s\n\n", var, $2->getName().c_str());
                    printError("Error at line " + to_string(var) + ": Multiple declaration of " + $2->getName() + "\n\n") ;
                    error_count++;

                }
                else if(specifying_func == -5){

                    //FUNCTION E ARGUMENT COUNT MILE NA
                    fprintf(f_log, "Error at line %d: Total number of arguments mismatch with declaration in function %s\n\n", var, $2->getName().c_str());
                    printError("Error at line " + to_string(var) + ": Total number of arguments mismatch with declaration in function " + $2->getName() + "\n\n") ;
                    error_count++;

                }
                
                string line = $1->getName() + " " + $2->getName() + "(" + $4->getName() + ")\n" + $7->getName();
                $$ = new SymbolInfo("FUNC_DEFINITION", line);
                if(specifying_func == -3) $$->getInfo()->setOkay(false);
                    
                fprintf(f_log, "Line %d : func_definition : type_specifier ID LPAREN parameter_list RPAREN compound_statement\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());

                specifying_func = 1;
                func_param.clear();           
            }
    | type_specifier ID LPAREN RPAREN{

                    var = line_count;
                    vector<SymbolInfo*> param_list;
                    
                    Info *info = new Info("function", $1->getName(), param_list, true);
                    SymbolInfo *s = new SymbolInfo("FUNCTION", $2->getName(), info);

                    SymbolInfo *loc = symbolTable->lookUp(s);

                    if(loc == NULL){
                        specifying_func = 1;
                        symbolTable->insert(s);

                        symbolTable->enterScope();
                    }
                    else{
                            //AGE DECLARE KORA HOISE

                        if(loc->getType() != "FUNCTION"){

                            //FUNCTION I NA
                            specifying_func = -4;
                        }
                        else if(loc->getInfo()->getSpecified()){

                            //AGE SPECIFIED ALREADY
                            specifying_func = 0;
                        }
                        else if(loc->getInfo()->getReturnType() != s->getInfo()->getReturnType()){

                            //RETURN TYPE MILE NAI
                            specifying_func = -2;
                        }
                        else if(! ( param_list.size() == loc->getInfo()->getParameterList().size() )){

                            //PARAMETER COUNT MILE NAI
                            specifying_func = -5;
                        }
                        else{

                            //AGE SPECIFIED NA
                            //PARAMETER CHECK

                            bool check = true;

                            check = ( param_list.size() == loc->getInfo()->getParameterList().size() );

                            if(check) {
                                specifying_func = 1;
                                loc->getInfo()->setSpecified(true);

                                symbolTable->enterScope();
                            }
                            else specifying_func = -1;
                        }

                    }
                } 
                compound_statement {

                    if(specifying_func == 0){

                        //ALREADY SPECIFIED
                        fprintf(f_log, "Error at line %d : Multiple specification of %s\n\n", var, $2->getName().c_str());
                        printError("Error at line " + to_string(var) + ": Multiple specification of " + $2->getName() + "\n\n") ;
                        error_count++;
                    }
                    else if(specifying_func == -1){

                        //PARAMETER MILE NAI
                        fprintf(f_log, "Error at line %d : Parameters mismatch of %s\n\n", var, $2->getName().c_str());
                        printError("Error at line " + to_string(var) + ": Parameters mismatch of " + $2->getName() + "\n\n") ;
                        error_count++;
                    }
                    else if(specifying_func == -2){

                        //PARAMETER MILE NAI
                        fprintf(f_log, "Error at line %d : Return type mismatch with function declaration in function %s\n\n", var, $2->getName().c_str());
                        printError("Error at line " + to_string(var) + ": Return type mismatch with function declaration in function " + $2->getName() + "\n\n") ;
                        error_count++;

                    }
                    else if(specifying_func == -4){

                        //FUNCTION I NA
                        fprintf(f_log, "Error at line %d : Multiple declaration of %s\n\n", var, $2->getName().c_str());
                        printError("Error at line " + to_string(var) + ": Multiple declaration of " + $2->getName() + "\n\n") ;
                        error_count++;

                    }
                    else if(specifying_func == -5){

                        //FUNCTION E ARGUMENT COUNT NA
                        fprintf(f_log, "Error at line %d : Total number of arguments mismatch with declaration in function %s\n\n", var, $2->getName().c_str());
                        printError("Error at line " + to_string(var) + ": Total number of arguments mismatch with declaration in function " + $2->getName() + "\n\n") ;
                        error_count++;

                    }

                    string line = $1->getName() + " " + $2->getName() + "()\n" + $6->getName();
                    $$ = new SymbolInfo("FUNC_DEFINITION", line);

                    //fprintf(f_log, "%s", symbolTable->printAllScope().c_str());
                    fprintf(f_log, "Line %d : func_definition : type_specifier ID LPAREN RPAREN compound_statement\n\n", line_count);
                    fprintf(f_log, "%s\n", $$->getName().c_str());

                    specifying_func = 1;
                    func_param.clear(); 
                }
;



parameter_list: 
    parameter_list COMMA type_specifier ID {

                SymbolInfo* param = new SymbolInfo("ID", $4->getName());
                param->setInfo(new Info("variable", $3->getName()));
                func_param.push_back(param);

                bool okay = checkParameterList();
                if(!okay && $$->getInfo()->getOkay()){

                    //PRINT ERROR
                    fprintf(f_log, "Error at line %d: Multiple declaration of %s in parameter\n\n", line_count, $4->getName().c_str());
                    printError("Error at line " + to_string(line_count) + ": Multiple declaration of " + $4->getName() + " in parameter""\n\n") ;
                    error_count++;
                }
            
                $$->setName( $$->getName() + "," + $3->getName() + " " + $4->getName());
                $$->getInfo()->setOkay(okay & $$->getInfo()->getOkay());

                fprintf(f_log, "Line %d: parameter_list : parameter_list COMMA type_specifier ID\n\n", line_count);
                fprintf(f_log, "%s\n\n", $$->getName().c_str());
            }
    | parameter_list COMMA type_specifier {

                SymbolInfo* param = new SymbolInfo("ID", "");
                param->setInfo(new Info("variable", $3->getName()));
                func_param.push_back(param);
            
                $$->setName( $$->getName() + "," + $3->getName());

                fprintf(f_log, "Line %d: parameter_list : parameter_list COMMA type_specifier ID\n\n", line_count);
                fprintf(f_log, "%s\n\n", $$->getName().c_str());

            }
    | type_specifier ID {
        
                SymbolInfo* param = new SymbolInfo("ID", $2->getName());
                param->setInfo(new Info("variable", $1->getName()));
                func_param.push_back(param);
            
                $$ = new SymbolInfo("PARAMETER_LIST", $1->getName() + " " + $2->getName());

                fprintf(f_log, "Line %d: parameter_list : type_specifier ID\n\n", line_count);
                fprintf(f_log, "%s\n\n", $$->getName().c_str());
            }
    | type_specifier {

                SymbolInfo* param = new SymbolInfo("ID", "");
                param->setInfo(new Info("variable", $1->getName()));
                func_param.push_back(param);
            
                $$ = new SymbolInfo("PARAMETER_LIST", $1->getName());
                
                fprintf(f_log, "Line %d: parameter_list : type_specifier ID\n\n", line_count);
                fprintf(f_log, "%s\n\n", $$->getName().c_str());
            }
;


compound_statement:
    LCURL statements RCURL {

            $$ = new SymbolInfo("COMPOUND_STATEMENT", "{\n" + $2->getName() + "}\n");
            
            fprintf(f_log, "Line %d: compound_statement : LCURL statements RCURL\n\n\n", line_count);
            fprintf(f_log, "%s\n", $$->getName().c_str());

            if(specifying_func == 1) {
                fprintf(f_log, "%s", symbolTable->printAllScope().c_str());
                symbolTable->exitScope();
            }
        }
    | LCURL RCURL {

            $$ = new SymbolInfo("COMPOUND_STATEMENT", "{\n}\n\n");
                       
            fprintf(f_log, "Line %d: compound_statement : LCURL RCURL\n\n", line_count);
            fprintf(f_log, "%s\n", $$->getName().c_str());
            fprintf(f_log, "%s", symbolTable->printAllScope().c_str());

            if(specifying_func == 1) {
                fprintf(f_log, "%s", symbolTable->printAllScope().c_str());
                symbolTable->exitScope();
            }
        }
;



var_declaration: 
    type_specifier declaration_list SEMICOLON {

                retType = "";

                $3 = new SymbolInfo("SEMICOLON", ";");

                string line = $1->getName() + " " + $2->getName() + ";\n";
                $$ = new SymbolInfo("VAR_DECLARATION", line);
                
                if($1->getName() == "void") {

                    //VOID DATA TYPE;
                    fprintf(f_log, "Error at line %d: Variable type cannot be void\n\n", line_count);
                    printError("Error at line " + to_string(line_count) + ": Variable type cannot be void" + "\n\n") ;
                    error_count++;
                }
            
                fprintf(f_log, "Line %d: var_declaration : type_specifier declaration_list SEMICOLON\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());
            }
;




type_specifier: 
    INT {
            retType = "int";
            $$ = new SymbolInfo("INT", "int");
            
            fprintf(f_log, "Line %d: type_specifier : INT\n\n", line_count);
            fprintf(f_log, "%s\n\n",$$->getName().c_str());
        }
    | FLOAT {
            retType = "float";
            $$ = new SymbolInfo("FLOAT", "float");
            
            fprintf(f_log, "Line %d: type_specifier : FLOAT\n\n", line_count);
            fprintf(f_log, "%s\n\n",$$->getName().c_str());
        }
    | VOID {
            retType = "void";
            $$ = new SymbolInfo("VOID", "void");
            
            fprintf(f_log, "Line %d: type_specifier : VOID\n\n", line_count);
            fprintf(f_log, "%s\n\n",$$->getName().c_str());
        }
;



declaration_list: 
    declaration_list COMMA ID {

            SymbolInfo *sym = $3;            
            Info *info = new Info("id", retType);
            sym->setInfo(info);

            SymbolInfo *loc = symbolTable->lookUpInCurrent(sym);

            if(loc != NULL) {

                //ALREADY ASE ERROR;
                fprintf(f_log, "Error at line %d: Multiple declaration of %s\n\n", line_count, $3->getName().c_str());
                printError("Error at line " + to_string(line_count) + ": Multiple declaration of " + $3->getName() + "\n\n") ;
                error_count++;
            }
            else if(specifying_func == 1 && $1->getInfo()->getReturnType() != "void") symbolTable->insert(sym);

            $$->setName( $$->getName() + "," + $3->getName() );
                    
            fprintf(f_log, "Line %d: declaration_list : declaration_list COMMA ID\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());            
        }
    | declaration_list COMMA ID LTHIRD CONST_INT RTHIRD {

            int v = stoi($5->getName());

            SymbolInfo *sym = $3;

            Info *info = new Info("array", v, retType);

            sym->setInfo(info);
            sym->setType("ARRAY_ID");

            SymbolInfo *loc = symbolTable->lookUpInCurrent(sym);

            if(loc != NULL) {

                //ALREADY ASE ERROR;
                fprintf(f_log, "Error at line %d: Multiple declaration of %s\n\n", line_count, $3->getName().c_str());
                printError("Error at line " + to_string(line_count) + ": Multiple declaration of " + $3->getName() + "\n\n") ;
                error_count++;
            }
            else if(specifying_func == 1 && $1->getInfo()->getReturnType() != "void") symbolTable->insert(sym);

            $$->setName( $$->getName() + "," + sym->getName() + "[" + to_string(v) + "]" );
                
            fprintf(f_log, "Line %d: declaration_list : declaration_list COMMA ID LTHIRD CONST_INT RTHIRD\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());         
        }
    | ID {         

            SymbolInfo *sym = $1;            
            Info *info = new Info("id", retType);
            sym->setInfo(info);

            SymbolInfo *loc = symbolTable->lookUpInCurrent(sym);

            if(loc != NULL) {

                //ALREADY ASE ERROR;
                fprintf(f_log, "Error at line %d: Multiple declaration of %s\n\n", line_count, $1->getName().c_str());
                printError("Error at line " + to_string(line_count) + ": Multiple declaration of " + $1->getName() + "\n\n") ;
                error_count++;
            }
            else if(specifying_func == 1 && $1->getInfo()->getReturnType() != "void") symbolTable->insert(sym);

            $$ = new SymbolInfo("DECLARATION_LIST", $1->getName());
                
            fprintf(f_log, "Line %d: declaration_list : ID\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
            
        }
    | ID LTHIRD CONST_INT RTHIRD {

            int v = stoi($3->getName());

            SymbolInfo *sym = $1;
            Info *info = new Info("array", v, retType);

            sym->setInfo(info);
            sym->setType("ARRAY_ID");

            SymbolInfo *loc = symbolTable->lookUpInCurrent(sym);

            if(loc != NULL) {

                //ALREADY ASE ERROR;
                fprintf(f_log, "Error at line %d: Multiple declaration of %s\n\n", line_count, $1->getName().c_str());
                printError("Error at line " + to_string(line_count) + ": Multiple declaration of " + $1->getName() + "\n\n") ;
                error_count++;
            }
            else if(specifying_func == 1 && $1->getInfo()->getReturnType() != "void") symbolTable->insert(sym);

            $$ = new SymbolInfo("DECLARATION_LIST", sym->getName() + "[" + to_string(v) + "]");
                
            fprintf(f_log, "Line %d: declaration_list : ID LTHIRD CONST_INT RTHIRD\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
;



statements: 
    statement {
                $$ = new SymbolInfo("STATEMENTS", $1->getName() + "\n");
            
                fprintf(f_log, "Line %d: statements : statement\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());
        }
    | statements statement {

                $$->setName( $$->getName() + $2->getName() + "\n" );
            
                fprintf(f_log, "Line %d: statements : statements statement\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());

        }
;



statement: 
    var_declaration {

                $$ = new SymbolInfo("STATEMENT", $1->getName());
            
                fprintf(f_log, "Line %d: statement : var_declaration\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());
        }
    | expression_statement {

                $$ = new SymbolInfo("STATEMENT", $1->getName());
            
                fprintf(f_log, "Line %d: statement : expression_statement\n\n", line_count);
                fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
    | {
            symbolTable->enterScope();
        }
        compound_statement {
            
                $$ = new SymbolInfo("STATEMENT", $2->getName());
            
                fprintf(f_log, "Line %d: statement : compound_statement\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());
        }
    | FOR LPAREN expression_statement expression_statement expression RPAREN statement {

                $$ = new SymbolInfo("STATEMENT", "for(" + $3->getName() + $4->getName() + $5->getName() + ")" + $7->getName());
            
                fprintf(f_log, "Line %d: statement : FOR LPAREN expression_statement expression_statement expression RPAREN statement\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());
        }
    | IF LPAREN expression RPAREN statement %prec LOWER_THAN_ELSE {
        
                $$ = new SymbolInfo("STATEMENT", "if (" + $3->getName() + ")" + $5->getName());
            
                fprintf(f_log, "Line %d: statement : IF LPAREN expression RPAREN statement\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());
        }
    | IF LPAREN expression RPAREN statement ELSE statement{

                $$ = new SymbolInfo("STATEMENT", "if (" + $3->getName() + ")" + $5->getName() + "\nelse\n" + $7->getName());
            
                fprintf(f_log, "Line %d: statement : IF LPAREN expression RPAREN statement ELSE statement\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());
        }
    | WHILE LPAREN expression RPAREN statement{

                $$ = new SymbolInfo("STATEMENT", "while(" + $3->getName() + ")" + $5->getName());
            
                fprintf(f_log, "Line %d: statement : WHILE LPAREN expression RPAREN statement\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());
        }
    | PRINTLN LPAREN ID RPAREN SEMICOLON {

                SymbolInfo *loc = symbolTable->lookUp($3);
                if(loc == NULL){
                    fprintf(f_log, "Error at line %d: Undeclared variable %s\n\n", line_count, $3->getName().c_str());
                    printError("Error at line " + to_string(line_count) + ": Undeclared variable " + $3->getName() + "\n\n") ;
                    error_count++;
                }

                $$ = new SymbolInfo("STATEMENT", "printf(" + $3->getName() + ");");
            
                fprintf(f_log, "Line %d: statement : PRINTLN LPAREN ID RPAREN SEMICOLON\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());
        
        }
    | RETURN expression SEMICOLON{

                $$ = new SymbolInfo("STATEMENT", "return " + $2->getName() + ";");
            
                fprintf(f_log, "Line %d: statement : RETURN expression SEMICOLON\n\n", line_count);
                fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
;


expression_statement: 
    SEMICOLON {
            
            $$ = new SymbolInfo("EXPRESSION_STATEMENT", ";");
            $$->getInfo()->setType("expression_statement");

            fprintf(f_log, "Line %d: expression_statement : SEMICOLON\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

        }
    | expression SEMICOLON {
            
            $$ = $1;
            $$->setType("EXPRESSION_STATEMENT");
            $$->setName($$->getName() + ";");
            $$->getInfo()->setType("expression_statement");

            fprintf(f_log, "Line %d: expression_statement : expression SEMICOLON\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

        }
;



variable: 
    ID {
            SymbolInfo *s = $1;
            SymbolInfo *loc = symbolTable->lookUp(s);

            bool okay = true;

            if(loc == NULL && specifying_func == 1){

                //DECLARE KORA HOYNAI
                fprintf(f_log, "Error at line %d: Undeclared variable %s\n\n", line_count, $1->getName().c_str());
                printError("Error at line " + to_string(line_count) + ": Undeclared variable " + $1->getName() + "\n\n") ;
                error_count++;
                okay = false;            
            } 
            else if(loc != NULL && loc->getType() != "ID" && specifying_func == 1){

                //EI NAAME FUNCTION/ARRAY DECLARE KORA ASE
                fprintf(f_log, "Error at line %d: %s not an ID\n\n", line_count, $1->getName().c_str());
                printError("Error at line " + to_string(line_count) + ": " + $1->getName() + " is not an ID" + "\n\n") ;
                error_count++;
                okay = false;   
                
            }
            if(specifying_func != 1) okay = false;

            $$ = new SymbolInfo("VARIABLE", $1->getName());
            
            if(okay){
                $$->setInfo(new Info("variable", loc->getInfo()->getReturnType()));
                $$->getInfo()->setValue(loc->getInfo()->getValue());
            }
            else $$->getInfo()->setType("variable");

            $$->getInfo()->setOkay(okay);

            fprintf(f_log, "Line %d : variable : ID\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
    | ID LTHIRD expression RTHIRD {

            SymbolInfo *s = $1;
            int index = stoi( $3->getInfo()->getValue() );
            
            string indexString = $3->getInfo()->getValue();

            bool okay = true;
            SymbolInfo *loc = symbolTable->lookUp(s);

            if(loc == NULL && specifying_func == 1){

                //DECLARE KORA HOYNAI
                fprintf(f_log, "Error at line %d : Undeclared variable %s\n\n", line_count, $1->getName().c_str());
                printError("Error at line " + to_string(line_count) + ": Undeclared variable " + $1->getName() + "\n\n") ;
                error_count++;
                okay = false;   
            } 
            else if(loc != NULL && loc->getType() != "ARRAY_ID" && specifying_func == 1){

                //EI NAAME FUNCTION/VARIABLE DECLARE KORA ASE
                fprintf(f_log, "Error at line %d : %s not an array\n\n", line_count, $1->getName().c_str());
                printError("Error at line " + to_string(line_count) + ": " + $1->getName() + " is not array" + "\n\n") ;
                error_count++;
                okay = false;                  
            }
            else if(loc != NULL && $3->getInfo()->getReturnType() != "int" && specifying_func == 1){

                //INDEX INTEGER NA
                fprintf(f_log, "Error at line %d : Expression inside third brackets not an integer\n\n", line_count);
                printError("Error at line " + to_string(line_count) + ": Expression inside third brackets not an integer" + "\n\n") ;
                error_count++;
                okay = false;  
            }
            else if(loc != NULL && (index >= loc->getInfo()->getLength() || index < 0) && specifying_func == 1){
                
                //INDEX OUT OF BOUND
                fprintf(f_log, "Error at line %d : Index %d out of bound\n\n", line_count, index);
                printError("Error at line " + to_string(line_count) + ": Index " + to_string(index) + " out of bound" + "\n\n") ;
                error_count++;
                okay = false; 
            }
            if(specifying_func != 1) okay = false;

            $$ = new SymbolInfo("VARIABLE", $1->getName());
            
            if(okay){
                $$->setInfo(new Info("variable", loc->getInfo()->getReturnType()));
                $$->getInfo()->setIndex(index);
                $$->getInfo()->setValue(loc->getInfo()->getValue(index));
            }
            else $$->getInfo()->setType("variable");

            $$->getInfo()->setArrayName($1->getName());
            $$->getInfo()->setOkay(okay);
                
            $$->setName($1->getName() + "[" + indexString + "]");

            fprintf(f_log, "Line %d : variable : ID LTHIRD expression RTHIRD\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
;



expression: 
    logic_expression {
            
            $$ = $1;
            $$->setType("EXPRESSION");
            $$->getInfo()->setType("expression");

            fprintf(f_log, "Line %d: expression : logic_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

        }
    | variable ASSIGNOP logic_expression {
            
            $$ = $1;
            string name;
            $1->getInfo()->getArrayName() == "" ? name = $1->getName() : name = $1->getInfo()->getArrayName();

            bool okay = false;
            
            checkVoid($1, $3);

            $$->setType("EXPRESSION");
            $$->getInfo()->setType("expression");

            $$->setName($$->getName() + "=" + $3->getName());

            if($$->getInfo()->getOkay() && $3->getInfo()->getOkay()){

                okay = true;

                SymbolInfo *loc = symbolTable->lookUp(name);

                string v = $3->getInfo()->getValue();
                
                if($1->getInfo()->getReturnType() != $3->getInfo()->getReturnType() && $1->getInfo()->getReturnType() == "int"){

                    //TYPE MISMTACH
                    fprintf(f_log, "Error at line %d: Type Mismatch\n\n", line_count);
                    printError("Error at line " + to_string(line_count) + ": Type Mismatch" + "\n\n") ;
                    error_count++;
                    okay = false;
                }
                else{
                    if(loc->getType() == "ID") loc->getInfo()->setValue(v);
                    else if(loc->getType() == "ARRAY_ID") loc->getInfo()->setValue($1->getInfo()->getIndex(), v);
                    
                    $$->getInfo()->setValue(v);
                }
            }
            $$->getInfo()->setOkay(okay);
            if(!okay) $1->getInfo()->setReturnType("");

            fprintf(f_log, "Line %d : expression : variable ASSIGNOP logic_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
;



logic_expression: 
    rel_expression {
            
            $$ = $1;
            $$->setType("LOGIC_EXPRESSION");
            $$->getInfo()->setType("logic_expression");

            fprintf(f_log, "Line %d: logic_expression : rel_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
    | rel_expression LOGICOP rel_expression {
            
            checkVoid($1, $3);
            
            bool okay = $1->getInfo()->getOkay() && $3->getInfo()->getOkay();
            
            $$ = $1;

            if(okay){
                $$->getInfo()->setValue(logicOperator($1, $3, $2->getName()));
                $$->getInfo()->setReturnType("int");
            }
            else{
                $$->getInfo()->setValue("0");
                $$->getInfo()->setReturnType("");
            }
            $$->getInfo()->setOkay(okay); 

            $$->setType("LOGIC_EXPRESSION");
            $$->getInfo()->setType("logic_expression");
            $$->setName($1->getName() + $2->getName() + $3->getName());

            fprintf(f_log, "Line %d: logic_expression : rel_expression LOGICOP rel_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
;




rel_expression: 
    simple_expression {
            
            $$ = $1;
            $$->setType("REL_EXPRESSION");
            $$->getInfo()->setType("rel_expression");

            fprintf(f_log, "Line %d: rel_expression : simple_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
    | simple_expression RELOP simple_expression {
            
            checkVoid($1, $3);

            bool okay = $1->getInfo()->getOkay() && $3->getInfo()->getOkay();

            $$ = $1;

            if(okay){
                $$->getInfo()->setValue(compare($1, $3, $2->getName()));
                $$->getInfo()->setReturnType("int");
            }
            else{
                $$->getInfo()->setValue("0");
                $$->getInfo()->setReturnType("");
            }
            $$->getInfo()->setOkay(okay); 

            $$->setName($$->getName() + $2->getName() + $3->getName());
            $$->setType("REL_EXPRESSION");
            $$->getInfo()->setType("rel_expression");

            fprintf(f_log, "Line %d: rel_expression : simple_expression RELOP simple_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
;



simple_expression: 
    term {
            $$ = $1;
            $$->setType("SIMPLE_EXPRESSION");
            $$->getInfo()->setType("simple_expression");

            fprintf(f_log, "Line %d: simple_expression : term\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
    | simple_expression ADDOP term {
            $$ = $1;
            $$->setName($$->getName() + $2->getName() + $3->getName());

            checkVoid($1, $3);

            bool okay = $1->getInfo()->getOkay() && $3->getInfo()->getOkay();

            if(okay){
                float v, v1 = stof($1->getInfo()->getValue()), v2 = stof($3->getInfo()->getValue());
                $2->getName() == "+" ? v = v1+v2 : v = v1-v2;

                if($1->getInfo()->getReturnType() == "float" || $3->getInfo()->getReturnType() == "float" ){
                    $$->getInfo()->setReturnType("float");
                    $$->getInfo()->setValue(to_string( v ));
                }
                else {
                    $$->getInfo()->setValue(to_string( (int) v ));
                }
            }
            else{
                $$->getInfo()->setValue("0");
                $$->getInfo()->setReturnType("");
            }
            $$->getInfo()->setOkay(okay);            

            fprintf(f_log, "Line %d : simple_expression : simple_expression ADDOP term\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
;



term: 
    unary_expression {
            
            $$ = $1;
            $$->setType("TERM");
            $$->getInfo()->setType("term");

            fprintf(f_log, "Line %d: term : unary_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
    | term MULOP unary_expression {
            
            $$ = $1;
            $$->setName($$->getName() + $2->getName() + $3->getName());

            bool okay = false;
            
            checkVoid($1, $3);

            if($1->getInfo()->getOkay() && $3->getInfo()->getOkay()){

                okay = true;

                if($2->getName() == "%"){

                    if($1->getInfo()->getReturnType() == "int" && $3->getInfo()->getReturnType() == "int"){
                        
                        int v;
                        int v1 = stoi($1->getInfo()->getValue());
                        int v2 = stoi($3->getInfo()->getValue());

                        if(v2 == 0){
                            fprintf(f_log, "Error at line %d: Modulus by Zero\n\n", line_count);
                            printError("Error at line " + to_string(line_count) + ": Modulus by Zero" + "\n\n") ;
                            error_count++;
                            okay = false; 
                        }
                        else {
                            v = v1 % v2;

                            $$->getInfo()->setValue(to_string(v));
                            $$->getInfo()->setReturnType("int");
                        }
                    }
                    else{
                        fprintf(f_log, "Error at line %d : Non-Integer operand on modulus operator\n\n", line_count);
                        printError("Error at line " + to_string(line_count) + ": Non-Integer operand on modulus operator" + "\n\n") ;
                        error_count++;
                        okay = false;   
                    }
                }
                else{
                    float v = 0;
                    float v1 = stof($1->getInfo()->getValue()), v2 = stof($3->getInfo()->getValue());

                    if($2->getName() == "*") {
                        
                        v = v1 * v2;

                        if($1->getInfo()->getReturnType() == "float" || $3->getInfo()->getReturnType() == "float" ){
                            $$->getInfo()->setReturnType("float");
                            $$->getInfo()->setValue(to_string( v ));
                        }
                        else {
                            $$->getInfo()->setValue(to_string( (int) v ));
                            $$->getInfo()->setReturnType("int");
                        }
                    }
                    else{
                        if(v2 == 0){
                            fprintf(f_log, "Error at line %d: Division by Zero\n\n", line_count);
                            printError("Error at line " + to_string(line_count) + ": Division by Zero" + "\n\n") ;
                            error_count++;
                            okay = false; 
                        }
                        else{
                        
                            v = v1 / v2;

                            if($1->getInfo()->getReturnType() == "float" || $3->getInfo()->getReturnType() == "float" ){
                                $$->getInfo()->setReturnType("float");
                                $$->getInfo()->setValue(to_string( v ));
                            }
                            else {
                                $$->getInfo()->setValue(to_string( (int) v ));
                                $$->getInfo()->setReturnType("int");
                            }
                        }
                    }
                }
            }
            

            $$->getInfo()->setOkay(okay);
            if(!okay) {
                $$->getInfo()->setValue("0");
                $$->getInfo()->setReturnType("");
            }

            fprintf(f_log, "Line %d : term : term MULOP unary_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
;


unary_expression: 
    ADDOP unary_expression {

            $$ = $2;
            
            if($$->getInfo()->getReturnType() == "void"){
                
                //show error
                fprintf(f_log, "Error at line %d: Void function used in expression\n\n", line_count);
                printError("Error at line " + to_string(line_count) + ": Void function used in expression" + "\n\n") ;
                error_count++;

                $$->getInfo()->setOkay(false);
            }
            else if($1->getName() == "-") makeNegative($$);

            $$->setName($1->getName() + $$->getName());
            
            fprintf(f_log, "Line %d: unary_expression : ADDOP unary_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
    | NOT unary_expression {

            $$ = $2;

            if($$->getInfo()->getReturnType() == "void"){
                
                //show error
                fprintf(f_log, "Error at line %d: Void function used in expression\n\n", line_count);
                printError("Error at line " + to_string(line_count) + ": Void function used in expression" + "\n\n") ;
                error_count++;

                $$->getInfo()->setOkay(false);
            }
            else makeNot($$);

            $$->setName("!" + $$->getName());
            
            fprintf(f_log, "Line %d: unary_expression : NOT unary_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
    | factor {
            $$ = $1;

            $$->setType("UNARY_EXPRESSION");
            $$->getInfo()->setType("unary_expression");

            fprintf(f_log, "Line %d: unary_expression : factor\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
;



factor: 
    variable {
            $$ = $1;
            $$->setType("FACTOR");
            $$->getInfo()->setType("factor");

            fprintf(f_log, "Line %d: factor : variable\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
    | ID LPAREN argument_list RPAREN {

            SymbolInfo *s = $1;
            SymbolInfo *loc = symbolTable->lookUp(s);

            bool okay = true;

            if(loc == NULL){

                //DECLARE KORA HOYNAI
                fprintf(f_log, "Error at line %d: Undeclared function %s\n\n", line_count, $1->getName().c_str());
                printError("Error at line " + to_string(line_count) + ": Undeclared function " + $1->getName() + "\n\n") ;
                error_count++;
                okay = false;
                
            } 
            else if(loc->getType() != "FUNCTION"){
                
                //ETA TO FUNCTION NA
                fprintf(f_log, "Error at line %d: %s is not a function\n\n", line_count, $1->getName().c_str());
                printError("Error at line " + to_string(line_count) + ": " + $1->getName() + " is not a function" + "\n\n") ;
                error_count++;
                okay = false;
            }
            else if(!loc->getInfo()->getSpecified()){
                
                //EI FUNCTION SPECIFIED NA
                fprintf(f_log, "Error at line %d: Undefined function\n\n", line_count);
                printError("Error at line " + to_string(line_count) + ": Undefined function" + "\n\n") ;
                error_count++;
                okay = false;
            }

            if(okay){

                vector<SymbolInfo *> param_list = $3->getInfo()->getParameterList();
                vector<SymbolInfo *> temp_list = loc->getInfo()->getParameterList();

                okay = (param_list.size() == temp_list.size());
                int k;

                if(okay){
                    for(int i=0; i<param_list.size(); i++){
                        okay = okay & (param_list[i]->getInfo()->getReturnType() == temp_list[i]->getInfo()->getReturnType());

                        k = i;
                        if(!okay) break;
                    }

                    if(!okay) {

                        //PARAMETER MATCH KORE NAI
                        fprintf(f_log, "Error at line %d: Type mismatch, %s is not a %s\n\n", line_count, param_list[k]->getName().c_str(), temp_list[k]->getInfo()->getReturnType().c_str());
                        printError("Error at line " + to_string(line_count) + ": Type mismatch, " + param_list[k]->getName() + " is not a " + temp_list[k]->getInfo()->getReturnType() + "\n\n") ;
                        error_count++;
                    }
                }
                else{

                    //ARGUMENT NUMBER MATCH KORE NAI
                    fprintf(f_log, "Error at line %d: Total number of arguments mismatch in function %s\n\n", line_count, $1->getName().c_str());
                    printError("Error at line " + to_string(line_count) + ": Total number of arguments mismatch in function " + $1->getName() + "\n\n") ;
                    error_count++;
                }

            }

            $$ = new SymbolInfo("FACTOR", $1->getName() + "(" + $3->getName() + ")");
            $$->getInfo()->setType("factor");
            $$->getInfo()->setOkay(okay);

            if(okay) $$->getInfo()->setReturnType(loc->getInfo()->getReturnType());
            else $$->getInfo()->setReturnType("");

            fprintf(f_log, "Line %d : factor : ID LPAREN argument_list RPAREN\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
    | LPAREN expression RPAREN {

            $$ = $2;
            $$->setType("FACTOR");
            $$->getInfo()->setType("factor");

            $$->setName("(" + $$->getName() + ")");

            fprintf(f_log, "Line %d : factor : LPAREN expression RPAREN\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
    | CONST_INT {
            Info *constData = new Info("factor", "int");
            constData->setValue($1->getName());

            $$ = new SymbolInfo("FACTOR", $1->getName());
            $$->setInfo(constData);

            fprintf(f_log, "Line %d : factor : CONST_INT\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
    | CONST_FLOAT {

            Info *constData = new Info("factor", "float");
            constData->setValue($1->getName());

            $$ = new SymbolInfo("FACTOR", $1->getName());
            $$->setInfo(constData);
            
            fprintf(f_log, "Line %d : factor : CONST_FLOAT\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
    | variable INCOP {
            
            $$ = $1;
            string name;
            $1->getInfo()->getArrayName() == "" ? name = $1->getName() : name = $1->getInfo()->getArrayName();

            $$->setType("FACTOR");
            $$->getInfo()->setType("factor");

            $$->setName($$->getName() + "++");

            if($$->getInfo()->getOkay()){

                SymbolInfo *loc = symbolTable->lookUp(name);

                float val = stof( $1->getInfo()->getValue() );
                string v1, v2;

                $$->getInfo()->getReturnType() == "int" ? v1 = to_string((int) val) : v1 = to_string(val);

                val += 1;

                $$->getInfo()->getReturnType() == "int" ? v2 = to_string((int) val) : v2 = to_string(val);
                
                if(loc->getType() == "ID") loc->getInfo()->setValue(v2);
                else if(loc->getType() == "ARRAY_ID") loc->getInfo()->setValue($1->getInfo()->getIndex(), v2);
                
                $$->getInfo()->setValue(v1);
            }
            fprintf(f_log, "Line %d : factor : variable INCOP\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
    | variable DECOP {
            
            $$ = $1;
            string name;
            $1->getInfo()->getArrayName() == "" ? name = $1->getName() : name = $1->getInfo()->getArrayName();

            $$->setType("FACTOR");
            $$->getInfo()->setType("factor");

            $$->setName($$->getName() + "--");

            if($$->getInfo()->getOkay()){

                SymbolInfo *loc = symbolTable->lookUp(name);

                float val = stof( $1->getInfo()->getValue() );
                string v1, v2;

                $$->getInfo()->getReturnType() == "int" ? v1 = to_string((int) val) : v1 = to_string(val);

                val -= 1;

                $$->getInfo()->getReturnType() == "int" ? v2 = to_string((int) val) : v2 = to_string(val);
                
                if(loc->getType() == "ID") loc->getInfo()->setValue(v2);
                else if(loc->getType() == "ARRAY_ID") loc->getInfo()->setValue($1->getInfo()->getIndex(), v2);
                
                $$->getInfo()->setValue(v1);
            }
            fprintf(f_log, "Line %d : factor : variable DECOP\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
;




argument_list: 
    arguments {
            $$ = $1;
            $$->setType("ARGUMENT_LIST");
            $$->getInfo()->setType("argument_list");

            vector<SymbolInfo*> param_list;
            for(SymbolInfo *x : func_param) param_list.push_back(x);

            func_param.clear();
            $$->getInfo()->setParameterList(param_list);

            fprintf(f_log, "Line %d: argument_list : arguments\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        } 
    | {
            $$ = new SymbolInfo("ARGUMENT_LIST", "");
            $$->getInfo()->setType("argument_list");

            vector<SymbolInfo*> param_list;

            func_param.clear();
            $$->getInfo()->setParameterList(param_list);

            fprintf(f_log, "Line %d: argument_list : \n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

        }
;



arguments: 
    arguments COMMA logic_expression {

            $$ = $1;
            $$->setName( $$->getName() + "," + $3->getName());
            func_param.push_back($3);

            fprintf(f_log, "Line %d: arguments : arguments COMMA logic_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

        }
    | logic_expression {

            $$ = new SymbolInfo("ARGUMENTS", $1->getName());
            $$->getInfo()->setType("arguments");
            func_param.push_back($1);

            fprintf(f_log, "Line %d: arguments : logic_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
;

%%


void ending(){

    fprintf(f_log, "%s", symbolTable->printAllScope().c_str() );
    fprintf(f_log, "Total lines: %d\n", line_count );
    fprintf(f_log, "Total errors: %d\n", error_count );

}

int main(int argc,char *argv[])
{

	if((f_in=fopen(argv[1],"r"))==NULL)
	{
		printf("Cannot Open Input File.\n");
		return 0;
	}

	f_log= fopen("log.txt","w");
	f_error= fopen("error.txt","w");


	yyin=f_in;
	yyparse();
	ending();

	fclose(f_in);
	fclose(f_log);
	fclose(f_error);
	
	return 0;
}

