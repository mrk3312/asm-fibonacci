### Compile source to object file
nasm -f elf64 fib.s -o fib.o

### Create a binary from the object
ld fib.o -o fib
