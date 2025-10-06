%option noyywrap



%x StringInput
%x SingleLineComment
%x MultiLineComment



%{

//=================================================
//DECLARATION

#include <bits/stdc++.h>
#include <iostream>
#include <stdlib.h>
#include <string>
#include "1705041_SymbolTable.h"

using namespace std;


    FILE *input_file;
    FILE *token_file;
    FILE *log_file;


    string temp;
    int space_count = 0;
    int line_count = 1;
    int line_var = 0;
    int error_count = 0;
    int loc_last_char = -1;
    bool insertionSuccess;
    SymbolTable *symbolTable = new SymbolTable(7);



    //=========================================================
    //
    //          FUNCTIONS
    //
    //=========================================================

    string toUpperCase(string s){
        string ret = "";

        for(int i=0; i<s.size(); i++) {
            if(s[i] >= 'a' && s[i] <= 'z') ret += ( s[i] - 32 );
            else ret += s[i];
        }
        return ret;
    }

    string processCharacter(string s){

        string temp = s.substr(1,s.size()-2);

        if(temp[0] != '\\') return temp;
        else{

            if(temp[1] == 'n') temp = '\n';
            else if(temp[1] == 't') temp = '\t'; 
            else if(temp[1] == 'a') temp = '\a'; 
            else if(temp[1] == 'f') temp = '\f'; 
            else if(temp[1] == 'r') temp = '\r'; 
            else if(temp[1] == 'v') temp = '\v'; 
            else if(temp[1] == 'b') temp = '\b'; 
            else if(temp[1] == '0') temp = '\0'; 
            else if(temp[1] == '\'') temp = '\''; 
            else if(temp[1] == '\\') temp = '\\'; 
            else if(temp[1] == '\"') temp = '\"'; 
            else temp = temp[1];
        }
        return temp;
    }

    string processString(string s){
        
        string tempp = s.substr(1,s.size()-2);
        string ret = "\"";

        for(int i=0; i<tempp.size(); i++){
            char c = tempp[i];

            if(c != '\\') ret += c;
            else{
                char cc = tempp[i+1];
                
                if(cc != '\n') {
                    
                    string bleh = "\'";
                    bleh += c;
                    bleh += cc;
                    bleh += '\'';
                        
                    ret += processCharacter(bleh);
                }
                
                i++;
            }
        }
        ret += "\"";
        return ret;
    }

    string processComment(string s){

        string temp = s;

        return temp;
    }

    void printInLog(string token, string name){

        string Token = toUpperCase(token);
        string tt;

        if(Token == "CHAR_CONST" || Token == "STRING"){
            if(Token == "CHAR_CONST") tt = "<CHAR_CONST, " + processCharacter(name) + "> ";
            else if(Token == "STRING") tt = "<STRING, " + processString(name) + "> ";
            
            fprintf(log_file, "Line no %d: Token <%s> Lexeme %s found --> %s\n\n", line_count, Token.c_str(), name.c_str(), tt.c_str());
        }
        else
            fprintf(log_file, "Line no %d: Token <%s> Lexeme %s found\n\n", line_count, Token.c_str(), name.c_str());
    }

    void printErrorInLog(string error){
        error_count++;
        fprintf(log_file, "Error at line no %d: %s\n\n", line_count, error.c_str());
    }

    void printInToken(string token){
        
        fprintf(token_file, "<%s> ", toUpperCase( token ).c_str());
    }

    void printInToken(string token, string name, bool insert = false){

        string Token = toUpperCase( token );
        string processedName = name;

        if(Token == "STRING") processedName = processString(name);
        else if(Token == "CHAR_CONST") processedName = processCharacter(name);

        fprintf(token_file, "<%s, %s> ", Token.c_str(), processedName.c_str());
    
        if(insert == true){
            bool inserted = symbolTable->insert( Token , name);

            if(inserted == true)
                fprintf(log_file, "%s", symbolTable->printAllScope().c_str() );
        }
    }

%}




