#include <bits/stdc++.h>
using namespace std;


struct instruction;
vector<string> originalCode;
vector<instruction> codes;
vector<int> optimizedCodes;

bool mainStart = false;
bool insideFunc = false;

struct instruction{
    string cmd;
    string op1;
    string op2;

    bool isInstruction;

    instruction(string c, string o1, string o2, bool x){
        cmd = c;
        op1 = o1;
        op2 = o2;
        isInstruction = x;
    }
    
    instruction(){
        cmd = "";
        op1 = "";
        op2 = "";
        isInstruction = false;
    }

    string print() {

        string ret = cmd;

        if(op1 != "") ret += " " + op1;
        if(op2 != "") ret += ", " + op2;

        ret += "\t\t";

        if(isInstruction) ret += "true";
        else ret += "false";

        return ret;
    }
};

instruction getInstruction(string a){

    int j=0;
    string temp = "";
    string c = "", o1 = "", o2 = "";

    for(int i=0; i<=a.size(); i++){
        
        if(a[i] == ' ' || a[i] == ',' || i == a.size()){
            
            if(j == 0) c = temp;    
            else if(j == 1) o1 = temp;
            else o2 = temp;

            j++;
            temp = "";
        }
        else temp += a[i];
    }

    if(! mainStart) {
        if(c == "PROC" && o1 == "MAIN_FUNC") {
            mainStart = true;
            insideFunc = !insideFunc;
        }
        
        return instruction(a, "", "", false);
    }
    else if(c == "PROC" || c == "ENDP") {
        insideFunc = !insideFunc;
        return instruction(a, "", "", false);
    }
    else if(c == "END") return instruction(a, "", "", false);
    else return instruction(c, o1, o2, insideFunc);
}

string processInstruction(string a){

    string ret = "";
    char c;
    char prevC = ' ';

    for(int i=0; i<a.size(); i++){
        c = a[i];

        if(c == ';' || c == '\n') break;

        if(c == ' ' || c == '\t') {

            if(prevC != ' ') {
                prevC = ' ';
                ret += ' ';
            }
            else continue;
        }
        else {
            ret += c;
            prevC = c;
        }
    }

    return ret;
}

void buildInput(FILE *f){
    
    char c;
    string line = "";

    while((fscanf(f, "%c", &c)) != EOF){
        
        if(c == '\n'){
            
            originalCode.push_back(line + "\n");
            codes.push_back(getInstruction(processInstruction(line)));
            line = "";
        }
        else line += c;
    }
}



