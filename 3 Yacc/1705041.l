%option noyywrap



%x StringInput
%x SingleLineComment
%x MultiLineComment



%{

//=================================================
//              DECLARATION
//=================================================

#include <bits/stdc++.h>
#include <iostream>
#include <stdlib.h>
#include <string>
#include "1705041_SymbolTable.h"
#define YYSTYPE SymbolInfo*
#include "yacc_header.h"

using namespace std;

    extern FILE *f_log;
    extern FILE *f_error;

    extern int line_count;
    extern int error_count;
    
    extern YYSTYPE yylval;


    void yyerror(char *s);

    string temp;
    int space_count = 0;
    int line_var = 0;
    int loc_last_char = -1;

    //=========================================================
    //
    //          FUNCTIONS
    //
    //=========================================================

    void loadSymbolInfo(SymbolInfo info){

        yylval = NULL;
        yylval = (YYSTYPE) new SymbolInfo(info);
    }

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

%}




OPERATOR [+\-*/%<>=!(){}[],;]
DIGIT [0-9]
LETTER [A-Za-z]
STARTCHARACTER [A-Za-z_]
CHARACTER [a-zA-Z_0-9]

%%





    /*
    =====================================================================

                    KEYWORDS

    =======================================================================
    */

"if"        {   return IF;  }

"for"       {   return FOR;  }

"do"        {   return DO;  }

"int"       {   return INT;  }

"float"     {   return FLOAT;  }

"void"      {   return VOID;  }

"switch"    {   return SWITCH;  }

"default"   {   return DEFAULT;  }

"else"      {   return ELSE;  }

"while"     {   return WHILE;  }

"break"     {   return BREAK;  }

"char"      {   return CHAR;  }

"double"    {   return DOUBLE;  }

"return"    {   return RETURN;  }

"case"      {   return CASE;  }

"continue"  {   return CONTINUE;  }


    /*
    ========================================================

    ==========================================================
    */





    /*
    ========================================================

                    CONSTANT VALUES

    ==========================================================
    */


{DIGIT}+    {

        SymbolInfo symbol("CONST_INT", yytext);
        loadSymbolInfo(symbol);
        return CONST_INT;
}

({DIGIT}+\.{DIGIT}+)|({DIGIT}+(\.{DIGIT}+)?E[+-]?{DIGIT}+) {

        SymbolInfo symbol("CONST_FLOAT", yytext);
        loadSymbolInfo(symbol);
        return CONST_FLOAT;
}

'[\\]?[^\n\'\\]'|'[\\][\\]'      {

        SymbolInfo symbol("CONST_CHAR", "\'" + processCharacter(yytext) + "\'");
        loadSymbolInfo(symbol);
        return CONST_CHAR; 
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

[+-]    {
        SymbolInfo symbol("ADDOP", yytext);
        loadSymbolInfo(symbol);
        return ADDOP;
}

[*\/%]  {
        SymbolInfo symbol("MULOP", yytext);
        loadSymbolInfo(symbol);
        return MULOP;
}

"<"|"<="|">"|">="|"=="|"!="     {
        SymbolInfo symbol("RELOP", yytext);
        loadSymbolInfo(symbol);
        return RELOP;
}

"&&"|"||"     {
        SymbolInfo symbol("LOGICOP", yytext);
        loadSymbolInfo(symbol);
        return LOGICOP;
}

"++"    {   return INCOP;   }

"--"    {   return DECOP;   }

"="     {   return ASSIGNOP;   }

"!"     {   return NOT;     }

"("     {   return LPAREN;  }

")"     {   return RPAREN;  }

"{"     {   return LCURL;  }

"}"     {   return RCURL;  }

"["     {   return LTHIRD;  }

"]"     {   return RTHIRD;  }

","     {   return COMMA;  }

";"     {   return SEMICOLON;  }

    /*
    ========================================================

    ==========================================================
    */





    /*
    ========================================================

                    IDENTIFIERS

    ========================================================
    */

"printf" { return PRINTLN; }

{STARTCHARACTER}{CHARACTER}* {
        SymbolInfo symbol("ID", yytext);
        loadSymbolInfo(symbol);
        return ID;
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

"\n"    {   line_count++;   }

" "    {    }

"\t"    {   space_count += 4;   }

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

                fprintf(f_log, "Comment in line %d to %d: %s\n\n", line_count, line_count+line_var, processComment(temp).c_str());
                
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
                
                fprintf(f_log, "Comment in line %d to %d: %s\n\n", line_count, line_count+line_var, processComment(temp).c_str());

                temp = "";
                line_count += line_var;
                line_var = 0;

                BEGIN INITIAL;
            }

}