OPERATOR [+\-*/%<>=!(){}[],;]


%%




    /*
    =====================================================================

                    KEYWORDS

    =======================================================================
    */

"if"        {
            printInToken( yytext );
            printInLog( yytext , yytext);
}

"for"       {
            printInToken( yytext );
            printInLog( yytext , yytext);
}

"do"        {
            printInToken( yytext );
            printInLog( yytext , yytext);
}

"int"       {
            printInToken( yytext );
            printInLog( yytext , yytext);
}

"float"     {
            printInToken( yytext );
            printInLog( yytext , yytext);
}

"void"      {
            printInToken( yytext );
            printInLog( yytext , yytext);
}

"switch"    {
            printInToken( yytext );
            printInLog( yytext , yytext);
}

"default"   {
            printInToken( yytext );
            printInLog( yytext , yytext);
}

"else"      {
            printInToken( yytext );
            printInLog( yytext , yytext);
}

"while"     {
            printInToken( yytext );
            printInLog( yytext , yytext);
}

"break"     {
            printInToken( yytext );
            printInLog( yytext , yytext);
}

"char"      {
            printInToken( yytext );
            printInLog( yytext , yytext);
}

"double"    {
            printInToken( yytext );
            printInLog( yytext , yytext);
}

"return"    {
            printInToken( yytext );
            printInLog( yytext , yytext);
}

"case"  {
            printInToken( yytext );
            printInLog( yytext , yytext);
}

"continue"  {
            printInToken( yytext );
            printInLog( yytext , yytext);
}

    /*
    ========================================================

    ==========================================================
    */





    /*
    ========================================================

                    CONSTANT VALUES

    ==========================================================
    */


-?[0-9]+    {
            printInLog( "const_int", yytext );  
            printInToken( "const_int", yytext, true );  
}

(-?[0-9]+\.[0-9]*)|(-?[0-9]+.?[0-9]*E-?[0-9]+) {
            printInLog( "const_float", yytext );
            printInToken( "const_float", yytext, true );
}

'[\\]?[^\n\'\\]'|'[\\][\\]'      {
            printInLog( "char_const", yytext );
            printInToken( "char_const", yytext, true );
}



    /*
    ========================================================

    ========================================================
    */







    /*
    ========================================================

                    OPERATORS

    ========================================================
    */

[+-]     {
         printInLog("ADDOP", yytext);
         printInToken("ADDOP", yytext);
}

[*\/%]   {
         printInLog("MULOP", yytext);
         printInToken("MULOP", yytext);
}

"++"|"--"     {
         printInLog("INCOP", yytext);
         printInToken("INCOP", yytext);
}

"<"|"<="|">"|">="|"=="|"!="     {
         printInLog("RELOP", yytext);
         printInToken("RELOP", yytext);
}

"="     {
         printInLog("ASSIGNOP", yytext);
         printInToken("ASSIGNOP", yytext);
}

"&&"|"||"     {
         printInLog("LOGICOP", yytext);
         printInToken("LOGICOP", yytext);
}

"!"     {
         printInLog("NOT", yytext);
         printInToken("NOT", yytext);
}

"("     {
         printInLog("LPAREN", yytext);
         printInToken("LPAREN", yytext);
}

")"     {
         printInLog("RPAREN", yytext);
         printInToken("RPAREN", yytext);
}

"{"     {
         printInLog("LCURL", yytext);
         printInToken("LCURL", yytext);

         symbolTable->enterScope();
}

"}"     {
         printInLog("RCURL", yytext);
         printInToken("RCURL", yytext);
         
         symbolTable->exitScope();
}

"["     {
         printInLog("LTHIRD", yytext);
         printInToken("LTHIRD", yytext);
}

"]"     {
         printInLog("RTHIRD", yytext);
         printInToken("RTHIRD", yytext);
}

","     {
         printInLog("COMMA", yytext);
         printInToken("COMMA", yytext);
}