void optimizeCode(){

    for(int i=0; i<codes.size(); i++) optimizedCodes.push_back(1);

    /////////////////////////////////////////////////////////////////////
    //
    //      MOV AX, BX
    //      MOV BX, AX      REDUNDANT
    //
    //      MOV AX, BX      REDUNDANT
    //      MOV AX, CX      
    //
    //      MOV AX, BX
    //      MOV BX, AX      REDUNDANT
    //
    //      MOV DX, BX      REDUNDANT
    //      DIV CX        
    //
    //      PUSH AX         UNNECESSARY PUSH
    //      POP AX
    //
    ////////////////////////////////////////////////////////////////////
    
    for(int i=0; i<codes.size(); i++){

        if(codes[i].isInstruction == false) continue;
        if(optimizedCodes[i] == 0) continue;
        
        
        if(codes[i].cmd == "MOV"){
            
            instruction ins = codes[i];
            bool rightSame = true;

            if(ins.op1[0] == '[' || ins.op2[0] == '[') continue;

            for(int j=i+1; j<codes.size(); j++){

                if(codes[j].isInstruction == false) break;
                if(optimizedCodes[j] == 0) continue;

                instruction ins1 = codes[j];

                if(ins1.cmd == "CALL" || ins1.cmd[0] == 'J' || ins1.cmd == "RET") break;
                else if(ins1.cmd == "MUL" || ins1.cmd == "DIV"){

                    if(ins.op1 == "AX") break;
                    else if(ins.op1 == "DX"){
                        if(ins1.cmd == "DIV") break;

                        optimizedCodes[i] = 0;
                        break;
                    }
                    else if(ins.op1 == ins1.op1) break;

                    if(ins.op2 == "AX") rightSame = false;
                    else if(ins.op2 == "DX") rightSame = false;

                }
                else if(ins1.cmd == "ADD" || ins1.cmd == "SUB" || ins1.cmd == "AND" || ins1.cmd == "OR"){
                    if(ins1.op1 == ins.op1 || ins1.op2 == ins.op1) break;       //ekhane
                    if(ins1.op1 == ins.op2) rightSame = false;
                }
                else if(ins1.cmd == "INC" || ins1.cmd == "DEC" || ins1.cmd == "NOT"){
                    if(ins1.op1 == ins.op1) break;
                    if(ins1.op1 == ins.op2) rightSame = false;
                }
                else if(ins1.cmd == "POP" || ins1.cmd == "PUSH"){

                    if(ins1.cmd == "POP"){

                        if(ins1.op1 == ins.op1){
                            optimizedCodes[i] = 0;
                            break;
                        }
                        else if(ins1.op1 == ins.op2) rightSame = false;
                    }
                    else if(ins1.cmd == "PUSH"){
                        if(ins1.op1 == ins.op1) break;
                    }
                }
                else if(ins1.cmd == "MOV"){                                 //ekhane

                    if(ins.op1 == ins1.op1){
                        optimizedCodes[i] = 0;                        
                        break;
                    }
                    else if(ins.op1 == ins1.op2){
                        if(ins.op2 == ins1.op1 && rightSame){

                            if(ins.op1 == "AX" || ins.op1 == "BX" || ins.op1 == "CX" || ins.op1 == "DX"){
                                optimizedCodes[i] = 0;
                                optimizedCodes[j] = 0;                                
                            }
                            else {
                                optimizedCodes[j] = 0;
                            }

                        }
                        break;
                    }
                    if(ins.op2 == ins1.op1) rightSame = false;
                    
                }
            }

        }

    }

    for(int i=0; i<codes.size(); i++){

        if(codes[i].isInstruction == false) continue;
        if(optimizedCodes[i] == 0) continue;

        if(codes[i].cmd == "PUSH"){
         
            instruction ins = codes[i];
            int cnt = 1;
         
            for(int j=i+1; j<codes.size(); j++){

                if(codes[j].isInstruction == false) break;
                if(optimizedCodes[j] == 0) continue;
                
                instruction ins1 = codes[j];

                if(ins1.cmd == "POP" && ins1.op1 == ins.op1){
                    
                    if(cnt != 0) cnt--;
                    if(cnt == 0){
                        optimizedCodes[i] = 0;
                        optimizedCodes[j] = 0;                    
                        break;
                    }                           
                }
                else if(ins1.cmd == "PUSH" && ins1.op1 == ins.op1) cnt++;
                else if(cnt > 1) continue;
                else if(ins1.cmd == "RET") break;
                else if(ins1.cmd == "MUL" || ins1.cmd == "DIV"){

                    if(ins.op1 == "AX") break;
                    else if(ins.op1 == "DX") break;
                }
                else if(ins1.cmd == "ADD" || ins1.cmd == "SUB" || ins1.cmd == "AND" || ins1.cmd == "OR"){

                    if(ins1.op1 == ins.op1) break;
                }
                else if(ins1.cmd == "INC" || ins1.cmd == "DEC" || ins1.cmd == "NOT"){

                    if(ins1.op1 == ins.op1) break;
                }
                else if(ins1.cmd == "MOV"){
                    
                    if(ins1.op1 == ins.op1) break;
                }
                else if(ins1.cmd == "INT"){

                    if(ins.op1 == "AX") break;
                    if(ins.op1 == "DX") break;
                }
                else if(ins1.op1 == "PRINT_NUMBER_FUNC_LOOP") break;
            }
        }
    }

}

void printOptimizedCode(FILE *f){

    for(int i=0; i<optimizedCodes.size(); i++){
        int k = optimizedCodes[i];

        if(k == 1) fprintf(f, "%s", originalCode[i].c_str());
    }
}


/*
int main(){
    
    FILE *f = fopen("code.asm", "r");
    FILE *f_optimized = fopen("optimized-code.asm", "w");
    
    buildInput(f);  
    optimizeCode();
    printOptimizedCode(f_optimized);

    fclose(f_optimized);
    return 0;
}
*/