<MultiLineComment><<EOF>>   {
                
                    fprintf(f_log, "Comment in line %d to %d: %s\n\n", line_count, line_count+line_var, processComment(temp).c_str());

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

    /*     1.2.3.4asdasd type error             */

{DIGIT}+\.  {

            string temp = "Invalid prefix on ID or invalid suffix on Number ";
            
            fprintf(f_log, "Error at line %d: %s\n\n", line_count, temp.c_str());
            fprintf(f_error, "Error at line %d: %s\n\n", line_count, temp.c_str());
            error_count++;
}

[0-9]+\.[0-9]*\.[^\n ,\/\'\"+\-*%<>=!(){}\[\];\t]*  {
      
            string temp = "Too many decimal points ";
            
            fprintf(f_log, "Error at line %d: %s\n\n", line_count, temp.c_str());
            fprintf(f_error, "Error at line %d: %s\n\n", line_count, temp.c_str());
            error_count++;
}

    /*     valid number E abol tabol            
           valid number E ar kisu nai 
    */

([0-9]+.?[0-9]*E-?[0-9]*([^\n ,\/\'\"+\-*%<>=!(){}\[\];\t])+)   |
([0-9]+.?[0-9]*E-?)    {
      
            string temp = "Ill formed number ";
            
            fprintf(f_log, "Error at line %d: %s\n\n", line_count, temp.c_str());
            fprintf(f_error, "Error at line %d: %s\n\n", line_count, temp.c_str());
            error_count++;
}


    /*
            number diye shuru hoye abol tabol 
            number diye shuru hoye dot er pore abol tabol   (E erpor alada covered)
            character diye shuru hoye abol tabol
            operator, number, space, \n, ', " chhara onno kisu diye shuru
            
    */

[0-9]+[^\n ,\/\'\"+\-*%<>=!(){}\[\];\t\.\E][^\n ,\/\'\"+\-*%<>=!(){}\[\],;\t]*  {

            string temp = "Invalid prefix on ID or invalid suffix on Number ";
            
            fprintf(f_log, "Error at line %d: %s\n\n", line_count, temp.c_str());
            fprintf(f_error, "Error at line %d: %s\n\n", line_count, temp.c_str());
            error_count++;
}

{DIGIT}+\.{DIGIT}*[^\n ,\/\'\"+\-*%<>=!(){}\[\];\t\.\E][^\n ,\/\'\"+\-*%<>=!(){}\[\],;\t]*  {

            string temp = "Invalid prefix on ID or invalid suffix on Number ";
            
            fprintf(f_log, "Error at line %d: %s\n\n", line_count, temp.c_str());
            fprintf(f_error, "Error at line %d: %s\n\n", line_count, temp.c_str());
            error_count++;
}

[a-zA-Z_]+[a-zA-Z_0-9]*[^\/\'\"+\-*%<>=!(){}\[\],;\n \t]+ {

            string temp = "Invalid prefix on ID or invalid suffix on Number ";
            
            fprintf(f_log, "Error at line %d: %s\n\n", line_count, temp.c_str());
            fprintf(f_error, "Error at line %d: %s\n\n", line_count, temp.c_str());
            error_count++;

}   

[^\/\'\"a-zA-Z0-9_+\-*%<>=!(){}\[\],;\n \t] {

            string temp = "Unrecognized character ";
            
            fprintf(f_log, "Error at line %d: %s\n\n", line_count, temp.c_str());
            fprintf(f_error, "Error at line %d: %s\n\n", line_count, temp.c_str());
            error_count++;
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
            
            fprintf(f_log, "Error at line %d: %s\n\n", line_count, temp.c_str());
            fprintf(f_error, "Error at line %d: %s\n\n", line_count, temp.c_str());
            error_count++;
}

[\'][\\][\']  {

            string temp = "Unterminated character ";
            
            fprintf(f_log, "Error at line %d: %s\n\n", line_count, temp.c_str());
            fprintf(f_error, "Error at line %d: %s\n\n", line_count, temp.c_str());
            error_count++;
}

'[\\]?[\n]   {

            string temp = "Unterminated character ";
            
            fprintf(f_log, "Error at line %d: %s\n\n", line_count, temp.c_str());
            fprintf(f_error, "Error at line %d: %s\n\n", line_count, temp.c_str());
            error_count++;
            line_count++;
}

'[\\]?[^\n\'][\n ] {

            string temp = "Unterminated character ";
            
            fprintf(f_log, "Error at line %d: %s\n\n", line_count, temp.c_str());
            fprintf(f_error, "Error at line %d: %s\n\n", line_count, temp.c_str());
            error_count++;
            line_count++;
}

'[\\]?[^\n\'][^\'\n]+' {

            string temp = "Multi character constant error ";
            
            fprintf(f_log, "Error at line %d: %s\n\n", line_count, temp.c_str());
            fprintf(f_error, "Error at line %d: %s\n\n", line_count, temp.c_str());
            error_count++;
}

'[\\]?[^\n\'][^\'\n]+[\n\t ] {

            string temp = "Unterminated character ";
            
            fprintf(f_log, "Error at line %d: %s\n\n", line_count, temp.c_str());
            fprintf(f_error, "Error at line %d: %s\n\n", line_count, temp.c_str());
            error_count++;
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






.   {
        printf("Ekhane ashe!");

}


%%
