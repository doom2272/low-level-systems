.intel_syntax noprefix

.global _start

_start:
mov rdi, [rsp+0x10] #rdi holds address of argv[1]
lea r13, [rsp+0x18] #r13 holds address of argv[2]
cmp rdi, 0x0
je done
sub rsp, 0x1000 #the program can handle 4096 bytes
lea rsi, [rsp] #rsi points to stack
xor rdx, rdx #hold char
xor rcx, rcx #push counter

loop:
cmp BYTE PTR [rdi], 0x0
je pop_write
movzx rdx, BYTE PTR [rdi]
cmp rdx, 0x5c
je check_newline
cmp rdx, 0x25
je check_format_specifier

not_newline_or_format_specifier:
mov [rsi+rcx], dl
inc rdi
inc rcx
jmp loop

check_newline:
cmp BYTE PTR [rdi+1], 0x5c
je literal_backslash
cmp BYTE PTR [rdi+1], 0x78
je hex_bytes
cmp BYTE PTR [rdi+1], 0x6e
jne not_newline_or_format_specifier
mov dl, 0x0a
inc rdi
jmp not_newline_or_format_specifier

literal_backslash:
mov dl, 0x5c
inc rdi
jmp not_newline_or_format_specifier

check_format_specifier:
cmp BYTE PTR [rdi+1], 0x64
je int_format_specifier
cmp BYTE PTR [rdi+1], 0x73
je string_marker
cmp BYTE PTR [rdi+1], 0x25
jne not_newline_or_format_specifier
mov dl, 0x25
inc rdi
jmp not_newline_or_format_specifier

int_format_specifier:
add rdi, 0x2
mov rbx, rdi
mov rdi, [r13]
cmp rdi, 0x0
je error
add r13, 0x8
call atoi
mov rdi, rax
lea rsi, [rsi+rcx]
mov r14, rcx
call itoa
mov rcx, r14
add rcx, rax
mov rdi, rbx
mov rsi, rsp
jmp loop

hex_bytes:
add rdi, 0x2
movzx r8, BYTE PTR [rdi]
cmp r8, 0x0
je error
movzx r9, BYTE PTR [rdi+1]
cmp r9, 0x0
je error
add rdi, 0x2

#break bytes into nibbles
movzx rax, r8b
call hex_nibble
mov r8, rax
movzx rax, r9b
call hex_nibble
mov r9, rax

#join the nibbles
shl r8, 4
or r8, r9
mov [rsi+rcx], r8b
inc rcx
jmp loop


string_marker:
mov r8, [r13]
cmp r8, 0x0
je error
add rdi, 0x2
add r13, 0x8

copy_string_loop:
mov dl, [r8]
cmp dl, 0x0
je loop
mov [rsi+rcx], dl
inc r8
inc rcx
jmp copy_string_loop

pop_write:
mov BYTE PTR [rsi+rcx], 0x0a
inc rcx

mov rdx, rcx
mov rdi, 0x1
mov rax, 0x1
syscall

done:
mov rdi, 0x0
mov rax, 0x3c
syscall

error:
mov rdi, -1
mov rax, 0x3c
syscall


atoi:
push rbx
push r12
push r13
mov rbx, rdi
xor r12, r12
xor r13, r13

cmp BYTE PTR [rbx], 0x2d
je its_neg

loop2:
movzx rax, BYTE PTR [rdi]
sub rax, 0x30
cmp rax, 0x9
ja done2
imul r12, 0xa
add r12, rax
inc rbx
mov rdi, rbx
jmp loop2

its_neg:
setz r13b
inc rbx
mov rdi, rbx
jmp loop2


done2:
mov rax, r12
cmp r13, 0x1
je negate_rax
pop r13
pop r12
pop rbx
ret

negate_rax:
neg rax
pop r13
pop r12
pop rbx
ret



itoa:
mov rcx, 0xa
mov rax, rdi
xor r8, r8
xor r9, r9

cmp rdi, 0x0
jl is_negative

loop3:
xor rdx, rdx
div rcx
add rdx, 0x30
push rdx
inc r8
cmp rax, 0x0
jne loop3

xor r11, r11

cmp r9, 1
jne pop_write2
push 0x2d
inc r8

pop_write2:
pop r9
mov [rsi+r11], r9b
inc r11
cmp r11, r8
je done3
jmp pop_write2

is_negative:
mov r9b, 0x1
neg rax
jmp loop3

done3:
mov rax, r8
ret


hex_nibble:
sub al, 0x30
cmp al, 0x9
jbe nibble_done
cmp al, 0x11
jb error
cmp al, 0x16
ja check_lower
sub al, 0x7
ret

check_lower:
cmp al, 0x31
jb error
cmp al, 0x36
ja error
sub al, 0x27
ret

nibble_done:
ret