";"     {
         printInLog("SEMICOLON", yytext);
         printInToken("SEMICOLON", yytext);
}


    /*
    ========================================================

    ==========================================================
    */




    




    /*
    ========================================================

                    IDENTIFIERS

    ========================================================
    */


[a-zA-Z_][a-zA-Z_0-9]* {
            printInLog( "id" , yytext );
            printInToken( "id" , yytext, true );
}

    /*
    ========================================================

    ==========================================================
    */






    /*
    ========================================================

                    WHITESPACE, NEWLINE

    ========================================================
    */

"\n"    {
        line_count++;
}

" "    {
        space_count++;
}

"\t"    {
        space_count += 4;
}
    /*
    ========================================================

    ========================================================
    */



    /*
    ========================================================

                    STRING

    ========================================================
    */

"\""     {
         temp = "\"";
         line_var = 0;
         BEGIN StringInput;
}

<StringInput>[^\"\n]*     {
                    temp += yytext;
}

<StringInput>[\n]     {

                    line_var++;

                    if(temp[ temp.size()-1 ] == '\\') {
                        temp += yytext;
                    }
                    else{
                        
                        printErrorInLog("Unterminated String " + temp);

                        line_count += line_var;
                        line_var = 0;
                        temp = "";
                        BEGIN INITIAL;
                    }
}

<StringInput>"\""   {

                    if(temp[ temp.size()-1 ] == '\\') temp += yytext;
                    else{
                        temp += "\"";

                        printInToken("String",temp);
                        printInLog("String", temp);

                        line_count += line_var;
                        line_var = 0;
                        temp = "";

                        BEGIN INITIAL;
                    }
}

<StringInput><<EOF>>    {                        
                    printErrorInLog("Unterminated String " + temp);

                    line_count += line_var;
                    line_var = 0;
                    temp = "";
                    BEGIN INITIAL;
}

    /*
    ========================================================

    ========================================================
    */




    /*
    ========================================================

                    COMMENT

    ========================================================
    */
    
"//"     {
            temp = yytext;
            line_var = 0;
            BEGIN SingleLineComment;
}

<SingleLineComment>[^\n]*     {
            temp += yytext;
}

<SingleLineComment>[\n]     {
            
            line_var++;

            if(temp[ temp.size() - 1 ] == '\\') {
                loc_last_char = temp.size() - 1;
                temp += yytext;
            }
            else {
                printInLog("comment", processComment(temp) );
                temp = "";
                loc_last_char = -1;
                line_count += line_var;
                line_var = 0;

                BEGIN INITIAL;
            }
}



"/*"    {
            temp = yytext;
            line_var = 0;
            BEGIN MultiLineComment;
}

<MultiLineComment>[^\r\n\/]*     {
            temp += yytext;
}

<MultiLineComment>"\n"      {
                                line_var++;
                                temp += yytext;
}

<MultiLineComment>"/"     {
            
            temp += yytext;

            if(temp[ temp.size()-2 ] == '*') {
                
                printInLog("comment", processComment(temp) );
                temp = "";
                line_count += line_var;
                line_var = 0;

                BEGIN INITIAL;
            }

}

<MultiLineComment><<EOF>>   {
                 
                    printErrorInLog("Unterminated Comment " + temp);

                    temp = "";
                    line_count += line_var;
                    line_var = 0;
                    BEGIN INITIAL;
}

    /*
    ========================================================

    ========================================================
    */






    /*
    ========================================================

                    ERRORS

    ========================================================
    */

    /* error type   ->    /blehhehhe   */

[\/][^\*\/][^ \n]*   {
                    string temp = "Invalid prefix on ID or invalid suffix on Number ";
                    temp.append(yytext);
                    printErrorInLog(temp);
}

    /*     1.2.3.4asdasd type error             */

-?[0-9]+\.[0-9]*\.[^\n ]*  {
      
            string temp = "Too many decimal points ";
            temp.append(yytext);
            printErrorInLog(temp);
}

    /*     valid number E abol tabol            
           valid number E ar kisu nai 
    */

