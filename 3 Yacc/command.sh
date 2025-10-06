yacc -y -d 1705041.y
mv y.tab.h yacc_header.h
rm y.tab.c

flex -o lex.cpp 1705041.l
g++ -w -c -o lex.o lex.cpp 

yacc -y -d -o yacc.cpp 1705041.y 
rm yacc.hpp
g++ -w -c -o yacc.o yacc.cpp

g++ yacc.o lex.o -o yaccParsed -lfl

./yaccParsed input.txt

rm lex.cpp
rm lex.o
rm yacc_header.h 
rm yacc.cpp 
rm yacc.o
rm yaccParsed