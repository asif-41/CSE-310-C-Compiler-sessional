%{
#include <bits/stdc++.h>
#include <iostream>
#include <stdlib.h>
#include <string>
#include "1705041_SymbolTable.h"
#include "optimizer.h"
#define YYSTYPE SymbolInfo*

using namespace std;

    int yyparse(void);
    int yylex(void);
    extern FILE *yyin;

    FILE *f_code;
    FILE *f_optimized;

    FILE *f_in;
    FILE *f_log;
    FILE *f_error;



    int ScopeTable::maxLevel = -1;
    vector<int> ScopeTable::countLevel(0);
    
    SymbolTable *symbolTable = new SymbolTable(7);

    int line_count = 1;
    int error_count = 0;

    vector<SymbolInfo*> func_param;
    vector<SymbolInfo*> arg_param;
    vector<SymbolInfo*> var_list;

    string retType = "";
    int specifying_func = 1;
    SymbolInfo *specifying_loc = NULL;
    int var = 0;
    int expVar = -1;




    struct variable{
        string name;
        string retType;
        int len;

        variable(string a, string b){
            name = a;
            retType = b;
            len = 0;
        }

        variable(string a, string b, int l){
            name = a;
            retType = b;
            len = l;
        }
    };

    int maxTemp = 0;
    vector<variable> variables;
    vector<int> curTempVariables;
    
    bool isRight = false;
    int labelCountCondition = 0;
    int labelCountLoop = 0;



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

    string toUpperCase(string s){
        string ret = "";

        for(int i=0; i<s.size(); i++) {
            if(s[i] >= 'a' && s[i] <= 'z') ret += ( s[i] - 32 );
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



    string newLabel(string type){

        string ret = "";

        if(type == "condition"){
            labelCountCondition++;
            ret += "IF_LABEL_" + to_string(labelCountCondition);
        }
        else if(type == "loop"){
            labelCountLoop++;
            ret += "LOOP_LABEL_" + to_string(labelCountLoop);
        }

        return ret;
    }

    int newTemp(){

        int ret = -1;
        if(curTempVariables.size() == maxTemp){
            ret = maxTemp;
            maxTemp++;
        }
        else{
            for(int i=0; i<curTempVariables.size(); i++){
                int k = curTempVariables[i];

                if(k != i){
                    ret = i;
                    break;
                }
            }
            if(ret == -1) ret = curTempVariables.size();
        }
        curTempVariables.push_back(ret);
        sort(curTempVariables.begin(), curTempVariables.end());

        specifying_loc->getInfo()->addTemp(ret);
        return ret;
    }

    void removeTemp(int k){

        if(k == -1) return ;

        for(int i=0; i<curTempVariables.size(); i++){
            if(curTempVariables[i] == k){

                curTempVariables.erase(i + curTempVariables.begin());
                return ;
            }
        }
    }




    string codeDeclareVariables(){

        string ret = "";

        for(int i=0; i<variables.size(); i++){
            
            variable v = variables[i];

            string line = "\t" + v.name + " ";

            if(v.retType == "int" || v.retType == "float") line += "DW ";
            else if(v.retType == "char") line += "DB ";

            if(v.len == 0) line += "?\n";
            else {
                line += to_string(v.len) + " DUP(";
                if(v.retType == "int" || v.retType == "float") line += "0)\n";
                else line += "\'e\')\n";
            
                line += "\t" + v.name + "_len DW " + to_string(v.len) + "\n";
            }
            
            ret += line;
        }
        ret += "\n\n";

        for(int i=0; i<maxTemp; i++) ret += "\tt_" + to_string(i) + " DW " + "?\n";
        ret += "\n\n";

        return ret;
    }

    string codeInitializer(){

        string ret = "";
        ret += "\n";
        ret += ".MODEL SMALL\n\n";
        ret += ".STACK 100H\n\n";
        ret += ".DATA\n\n";
        ret += "\tLF EQU 0Ah\n";
        ret += "\tNL EQU 0Dh\n";
        ret += "\tNewline DB LF, NL, \"$\"\n";
        ret += "\tSpace DB \" $\"";
        ret += "\n\n";
        ret += "\tLen DW ?\n";
        ret += "\tRetVar DW ?";
        ret += "\n\n";
        ret += codeDeclareVariables();
        ret += ".CODE\n\n";
        ret += "PROC MAIN\n\n";
        ret += "\tMOV AX, @DATA\n";
        ret += "\tMOV DS, AX\n\n";

        ret += "\tCALL MAIN_FUNC\n";

        return ret;
    }

    string codeMainEnding(){

        string ret = "";
        ret += "\n";
        ret += "\tMOV AH, 4Ch\n";
        ret += "\tINT 21h\n\n";
        ret += "ENDP MAIN\n\n\n\n";

        return ret;
    }

    string combineCode(string codeA, string codeB, int newlines){

        if(codeA == "" && codeB == "") return "";
        else if(codeB == "") return codeA;
        else if(codeA == "") return codeB;
        else{
            string ret = codeA;

            for(int i=0; i<newlines; i++) ret += "\n";
            ret += codeB;

            return ret;
        }

    }

    string getRelopFunc(){

        string ret = "\n\n\n";
        
        ret += "PROC RELOP_FUNC\n\n";
        ret += "\tCMP CX, 1d\n";
        ret += "\tJE COMPARE_GREATER\n\n"; 
        ret += "\tCMP CX, 2d\n";
        ret += "\tJE COMPARE_GREATER_EQUAL\n\n"; 
        ret += "\tCMP CX, 3d\n";
        ret += "\tJE COMPARE_SMALLER\n\n"; 
        ret += "\tCMP CX, 4d\n";
        ret += "\tJE COMPARE_SMALLER_EQUAL\n\n"; 
        ret += "\tCMP CX, 5d\n";
        ret += "\tJE COMPARE_EQUAL\n\n"; 
        ret += "\tCMP CX, 6d\n";
        ret += "\tJE COMPARE_NOT_EQUAL\n\n"; 
        ret += "\tJMP COMPARE_EXIT\n\n\n";

        ret += "\tCOMPARE_GREATER:\t\t\t;\tA > B\n";
        ret += "\t\tCMP AX, BX\n";
        ret += "\t\tJG COMPARE_SET\n";
        ret += "\t\tJMP COMPARE_RESET\n\n";

        ret += "\tCOMPARE_GREATER_EQUAL:\t\t\t;\tA >= B\n";
        ret += "\t\tCMP AX, BX\n";
        ret += "\t\tJGE COMPARE_SET\n";
        ret += "\t\tJMP COMPARE_RESET\n\n";

        ret += "\tCOMPARE_SMALLER:\t\t\t;\tA < B\n";
        ret += "\t\tCMP AX, BX\n";
        ret += "\t\tJL COMPARE_SET\n";
        ret += "\t\tJMP COMPARE_RESET\n\n";

        ret += "\tCOMPARE_SMALLER_EQUAL:\t\t\t;\tA <= B\n";
        ret += "\t\tCMP AX, BX\n";
        ret += "\t\tJLE COMPARE_SET\n";
        ret += "\t\tJMP COMPARE_RESET\n\n";

        ret += "\tCOMPARE_EQUAL:\t\t\t;\tA == B\n";
        ret += "\t\tCMP AX, BX\n";
        ret += "\t\tJE COMPARE_SET\n";
        ret += "\t\tJMP COMPARE_RESET\n\n";

        ret += "\tCOMPARE_NOT_EQUAL:\t\t\t;\tA != B\n";
        ret += "\t\tCMP AX, BX\n";
        ret += "\t\tJNE COMPARE_SET\n";
        ret += "\t\tJMP COMPARE_RESET\n\n";

        ret += "\tCOMPARE_SET:\t\t\t;\tAX = 1\n";
        ret += "\t\tMOV AX, 1h\n";
        ret += "\t\tJMP COMPARE_EXIT\n\n";

        ret += "\tCOMPARE_RESET:\t\t\t;\tAX = 0\n";
        ret += "\t\tMOV AX, 0h\n\n";

        ret += "\tCOMPARE_EXIT:\n";
        ret += "\t\tRET\n\n";

        ret += "ENDP RELOP_FUNC";

        return ret;
    }

    string getPrintNumbersFunc(){
        
        string ret = "\n\n\n";
        
        ret += "PROC PRINT_NUMBERS_FUNC\t\t\t;\tPRINTS NUMBERS IN ARRAY BX WITH LEN Len\n\n";
        ret += "\tPUSH AX\n\n";

        ret += "\tPRINT_NUMBERS_FUNC_LOOP:\n\n";
        ret += "\t\tCMP Len, 0h\n";
        ret += "\t\tJE PRINT_NUMBERS_FUNC_LOOP_EXIT\n\n";

        ret += "\t\tMOV AX, [BX]\n";
        ret += "\t\tADD BX, 2d\n";
        ret += "\t\tSUB Len, 1d\n\n";

        ret += "\t\tCALL PRINT_NUMBER_FUNC\n";
        ret += "\t\tCALL PRINT_SPACE_FUNC\n";
        ret += "\t\tJMP PRINT_NUMBERS_FUNC_LOOP\n\n";

        ret += "\tPRINT_NUMBERS_FUNC_LOOP_EXIT:\n";
        ret += "\t\tCALL PRINT_NEWLINE_FUNC\n\n";

        ret += "\tPOP AX\n";
        ret += "\tRET\n\n";

        ret += "ENDP PRINT_NUMBERS_FUNC";

        return ret;
    }

    string getPrintNumberFunc(){
        
        string ret = "\n\n\n";
        
        ret += "PROC PRINT_NUMBER_FUNC\t\t\t;\tPRINTS NUMBER STORED IN AX\n\n";
        ret += "\tPUSH BX\n";
        ret += "\tPUSH CX\n";
        ret += "\tPUSH DX\n\n";

        ret += "\tMOV CX, AX\n";
        ret += "\tSHR CX, 15d\n\n";
        ret += "\tCMP CX, 1d\n";
        ret += "\tJNE PRINT_NUMBER_FUNC_OKAY\n\n";


        ret += "\tNOT AX\n";
        ret += "\tADD AX, 1d\n";
        ret += "\tPUSH AX\n\n";

        ret += "\tMOV DL, \"-\"\n";
        ret += "\tMOV AH, 2h\n";
        ret += "\tINT 21h\n\n";

        ret += "\tPOP AX\n\n";
        ret += "\tPRINT_NUMBER_FUNC_OKAY:\n\n";

        ret += "\tMOV CX, 0h\n";
        ret += "\tMOV BX, 10d\n\n";

        ret += "\tPRINT_NUMBER_FUNC_LOOP:\n\n";
        ret += "\t\tMOV DX, 0h\n";
        ret += "\t\tDIV BX\n\n";

        ret += "\t\tPUSH DX\n";
        ret += "\t\tADD CX, 1h\n\n";

        ret += "\t\tCMP AX, 0h\n";
        ret += "\t\tJNE PRINT_NUMBER_FUNC_LOOP\n\n";

        ret += "\tPRINT_NUMBER_FUNC_DIGIT_LOOP: \n\n";
        ret += "\t\tPOP DX\n";
        ret += "\t\tMOV AH, 2h\n";
        ret += "\t\tADD DL, 48d\n";
        ret += "\t\tINT 21h\n\n";

        ret += "\t\tSUB CX, 1h\n";
        ret += "\t\tCMP CX, 0h\n";
        ret += "\t\tJNE PRINT_NUMBER_FUNC_DIGIT_LOOP\n\n";

        ret += "\tPOP DX\n";
        ret += "\tPOP CX\n";
        ret += "\tPOP BX\n\n";
        ret += "\tRET\n\n";
        ret += "ENDP PRINT_NUMBER_FUNC";

        return ret;
    }

    string getNewLineFunc(){
        
        string ret = "\n\n\n";
        
        ret += "PROC PRINT_NEWLINE_FUNC\n\n";
        ret += "\tPUSH AX\n";
        ret += "\tPUSH DX\n\n";
        ret += "\tMOV AH, 9h\n";
        ret += "\tLEA DX, Newline\n";
        ret += "\tINT 21h\n\n";
        ret += "\tPOP DX\n";
        ret += "\tPOP AX\n\n";
        ret += "\tRET\n\n";
        ret += "ENDP PRINT_NEWLINE_FUNC";

        return ret;
    }

    string getPrintSpaceFunc(){
        
        string ret = "\n\n\n";
        
        ret += "PROC PRINT_SPACE_FUNC\n\n";
        ret += "\tPUSH AX\n";
        ret += "\tPUSH DX\n\n";
        ret += "\tMOV AH, 9h\n";
        ret += "\tLEA DX, Space\n";
        ret += "\tINT 21h\n\n";
        ret += "\tPOP DX\n";
        ret += "\tPOP AX\n\n";
        ret += "\tRET\n\n";
        ret += "ENDP PRINT_SPACE_FUNC\n\n";

        return ret;
    }

    string getPrintIdCode(SymbolInfo *s, SymbolInfo *loc){

        string code = "";

        if(loc->getInfo()->getLength() == -1){
            code += "\t\t; PRINTLN(" + s->getName() + ")\n";
            code += "\tPUSH AX\n\n";
            code += "\tMOV AX, " + loc->getInfo()->getVariableName() + "\n";
            code += "\tCALL PRINT_NUMBER_FUNC\n";
            code += "\tCALL PRINT_NEWLINE_FUNC\n\n";
            code += "\tPOP AX\n";
            code += "\t\t; PRINTLN(" + s->getName() + ") DONE\n\n";
        }
        else {

            code += "\t\t; PRINTLN(" + s->getName() + ")\n";
            code += "\tPUSH BX\n";
            code += "\tPUSH Len\n\n";

            code += "\tMOV BX, " + loc->getInfo()->getVariableName() + "_len\n";
            code += "\tMOV Len, BX\n\n";

            code += "\tLEA BX, " + loc->getInfo()->getVariableName() + "\n";
            code += "\tCALL PRINT_NUMBERS_FUNC\n\n";

            code += "\tPOP Len\n";
            code += "\tPOP BX\n";
            code += "\t\t; PRINTLN(" + s->getName() + ") DONE\n\n";
        }

        return code;
    }



    string getFunctions(){

        string ret = getRelopFunc();
        ret += getPrintNumbersFunc();
        ret += getPrintNumberFunc();
        ret += getNewLineFunc();
        ret += getPrintSpaceFunc();

        return ret;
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

                string code = codeInitializer();
                code += codeMainEnding();
                code += $1->getCode();
                $$->setCode(code); 

                if(error_count == 0) fprintf(f_code, "%s\n", $1->getCode().c_str());      
            }
;


program: 
    program unit {
            $$ = new SymbolInfo("PROGRAM", $1->getName() + $2->getName());

            $$->setCode(combineCode($1->getCode(), $2->getCode(), 4));
            
            fprintf(f_log, "Line %d: program : program unit\n\n", line_count);
            fprintf(f_log, "%s\n", $$->getName().c_str());
        }
    | unit {
            $$ = new SymbolInfo("PROGRAM", $1->getName());
            $$->setCode($1->getCode());
            
            fprintf(f_log, "Line %d: program : unit\n\n\n\n", line_count);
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
            $$->setCode($1->getCode());
            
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
                    specifying_loc = s;

                    symbolTable->enterScope();
                    for(SymbolInfo* x: param_list) {

                        SymbolInfo *temp = new SymbolInfo(x);
                        string variableName = x->getName() + "_" + symbolTable->getCurrentId();
                        string retType = x->getInfo()->getReturnType();

                        x->getInfo()->setVariableName(variableName);

                        symbolTable->insert(new SymbolInfo(x));

                        variable v = variable(variableName, retType);
                        variables.push_back(v);
                    }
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
                            specifying_loc = loc;
                            loc->getInfo()->setSpecified(true);

                            symbolTable->enterScope();
                            for(SymbolInfo* x: param_list) {

                                SymbolInfo *temp = new SymbolInfo(x);
                                string variableName = x->getName() + "_" + symbolTable->getCurrentId();
                                string retType = x->getInfo()->getReturnType();

                                x->getInfo()->setVariableName(variableName);

                                symbolTable->insert(new SymbolInfo(x));

                                variable v = variable(variableName, retType);
                                variables.push_back(v);
                            }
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

                if(specifying_func == 1){ 
                    string name = toUpperCase($2->getName());
                    if(name == "MAIN") name += "_FUNC";

                    string code = "PROC " + name + "\t\t;\t" + $1->getName() + " " + $2->getName() + "(" + $4->getName() + ")" + "\n\n";
                    code += "\tPUSH AX\n";
                    code += "\tPUSH BX\n";
                    code += "\tPUSH CX\n";
                    code += "\tPUSH DX\n";

                    set<int> tempList = specifying_loc->getInfo()->getTempList();
                    set<int>::iterator tempListItr;
                    for(tempListItr = tempList.begin(); tempListItr != tempList.end(); tempListItr++)
                        code += "\tPUSH t_" + to_string(*tempListItr) + "\n";

                    code += "\n";
                    code += $7->getCode();

                    

                    //if(specifying_loc->getInfo()->getHasReturned() == false){
                        

                        code += "\t" + name + "_RETURN" + ":\n\n";

                        set<int>::reverse_iterator tempListRItr;
                        for(tempListRItr = tempList.rbegin(); tempListRItr != tempList.rend(); tempListRItr++)
                            code += "\tPOP t_" + to_string(*tempListRItr) + "\n";

                        code += "\tPOP DX\n";
                        code += "\tPOP CX\n";
                        code += "\tPOP BX\n";
                        code += "\tPOP AX\n\n";
                        
                        code += "\tRET\n\n";
                    //}
                    code += "ENDP " + name;

                    $$->setCode(code);  
                }
                specifying_func = 1;
                specifying_loc = NULL;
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
                        specifying_loc = s;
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
                                specifying_loc = loc;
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

                    if(specifying_func == 1){   

                        string name = toUpperCase($2->getName());
                        if(name == "MAIN") name += "_FUNC";

                        string code = "PROC " + name + "\t\t;\t" + $1->getName() + " " + $2->getName() + "()" + "\n\n";
                        code += "\tPUSH AX\n";
                        code += "\tPUSH BX\n";
                        code += "\tPUSH CX\n";
                        code += "\tPUSH DX\n";

                        set<int> tempList = specifying_loc->getInfo()->getTempList();
                        set<int>::iterator tempListItr;
                        for(tempListItr = tempList.begin(); tempListItr != tempList.end(); tempListItr++)
                            code += "\tPUSH t_" + to_string(*tempListItr) + "\n";

                        code += "\n";
                        code += $6->getCode();

                        //if(specifying_loc->getInfo()->getHasReturned() == false){
                            
                            code += "\t" + name + "_RETURN" + ":\n\n";
                        
                            set<int>::reverse_iterator tempListRItr;
                            for(tempListRItr = tempList.rbegin(); tempListRItr != tempList.rend(); tempListRItr++)
                                code += "\tPOP t_" + to_string(*tempListRItr) + "\n";

                            code += "\tPOP DX\n";
                            code += "\tPOP CX\n";
                            code += "\tPOP BX\n";
                            code += "\tPOP AX\n\n";
                            
                            code += "\tRET\n\n";
                        //}
                        code += "ENDP " + name;

                        $$->setCode(code);  
                    }

                    specifying_func = 1;
                    specifying_loc = NULL;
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

                $$->setCode($2->getCode());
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
    | type_specifier ADDOP {
            $$ = $1;
            yyerror(NULL);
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
            else if(specifying_func == 1 && $1->getInfo()->getReturnType() != "void") 
            {
                string variableName = $3->getName() + "_" + symbolTable->getCurrentId();
                sym->getInfo()->setVariableName(variableName);

                symbolTable->insert(sym);
                variable v = variable(variableName, retType);
                variables.push_back(v);
            }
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
            else if(specifying_func == 1 && $1->getInfo()->getReturnType() != "void") 
            {
                string variableName = $3->getName() + "_" + symbolTable->getCurrentId();
                sym->getInfo()->setVariableName(variableName);

                symbolTable->insert(sym);

                variable vv = variable(variableName, retType, v);
                variables.push_back(vv);
            }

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
            else if(specifying_func == 1 && $1->getInfo()->getReturnType() != "void")   
            {
                string variableName = $1->getName() + "_" + symbolTable->getCurrentId();
                sym->getInfo()->setVariableName(variableName);

                symbolTable->insert(sym);
                variable v = variable(variableName, retType);
                variables.push_back(v);
            }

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
            else if(specifying_func == 1 && $1->getInfo()->getReturnType() != "void") 
            {
                string variableName = $1->getName() + "_" + symbolTable->getCurrentId();
                sym->getInfo()->setVariableName(variableName);

                symbolTable->insert(sym);

                variable vv = variable(variableName, retType, v);
                variables.push_back(vv);
            }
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

                $$->setCode($1->getCode());
        }
    | statements statement {

                $$->setName( $$->getName() + $2->getName() + "\n" );
            
                fprintf(f_log, "Line %d: statements : statements statement\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());

                $$->setCode(combineCode($1->getCode(), $2->getCode(), 1));
        }
;

ifConflict:{
            removeTemp(expVar);
            expVar = -1;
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

                string code = "\t\t; " + $$->getName() + "\n";
                code += $1->getCode();
                code += "\t\t; " + $$->getName() + " DONE\n\n";
                
                $$->setCode(code);
        }
    | {
            symbolTable->enterScope();
        }
        compound_statement {
            
                $$ = new SymbolInfo("STATEMENT", $2->getName());
            
                fprintf(f_log, "Line %d: statement : compound_statement\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());

                $$->setCode($2->getCode());
        }
    | FOR LPAREN expression_statement expression_statement expression RPAREN {
            removeTemp($5->getInfo()->getTempVariableId());
            expVar = -1;
        } statement {

                $$ = new SymbolInfo("STATEMENT", "for(" + $3->getName() + $4->getName() + $5->getName() + ")" + $8->getName());
            
                fprintf(f_log, "Line %d: statement : FOR LPAREN expression_statement expression_statement expression RPAREN statement\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());

                string label = newLabel("loop");
                
                string code = "";
                code += "\t\t;\t for (" + $3->getName() + $4->getName() + $5->getName() + ")" + "\n";

                code += $3->getCode() + "\n";
                code += "\t" + label + ":\n";

                code += $4->getCode() + "\n";

                if($4->getInfo()->getTempVariableId() != -1) code += "\tCMP t_" + to_string($4->getInfo()->getTempVariableId()) + ", 0d\n";
                else code += "\tCMP " + $4->getInfo()->getVariableName() + ", 0d\n";

                code += "\tJE " + label + "_EXIT\n\n";

                code += $8->getCode();

                code += $5->getCode() + "\n";
                code += "\tJMP " + label + "\n\n";

                code += "\t" + label + "_EXIT:\n\n";

                code += "\t\t;\t for (" + $3->getName() + $4->getName() + $5->getName() + ") DONE" + "\n\n";
                $$->setCode(code);
        }
    | IF LPAREN expression RPAREN ifConflict statement %prec LOWER_THAN_ELSE {
        
                $$ = new SymbolInfo("STATEMENT", "if (" + $3->getName() + ")" + $6->getName());
            
                fprintf(f_log, "Line %d: statement : IF LPAREN expression RPAREN statement\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());

                string label = newLabel("condition");
                
                string code = "";
                code += "\t\t;\t if (" + $3->getName() + ")" + "\n";

                code += $3->getCode() + "\n\n";
                
                if($3->getInfo()->getTempVariableId() != -1) code += "\tCMP t_" + to_string($3->getInfo()->getTempVariableId()) + ", 0d\n";
                else code += "\tCMP " + $3->getInfo()->getVariableName() + ", 0d\n";

                code += "\tJE " + label + "_EXIT\n\n";
                code += "\t" + label + ":\n";

                code += $6->getCode() + "\n";

                code += "\t" + label + "_EXIT:\n\n";
                
                code += "\t\t;\t if (" + $3->getName() + ") DONE" + "\n\n";
                $$->setCode(code);
        }
    | IF LPAREN expression RPAREN ifConflict statement ELSE statement{

                $$ = new SymbolInfo("STATEMENT", "if (" + $3->getName() + ")" + $6->getName() + "\nelse\n" + $8->getName());
            
                fprintf(f_log, "Line %d: statement : IF LPAREN expression RPAREN statement ELSE statement\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());

                string label = newLabel("condition");
                
                string code = "";
                code += "\t\t;\t if (" + $3->getName() + ")" + "\n";

                code += $3->getCode() + "\n\n";
                
                if($3->getInfo()->getTempVariableId() != -1) code += "\tCMP t_" + to_string($3->getInfo()->getTempVariableId()) + ", 0d\n";
                else code += "\tCMP " + $3->getInfo()->getVariableName() + ", 0d\n";

                code += "\tJE " + label + "_ELSE\n\n";

                code += "\t" + label + ":\n";
                code += $6->getCode();
                code += "\tJMP " + label + "_EXIT\n\n";

                code += "\t" + label + "_ELSE:\n";
                code += $8->getCode();

                code += "\t" + label + "_EXIT:\n\n";
                
                code += "\t\t;\t if (" + $3->getName() + ") DONE" + "\n\n";
                $$->setCode(code);
        }
    | WHILE LPAREN expression RPAREN {
            removeTemp($3->getInfo()->getTempVariableId());
            expVar = -1;
        } statement{

                $$ = new SymbolInfo("STATEMENT", "while(" + $3->getName() + ")" + $6->getName());
            
                fprintf(f_log, "Line %d: statement : WHILE LPAREN expression RPAREN statement\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());

                string label = newLabel("loop");
                
                string code = "";
                code += "\t\t;\t while (" + $3->getName() + ")" + "\n";

                code += "\t" + label + ":\n";
                code += $3->getCode() + "\n";
                
                if($3->getInfo()->getTempVariableId() != -1) code += "\tCMP t_" + to_string($3->getInfo()->getTempVariableId()) + ", 0d\n";
                else code += "\tCMP " + $3->getInfo()->getVariableName() + ", 0d\n";

                code += "\tJE " + label + "_EXIT\n\n";

                code += $6->getCode();
                code += "\tJMP " + label + "\n\n";

                code += "\t" + label + "_EXIT:\n\n";

                code += "\t\t;\t if (" + $3->getName() + ") DONE" + "\n\n";

                $$->setCode(code);
        }
    | PRINTLN LPAREN ID RPAREN SEMICOLON {

                string code = "";
                SymbolInfo *loc = symbolTable->lookUp($3);

                if(loc == NULL){
                    fprintf(f_log, "Error at line %d: Undeclared variable %s\n\n", line_count, $3->getName().c_str());
                    printError("Error at line " + to_string(line_count) + ": Undeclared variable " + $3->getName() + "\n\n") ;
                    error_count++;
                }
                else{
                    code += getPrintIdCode($3, loc);
                }

                $$ = new SymbolInfo("STATEMENT", "printf(" + $3->getName() + ");");
                $$->setCode(code);
            
                fprintf(f_log, "Line %d: statement : PRINTLN LPAREN ID RPAREN SEMICOLON\n\n", line_count);
                fprintf(f_log, "%s\n", $$->getName().c_str());
        
        }
    | RETURN expression SEMICOLON{

                $$ = new SymbolInfo("STATEMENT", "return " + $2->getName() + ";");
            
                fprintf(f_log, "Line %d: statement : RETURN expression SEMICOLON\n\n", line_count);
                fprintf(f_log, "%s\n\n", $$->getName().c_str());

                string src = "";
                string code = "";
                code += "\t\t;\t return " + $2->getName() + ";" + "\n";

                code += $2->getCode() + "\n";
                
                if($2->getInfo()->getTempVariableId() == -1) src = $2->getInfo()->getVariableName();
                else src = "t_" + to_string($2->getInfo()->getTempVariableId());

                string name = toUpperCase(specifying_loc->getName());
                if(name == "MAIN") name += "_FUNC";

                code += "\tMOV AX, " + src + "\n";
                code += "\tMOV RetVar, AX\n\n";
                code += "\tJMP " + name + "_RETURN\n";
                
                code += "\t\t;\t return " + $2->getName() + "; DONE" + "\n\n";
                $$->setCode(code);

                removeTemp($2->getInfo()->getTempVariableId());
                expVar = -1;
                specifying_loc->getInfo()->setHasReturned(true);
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

            $$->setCode($1->getCode());
            removeTemp($$->getInfo()->getTempVariableId());
            expVar = -1;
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

                $$->getInfo()->setVariableName(loc->getInfo()->getVariableName());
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

                $$->getInfo()->setVariableName(loc->getInfo()->getVariableName());

                $$->setCode($3->getCode());
                $$->getInfo()->setTempVariableId($3->getInfo()->getTempVariableId());

                removeTemp($3->getInfo()->getTempVariableId());
                expVar = -1;
            }
            else $$->getInfo()->setType("variable");

            $$->getInfo()->setArrayName($1->getName());
            $$->getInfo()->setOkay(okay);
                
            $$->setName($1->getName() + "[" + $3->getName() + "]");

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

            $$->setCode($1->getCode());
            expVar = $1->getInfo()->getTempVariableId();
        }
    | variable ASSIGNOP {
        isRight = true;
    } logic_expression {
            
            $$ = $1;
            string name;
            $1->getInfo()->getArrayName() == "" ? name = $1->getName() : name = $1->getInfo()->getArrayName();

            bool okay = false;
            
            checkVoid($1, $4);

            $$->setType("EXPRESSION");
            $$->getInfo()->setType("expression");

            $$->setName($$->getName() + "=" + $4->getName());

            if($$->getInfo()->getOkay() && $4->getInfo()->getOkay()){

                okay = true;

                SymbolInfo *loc = symbolTable->lookUp(name);

                string v = $4->getInfo()->getValue();
                
                if($1->getInfo()->getReturnType() != $4->getInfo()->getReturnType() && $1->getInfo()->getReturnType() == "int"){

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

                    string code = $4->getCode() + "\n";
                    code += "\tMOV AX, t_" + to_string($4->getInfo()->getTempVariableId()) + "\n\n";

                    if($$->getInfo()->getIndex() == -1) {
                        code += "\tMOV " + loc->getInfo()->getVariableName() + ", AX\n";
                    }
                    else{
                        code += $1->getCode() + "\n";
                        code += "\tMOV BX, t_" + to_string($$->getInfo()->getTempVariableId()) + "\n";
                        code += "\tADD BX, BX\n";
                        code += "\tMOV [BX+" + loc->getInfo()->getVariableName() + "], AX\n";
                    }
                    removeTemp($4->getInfo()->getTempVariableId());
                    expVar = -1;

                    $$->setCode(code);
                }
            }
            $$->getInfo()->setOkay(okay);
            if(!okay) $1->getInfo()->setReturnType("");

            fprintf(f_log, "Line %d : expression : variable ASSIGNOP logic_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

            isRight = false;
        }
;



logic_expression: 
    rel_expression {
            
            $$ = $1;
            $$->setType("LOGIC_EXPRESSION");
            $$->getInfo()->setType("logic_expression");

            fprintf(f_log, "Line %d: logic_expression : rel_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

            $$->setCode($1->getCode());
        }
    | rel_expression LOGICOP rel_expression {
            
            checkVoid($1, $3);
            
            $$ = $1;
            bool okay = $1->getInfo()->getOkay() && $3->getInfo()->getOkay();

            string code = $1->getCode() + "\n" + $3->getCode() + "\n\n";

            int kkk = -1;
            bool paisi = false;
            string var1, var2, tar;
            
            if($1->getInfo()->getTempVariableId() == -1) var1 = $1->getInfo()->getVariableName();
            else {
                var1 = "t_" + to_string($1->getInfo()->getTempVariableId());
                tar = var1;
                kkk = $1->getInfo()->getTempVariableId();
                paisi = true;
            }

            if($3->getInfo()->getTempVariableId() == -1) var2 = $3->getInfo()->getVariableName();
            else {
                var2 = "t_" + to_string($3->getInfo()->getTempVariableId());
                
                if(! paisi){
                    paisi = true;
                    tar = var2;
                    kkk = $3->getInfo()->getTempVariableId();
                }
                else{
                    removeTemp($3->getInfo()->getTempVariableId());
                }
            }


            if(okay){
                $$->getInfo()->setValue(logicOperator($1, $3, $2->getName()));
                $$->getInfo()->setReturnType("int");


                if(! paisi){
                    kkk = newTemp();
                    string tar = "t_" + to_string(kkk);
                }
                
                code += "\tPUSH AX\n";
                code += "\tMOV AX, " + var1 + "\n";

                if($2->getName() == "&&") code += "\tAND AX, " + var2 + "\n";
                else code += "\tOR AX, " + var2 + "\n";

                code += "\tMOV " + tar + ", AX\n";
                code += "\tPOP AX\n";

                $$->setCode(code);
                $$->getInfo()->setTempVariableId(kkk);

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

            $$->setCode($1->getCode());
        }
    | simple_expression RELOP simple_expression {
            
            $$ = $1;
            checkVoid($1, $3);
            bool okay = $1->getInfo()->getOkay() && $3->getInfo()->getOkay();


            string code = $1->getCode() + "\n" + $3->getCode() + "\n\n";

            int kkk = -1;
            bool paisi = false;
            string var1, var2, tar;
            
            if($1->getInfo()->getTempVariableId() == -1) var1 = $1->getInfo()->getVariableName();
            else {
                var1 = "t_" + to_string($1->getInfo()->getTempVariableId());
                tar = var1;
                kkk = $1->getInfo()->getTempVariableId();
                paisi = true;
            }

            if($3->getInfo()->getTempVariableId() == -1) var2 = $3->getInfo()->getVariableName();
            else {
                var2 = "t_" + to_string($3->getInfo()->getTempVariableId());
                
                if(! paisi){
                    paisi = true;
                    tar = var2;
                    kkk = $3->getInfo()->getTempVariableId();
                }
                else{
                    removeTemp($3->getInfo()->getTempVariableId());
                }
            }

            if(okay){
                $$->getInfo()->setValue(compare($1, $3, $2->getName()));
                $$->getInfo()->setReturnType("int");


                if(! paisi){
                    kkk = newTemp();
                    string tar = "t_" + to_string(kkk);
                }
                
                int bleh = -1;
                if($2->getName() == ">") bleh = 1;
                else if($2->getName() == ">=") bleh = 2;
                else if($2->getName() == "<") bleh = 3;
                else if($2->getName() == "<=") bleh = 4;
                else if($2->getName() == "==") bleh = 5;
                else if($2->getName() == "!=") bleh = 6;

                code += "\tPUSH AX\n";
                code += "\tPUSH BX\n";
                code += "\tPUSH CX\n\n";

                code += "\tMOV AX, " + var1 + "\n";
                code += "\tMOV BX, " + var2 + "\n";
                code += "\tMOV CX, " + to_string(bleh) + "d\n\n";
                code += "\tCALL RELOP_FUNC\n\n";
                code += "\tMOV " + tar + ", AX\n\n";

                code += "\tPOP CX\n";
                code += "\tPOP BX\n";
                code += "\tPOP AX\n";

                $$->setCode(code);
                $$->getInfo()->setTempVariableId(kkk);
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

            $$->setCode($1->getCode());
        }
    | simple_expression ADDOP term {
            $$ = $1;
            $$->setName($$->getName() + $2->getName() + $3->getName());

            checkVoid($1, $3);

            bool okay = $1->getInfo()->getOkay() && $3->getInfo()->getOkay();

            string code = $1->getCode() + "\n" + $3->getCode() + "\n\n";

            int kkk = -1;
            bool paisi = false;
            string var1, var2, tar;
            
            if($1->getInfo()->getTempVariableId() == -1) var1 = $1->getInfo()->getVariableName();
            else {
                var1 = "t_" + to_string($1->getInfo()->getTempVariableId());
                tar = var1;
                kkk = $1->getInfo()->getTempVariableId();
                paisi = true;
            }

            if($3->getInfo()->getTempVariableId() == -1) var2 = $3->getInfo()->getVariableName();
            else {
                var2 = "t_" + to_string($3->getInfo()->getTempVariableId());
                
                if(! paisi){
                    paisi = true;
                    tar = var2;
                    kkk = $3->getInfo()->getTempVariableId();
                }
                else{
                    removeTemp($3->getInfo()->getTempVariableId());
                }
            }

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

                if(! paisi){
                    kkk = newTemp();
                    string tar = "t_" + to_string(kkk);
                }
                
                code += "\tPUSH AX\n";
                code += "\tMOV AX, " + var1 + "\n";

                if($2->getName() == "+") code += "\tADD AX, " + var2 + "\n";
                else code += "\tSUB AX, " + var2 + "\n";

                code += "\tMOV " + tar + ", AX\n";
                code += "\tPOP AX\n";

                $$->setCode(code);
                $$->getInfo()->setTempVariableId(kkk);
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

            $$->setCode($1->getCode());
        }
    | term MULOP unary_expression {
            
            $$ = $1;
            $$->setName($$->getName() + $2->getName() + $3->getName());

            bool okay = false;
            
            checkVoid($1, $3);
            string code = $1->getCode() + "\n" + $3->getCode() + "\n\n";

            int kkk = -1;
            bool paisi = false;
            string var1, var2, tar;
            
            if($1->getInfo()->getTempVariableId() == -1) var1 = $1->getInfo()->getVariableName();
            else {
                var1 = "t_" + to_string($1->getInfo()->getTempVariableId());
                tar = var1;
                kkk = $1->getInfo()->getTempVariableId();
                paisi = true;
            }

            if($3->getInfo()->getTempVariableId() == -1) var2 = $3->getInfo()->getVariableName();
            else {
                var2 = "t_" + to_string($3->getInfo()->getTempVariableId());
                
                if(! paisi){
                    paisi = true;
                    tar = var2;
                    kkk = $3->getInfo()->getTempVariableId();
                }
                else{
                    removeTemp($3->getInfo()->getTempVariableId());
                }
            }

            if($1->getInfo()->getOkay() && $3->getInfo()->getOkay()){

                okay = true;

                if($2->getName() == "%"){

                    if($1->getInfo()->getReturnType() == "int" && $3->getInfo()->getReturnType() == "int"){
                        
                        int v;
                        int v1 = stoi($1->getInfo()->getValue());
                        int v2 = stoi($3->getInfo()->getValue());

                        if(v2 == 0)
                        {
                            fprintf(f_log, "Error at line %d: Modulus by Zero\n\n", line_count);
                            printError("Error at line " + to_string(line_count) + ": Modulus by Zero" + "\n\n") ;
                            error_count++;
                            okay = false; 
                        }
                        else {
                            v = v1 % v2;

                            $$->getInfo()->setValue(to_string(v));
                            $$->getInfo()->setReturnType("int");

                            if(! paisi)
                            {
                                kkk = newTemp();
                                string tar = "t_" + to_string(kkk);
                            }

                            code += "\tPUSH AX\n";
                            code += "\tPUSH DX\n";
                            code += "\tMOV DX, 0h\n";
                            code += "\tMOV AX, " + var1 + "\n";
                            code += "\tDIV " + var2 + "\n"; 
                            code += "\tMOV " + tar + ", DX\n";
                            code += "\tPOP DX\n"; 
                            code += "\tPOP AX\n";

                            $$->setCode(code);
                            $$->getInfo()->setTempVariableId(kkk);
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

                        if($1->getInfo()->getReturnType() == "float" || $3->getInfo()->getReturnType() == "float" )
                        {
                            $$->getInfo()->setReturnType("float");
                            $$->getInfo()->setValue(to_string( v ));
                        }
                        else {
                            $$->getInfo()->setValue(to_string( (int) v ));
                            $$->getInfo()->setReturnType("int");
                        }

                        if(! paisi){
                            kkk = newTemp();
                            string tar = "t_" + to_string(kkk);
                        }

                        code += "\tPUSH AX\n";
                        code += "\tPUSH DX\n";
                        code += "\tMOV AX, " + var1 + "\n";
                        code += "\tMUL " + var2 + "\n"; 
                        code += "\tMOV " + tar + ", AX\n";
                        code += "\tPOP DX\n"; 
                        code += "\tPOP AX\n";

                        $$->setCode(code);
                        $$->getInfo()->setTempVariableId(kkk);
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

                            if(! paisi){
                                kkk = newTemp();
                                string tar = "t_" + to_string(kkk);
                            }

                            code += "\tPUSH AX\n";
                            code += "\tPUSH DX\n";
                            code += "\tMOV DX, 0h\n";
                            code += "\tMOV AX, " + var1 + "\n";
                            code += "\tDIV " + var2 + "\n"; 
                            code += "\tMOV " + tar + ", AX\n";
                            code += "\tPOP DX\n"; 
                            code += "\tPOP AX\n";

                            $$->setCode(code);
                            $$->getInfo()->setTempVariableId(kkk);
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
            
            string code = $2->getCode() + "\n";

            if($$->getInfo()->getReturnType() == "void"){
                
                //show error
                fprintf(f_log, "Error at line %d: Void function used in expression\n\n", line_count);
                printError("Error at line " + to_string(line_count) + ": Void function used in expression" + "\n\n") ;
                error_count++;

                $$->getInfo()->setOkay(false);
            }
            else if($1->getName() == "-") 
            {
                makeNegative($$);

                if($2->getInfo()->getTempVariableId() == -1)
                {
                    //variable e ase
                    //make new temp

                }
                else
                {
                    //temporary variable e ase
                    string mid = "AX";
                    if(! isRight) mid = "BX";

                    code += "\tMOV " + mid + ", 0\n";
                    code += "\tSUB " + mid + ", t_" + to_string($2->getInfo()->getTempVariableId()) + "\n";
                    code += "\tMOV t_" + to_string($2->getInfo()->getTempVariableId()) + ", " + mid + "\n";
                }
            }

            $$->setName($1->getName() + $$->getName());
            
            fprintf(f_log, "Line %d: unary_expression : ADDOP unary_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

            $$->setCode(code);
        }
    | NOT unary_expression {

            $$ = $2;

            string code = $2->getCode() + "\n";

            if($$->getInfo()->getReturnType() == "void"){
                
                //show error
                fprintf(f_log, "Error at line %d: Void function used in expression\n\n", line_count);
                printError("Error at line " + to_string(line_count) + ": Void function used in expression" + "\n\n") ;
                error_count++;

                $$->getInfo()->setOkay(false);
            }
            else 
            {
                makeNot($$);

                if($2->getInfo()->getTempVariableId() == -1)
                {
                    //variable e ase
                    //make new temp

                }
                else
                {
                    //temporary variable e ase
                    code += "\tNOT t_" + to_string($2->getInfo()->getTempVariableId()) + "\n";
                }
            
            }

            $$->setName("!" + $$->getName());
            
            fprintf(f_log, "Line %d: unary_expression : NOT unary_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

            $$->setCode(code);
        }
    | factor {
            $$ = $1;

            $$->setType("UNARY_EXPRESSION");
            $$->getInfo()->setType("unary_expression");

            fprintf(f_log, "Line %d: unary_expression : factor\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

            $$->setCode($1->getCode());
        }
;



factor: 
    variable {
            $$ = $1;
            $$->setType("FACTOR");
            $$->getInfo()->setType("factor");

            fprintf(f_log, "Line %d: factor : variable\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

            string code = $1->getCode() + "\n";
            int k = newTemp();

            if($1->getInfo()->getIndex() == -1)
            {
                string mid = "AX";
                if(! isRight) mid = "BX";

                code += "\tMOV " + mid + ", " + $1->getInfo()->getVariableName() + "\n";
                code += "\tMOV t_" + to_string(k) + ", " + mid + "\n";
            }
            else
            {
                code += "\tMOV BX, t_" + to_string($1->getInfo()->getTempVariableId()) + "\n";
                code += "\tADD BX, BX\n";
                code += "\tMOV BX, [BX+" + $1->getInfo()->getVariableName() + "]\n";
                code += "\tMOV t_" + to_string(k) + ", BX\n";
            }

            $$->setCode(code);
            $$->getInfo()->setTempVariableId(k);
        }
    | ID LPAREN argument_list RPAREN {

            SymbolInfo *s = $1;
            SymbolInfo *loc = symbolTable->lookUp(s);

            string code = "";
            int kkk = -1;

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
                    else{
                        code += "\n";
                        for(int i=0; i<temp_list.size(); i++) code += "\tPUSH " + temp_list[i]->getInfo()->getVariableName() + "\n";
                        code += "\tPUSH RETVAR\n\n";

                        //LOAD PARAMETERS
                        for(int i=0; i<param_list.size(); i++){
                            
                            string src;
                            string tar = temp_list[i]->getInfo()->getVariableName();

                            if(param_list[i]->getInfo()->getTempVariableId() == -1) src = param_list[i]->getInfo()->getVariableName();
                            else src = "t_" +  to_string(param_list[i]->getInfo()->getTempVariableId());

                            code += "\t\t;\t" + param_list[i]->getName() + "\n";
                            code += param_list[i]->getCode() + "\n";
                            code += "\tMOV AX, " + src + "\n";
                            code += "\tMOV " + tar + ", AX\n";
                            code += "\t\t;\t" + param_list[i]->getName() + " DONE\n\n";
                        }

                        //CALL FUNCTION
                        code += "\tCALL " + toUpperCase($1->getName()) + "\n\n";

                        //TAKE RETURN VALUE FROM RETVAR, STORE IN TEMP VARIABLE
                        kkk = newTemp();
                        code += "\tPUSH AX\n";
                        code += "\tMOV AX, RETVAR\n";
                        code += "\tMOV t_" + to_string(kkk) + ", AX\n"; 
                        code += "\tPOP AX\n\n";

                        code += "\tPOP RETVAR\n";
                        for(int i=temp_list.size()-1; i>=0; i--) code += "\tPOP " + temp_list[i]->getInfo()->getVariableName() + "\n";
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

            $$->getInfo()->setTempVariableId(kkk);
            $$->setCode(code);
        }
    | LPAREN expression RPAREN {

            $$ = $2;
            $$->setType("FACTOR");
            $$->getInfo()->setType("factor");

            $$->setName("(" + $$->getName() + ")");

            fprintf(f_log, "Line %d : factor : LPAREN expression RPAREN\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

            $$->setCode($2->getCode());
            expVar = -1;
        }
    | CONST_INT {
            Info *constData = new Info("factor", "int");
            constData->setValue($1->getName());

            $$ = new SymbolInfo("FACTOR", $1->getName());
            $$->setInfo(constData);

            fprintf(f_log, "Line %d : factor : CONST_INT\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

            int k = newTemp();
            $$->setCode("\tMOV t_" + to_string(k) + ", " + $1->getName() + "d");
            $$->getInfo()->setTempVariableId(k);
        }
    | CONST_FLOAT {

            Info *constData = new Info("factor", "float");
            constData->setValue($1->getName());

            $$ = new SymbolInfo("FACTOR", $1->getName());
            $$->setInfo(constData);
            
            fprintf(f_log, "Line %d : factor : CONST_FLOAT\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

            int k = newTemp();
            $$->setCode("\tMOV t_" + to_string(k) + ", " + $1->getName());
            $$->getInfo()->setTempVariableId(k);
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
                

                string code = $1->getCode() + "\n";
                int k = newTemp();

                if($1->getInfo()->getIndex() == -1)
                {
                    string mid = "AX";
                    if(! isRight) mid = "BX";

                    code += "\tMOV " + mid + ", " + $1->getInfo()->getVariableName() + "\n";
                    code += "\tMOV t_" + to_string(k) + ", " + mid + "\n";
                }
                else
                {
                    code += "\tMOV BX, t_" + to_string($1->getInfo()->getTempVariableId()) + "\n";
                    code += "\tADD BX, BX\n";
                    code += "\tMOV BX, [BX+" + $1->getInfo()->getVariableName() + "]\n";
                    code += "\tMOV t_" + to_string(k) + ", BX\n";
                }
                code += "\tINC " + $1->getInfo()->getVariableName() + "\n";

                $$->setCode(code);
                $$->getInfo()->setTempVariableId(k);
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
                

                string code = $1->getCode() + "\n";
                int k = newTemp();

                if($1->getInfo()->getIndex() == -1)
                {
                    string mid = "AX";
                    if(! isRight) mid = "BX";

                    code += "\tMOV " + mid + ", " + $1->getInfo()->getVariableName() + "\n";
                    code += "\tMOV t_" + to_string(k) + ", " + mid + "\n";
                }
                else
                {
                    code += "\tMOV BX, t_" + to_string($1->getInfo()->getTempVariableId()) + "\n";
                    code += "\tADD BX, BX\n";
                    code += "\tMOV BX, [BX+" + $1->getInfo()->getVariableName() + "]\n";
                    code += "\tMOV t_" + to_string(k) + ", BX\n";
                }

                code += "\tDEC " + $1->getInfo()->getVariableName() + "\n";

                $$->setCode(code);
                $$->getInfo()->setTempVariableId(k);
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
            for(SymbolInfo *x : arg_param) param_list.push_back(x);

            arg_param.clear();
            $$->getInfo()->setParameterList(param_list);

            fprintf(f_log, "Line %d: argument_list : arguments\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

            $$->setCode($1->getCode());
        } 
    | {
            $$ = new SymbolInfo("ARGUMENT_LIST", "");
            $$->getInfo()->setType("argument_list");

            vector<SymbolInfo*> param_list;

            arg_param.clear();
            $$->getInfo()->setParameterList(param_list);

            fprintf(f_log, "Line %d: argument_list : \n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());
        }
;



arguments: 
    arguments COMMA logic_expression {

            $$ = $1;
            $$->setName( $$->getName() + "," + $3->getName());
            arg_param.push_back($3);

            fprintf(f_log, "Line %d: arguments : arguments COMMA logic_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

            string code = $1->getCode() + "\n\n";
            code += "\t\t;\t" + $3->getName() + "\n";
            code += $3->getCode() + "\n";
            code += "\t\t;\t" + $3->getName() + " DONE\n";

            $$->setCode(code);
            removeTemp($3->getInfo()->getTempVariableId());
        }
    | logic_expression {

            $$ = new SymbolInfo("ARGUMENTS", $1->getName());
            $$->getInfo()->setType("arguments");
            arg_param.push_back($1);

            fprintf(f_log, "Line %d: arguments : logic_expression\n\n", line_count);
            fprintf(f_log, "%s\n\n", $$->getName().c_str());

            string code = "\t\t;\t" + $1->getName() + "\n";
            code += $1->getCode() + "\n";
            code += "\t\t;\t" + $1->getName() + " DONE\n";

            $$->setCode(code);
            removeTemp($1->getInfo()->getTempVariableId());
        }
;


%%


void ending(){

    fprintf(f_log, "%s", symbolTable->printAllScope().c_str() );
    fprintf(f_log, "Total lines: %d\n", line_count );
    fprintf(f_log, "Total errors: %d\n", error_count );

    string s = getFunctions();
    
    if(error_count == 0) fprintf(f_code, "%s\n\n", s.c_str());
    if(error_count == 0) fprintf(f_code, "END\n\n");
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
    f_code = fopen("code.asm", "w");
    f_optimized = fopen("optimized_code.asm", "w");


	yyin=f_in;
	yyparse();
	ending();

    fclose(f_code);
    
    if(error_count == 0) {
        buildInput(fopen("code.asm", "r"));  
        optimizeCode();
        printOptimizedCode(f_optimized);
    }

	fclose(f_in);
	fclose(f_log);
	fclose(f_error);
    fclose(f_optimized);
	
	return 0;
}

