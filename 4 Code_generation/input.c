
int f(int a){
    return 2*a;
    a=9;
}

int g(int a, int b){
    int x;
    x=f(a)+a+b;
    return x;
}

int main3(){
    int a,b;
    a=1;
    b=2;
    a=g(a,b);
    println(a);
    return 0;
}
















int main4(){
    int a,b,c[3];
    a=1*(2+3)%3;
    b= 1<5;
    c[0]=2;
    if(a && b)
        c[0]++;
    else
        c[1]=c[0];
    println(a);
    println(b);
	println(c);
}















int x;

int add(int x, int y){
	return x+y;
}

void change(){
	x = 3;
}

int fact(int x){

	if(x < 2) return 1;
	else return fact(x-1)*x;
}

int fib(int x){

	if(x < 2) return x;
	else return fib(x-1) + fib(x-2);

}

int main(){

	int ret;
	
	int i;

	for(i=0; i<8; i++) {
		ret = fact(i);
		printf(ret);
	}
	for(i=0; i<10; i++){
		ret = fib(i);
		printf(ret);
	}

	

	if(1>2) printf(x);

	if(1>2) printf(x);
	else printf(x);

	int x;
	x = 13;
	x = x + 2;
	x = x - 2;

	int y;
	y = 7*8*9 * add(2,3);
	printf(y);

	ret = add(2,3);

	printf(ret);

	x = 0;
	change();
	printf(x);

	y = 5 * add(2,3);

	
	int h[20];
	i = 0;

	for( ; i<5; i++) h[i] = i;
	printf(h);

	return 2;
	
	for(i=0; i<5; i++){
		printf(i);
	}

	x = 3;

	while(x<6) {
		printf(x);
		x++;
	}

	if(x >= 5){
		x++;
		printf(x);
	}else{
		x--;
		printf(x);
	}
	
	h[0] = 13;
	h[1] = h[0] + 3;
	h[2] = 25;
	h[3] = h[2] - h[0];
	h[4] = h[3] + h[2];

	h[3 > 5] = 0;

    printf(h);
	

	int a,b,c,d,e;
	
	a = 13;
	b = a + 3;
	c = 25;
	d = c - a;
	e = d + c;

	printf(a);
	printf(b);
	printf(c);
	printf(d);
	printf(e);


    x = (20 * 2) / 5;

    printf(x);

    x++;
    printf(x);

    h[0] = h[0] * (h[0] == 5);
    x = x * (x == 5);
    printf(x);
	
	x = 2;
	
	y = 3;
	y = 5;

	h[13] = 0;

	x = y;
	h[13] = h[0];

	h[x] = h[y];

	y = x++;

	x++;

	h[x++] = h[y++];

	y = x--;

	x--;

	h[x--] = h[y--];
	x = -2;
	x = !3;

	h[0] = 2;
	y = 155;
	x = y * 3 * h[0];
	x = y / 13;
	x = 35 + y % 5;
	x = 45 - x;

	

	h[(-1) * -1] = +2;

	x = (5 * 20) || (3*+15);
	x = (5 * 20) && (3*+15);

	x = 1 > 2;
	printf(x);
	
	
}


