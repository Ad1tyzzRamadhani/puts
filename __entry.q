import(asm) puts/puts
extern void putsnum(int);
extern void putschar(char);                           
extern void puts(char*);                              
extern void putsf(float);

void putsn(int num) {
    putsnum(num);
    puts("\n");
}

void putsln(char* msg) {
    puts(msg);
    puts("\n");
}
