bits 64

global _start

section .data

new:     db 0x00
length:  equ $-new

ascii_to_prnt: db 0x00
ascii_len:     equ $-ascii_to_prnt

ascii_newline:   db 0x0a
newline_len:     equ $-ascii_newline

message_stdin: db "Please enter a max fibonacci number: "
message_stdin_len: equ $-message_stdin

max_fibonacci: db 0x00

section .bss
buffer: resb 4

section .text

fib:

    mov al, dil ; move the first number to al (0)
    add al, sil ; add the second number to al (0 + 1)
    
    ; check whether max_fibonacci is greater or equal to al if (max_fibonacci >= al)
    cmp al, [max_fibonacci]
    jae end
    
    mov [new], al ; move al to the address of new
    mov r9b, sil ; temp move the second number to r9b  

; al divident 
; bl divider

; al quotient 
; ah remainder

mov al, [new]   ; store the new value in al
mov r10, 0      ; total_integers_to_print   

loop_fill_buffer:
    xor ah, ah  ; set remainder to 0 
    mov bl, 10  ; set divider to 10
    div bl      ; divide al / bl
    
    add ah, 0x30            ; add 30 to remainder
    mov cl, ah              ; save remainder to cl (because ah is not compatible with 64bit registers)
    mov [buffer+r10], cl    ; store ascii number to buffer

    inc r10                 ; increments total_integers_to_print
    
    ; compare whether quotient is greater than 0
    cmp al, 0
    jg loop_fill_buffer
    
loop_print_buffer:
    dec r10             ; total_integers to print is n, elements in the buffer are n-1 
    mov r11, buffer
    add r11, r10
    
    ; print
    mov rax, 1
    mov rdi, 1
    mov rsi, r11
    mov rdx, 1
    syscall


    cmp r10, 0
    jge loop_print_buffer

    ; print
    mov rax, 1
    mov rdi, 1
    mov rsi, ascii_newline
    mov rdx, 1
    syscall
    
    mov dil, r9b    ; set the first number to the previous second
    mov sil, [new]  ; set the second number to the value of variable new

    call fib ; recursive call

end:
    ret 

_start: 

    ; print
    mov rax, 1
    mov rdi, 1
    mov rsi, message_stdin
    mov rdx, message_stdin_len 
    syscall

    ; read stdin
    mov rax, 0
    mov rdi, 0
    mov rsi, buffer
    mov rdx, 3 
    syscall

    ; read returns n bytes written + \n

    mov rbx, rax    ; save total_written_bytes to rbx
    dec rbx         ; actual written characters is rax - 1   
    mov rdx, 1      ; initial_multiplier 

    ; if (written_bytes =< 1)
    cmp rbx, 1
    jle init_loop

loop_calc_max_addition:

    imul rdx, 10    ; multiply the multiplier
    dec rbx         

    ; if (written_bytes > 0)
    cmp rbx, 0
    jg loop_calc_max_addition

init_loop:
    mov r11, 0      ; index in the buffer
    mov rax, rdx    ; set rax to multiplier
    mov r10, buffer ; the address of the value that has to be handled 
    
loop_ascii_to_int:

    add r10, r11            ; move to the address of the exact element in the buffer
    mov r12b, byte [r10]    ; load the value of the register's address
    sub r12b, 0x30          ; turn it back from ascii to normal byte
    imul r12, rax           ; multiply the value of r12 by the multiplier

    add [max_fibonacci], r12b

    mov bl, 10    
    div bl

    ; while (multiplier > 0)
    cmp al, 0
    jg loop_ascii_to_int

    mov dil, 0 ; set dil to 0
    mov sil, 1 ; set sil to 1

    call fib

    mov rax, 60
    mov rdi, 0
    syscall