(-?[0-9]+.?[0-9]*E-?[0-9]*([^0-9\n ])[^\n ]*)|(-?[0-9]+.?[0-9]*E-?)    {
      
            string temp = "Ill formed number ";
            temp.append(yytext);
            printErrorInLog(temp);
}


    /*
            number diye shuru hoye abol tabol 
            number diye shuru hoye dot er pore abol tabol   (E erpor alada covered)
            character diye shuru hoye abol tabol
            operator, number, space, \n, ', " chhara onno kisu diye shuru
            
    */

-?[0-9]+[^\n ,\/\'\"+\-*%<>=!(){}\[\];\t\.\E][^\n ,\/\'\"+\-*%<>=!(){}\[\],;\t]*  {

            string temp = "Invalid prefix on ID or invalid suffix on Number ";
            temp.append(yytext);
            printErrorInLog(temp);
}

-?[0-9]+\.[0-9]*[^\n ,\/\'\"+\-*%<>=!(){}\[\];\t\.\E][^\n ,\/\'\"+\-*%<>=!(){}\[\],;\t]*  {

            string temp = "Invalid prefix on ID or invalid suffix on Number ";
            temp.append(yytext);
            printErrorInLog(temp);
}

[a-zA-Z_]+[a-zA-Z_0-9]*[^\/\'\"a-zA-Z0-9_+\-*%<>=!(){}\[\],;\n \t]+[^\n ,\/\'\"+\-*%<>=!(){}\[\],;\t]* {

            string temp = "Invalid prefix on ID or invalid suffix on Number ";
            temp.append(yytext);
            printErrorInLog(temp);
}   

[^\/\'\"a-zA-Z0-9_+\-*%<>=!(){}\[\],;\n \t] {

            string temp = "Unrecognized character ";
            temp.append(yytext);
            printErrorInLog(temp);
}


    /*
             
             'empty'
             'value'
             'value value'

             'enter
             'value enter/space
             'value value enter/space


    */

[\'][\']    {

            string temp = "Empty character constant error ";
            temp.append(yytext);
            printErrorInLog(temp);
}

[\'][\\][\']  {

            string temp = "Unterminated character ";
            temp.append(yytext);
            printErrorInLog(temp);
}

'[\\]?[\n]   {

            string temp = "Unterminated character ";
            temp.append(yytext);
            printErrorInLog(temp);
            line_count++;
}

'[\\]?[^\n\'][\n ] {

            string temp = "Unterminated character ";
            temp.append(yytext);
            printErrorInLog(temp);
            line_count++;
}

'[\\]?[^\n\'][^\'\n]+' {

            string temp = "Multi character constant error ";
            temp.append(yytext);
            printErrorInLog(temp);
}

'[\\]?[^\n\'][^\'\n]+[\n\t ] {

            string temp = "Unterminated character ";
            temp.append(yytext);
            printErrorInLog(temp);
            line_count++;
}



    /*
            unfinished string, unfinished comment
            covered in respective area
    */













    /*
    ========================================================

    ========================================================
    */




%%




//====================================================
//SUBROUTINE

void ending(){

    line_count++;

    fprintf(log_file, "%s", symbolTable->printAllScope().c_str() );
    fprintf(log_file, "Total lines: %d\n", line_count );
    fprintf(log_file, "Total errors: %d\n", error_count );

}

int main(int argc, char **args){

    if(argc != 2){
        cout << "Please provide a valid file location" << endl;
        return 0;
    }

    input_file = fopen(args[1], "r");
    token_file = fopen("textFiles/1705041_token.txt", "w");
    log_file = fopen("textFiles/1705041_log.txt", "w");

    if(input_file == NULL){
        cout << "Cannot load input file" << endl;
        return 0;
    }


    yyin = input_file;
    yylex();
    ending();

    fclose(input_file);
    fclose(token_file);
    fclose(log_file);

    return 0;
}






