.intel_syntax noprefix

.global _start

_start:
lea rbx, [rsp+16]

#check first operand
cmp QWORD PTR [rbx], 0x0
je error
mov rdi, [rbx]
cmp BYTE PTR [rdi], 0x2d
jne check_not
cmp BYTE PTR [rdi+1], 0x0
je unary_minus

check_not:
cmp BYTE PTR [rdi], 0x7e
je unary_not
call atoi
mov r12, rax
add rbx, 0x8
jmp check_second_op

unary_minus:
add rbx, 0x8
cmp QWORD PTR [rbx], 0x0
je error
mov rdi, [rbx]
call atoi
mov r12, rax
neg r12
jmp conv_to_text

unary_not:
add rbx, 0x8
cmp QWORD PTR [rbx], 0x0
je error
mov rdi, [rbx]
call atoi
mov r12, rax
not r12
jmp conv_to_text

check_second_op:
#check operator
mov rcx, [rbx]
cmp rcx, 0x0
je error
mov r13b, [rcx]
cmp BYTE PTR [rcx+1], 0x0   #makes sure 1 +abc 2  fails (+abc is an invalid operator)
jne error
add rbx, 0x8

#check second operand
cmp QWORD PTR [rbx], 0x0
je error
mov rdi, [rbx]
call atoi

#check operator type
cmp r13b, 0x2f
je divide
cmp r13b, 0x25
je modulo
cmp r13b, 0x2a
je multiply
cmp r13b, 0x2d
je subtract
cmp r13b, 0x2b
je add
cmp r13b, 0x5e
je exclusive_or
cmp r13b, 0x7c
je inclusive_or
cmp r13b, 0x26
je bit_and
jne error

exclusive_or:
xor r12, rax
jmp conv_to_text

inclusive_or:
or r12, rax
jmp conv_to_text

bit_and:
and r12, rax
jmp conv_to_text

divide:
cmp rax, 0x0
je error
mov rcx, rax
mov rax, r12
cqo
idiv rcx
mov r12, rax
jmp conv_to_text

modulo:
cmp rax, 0x0
je error
mov rcx, rax
mov rax, r12
cqo
idiv rcx
mov r12, rdx
jmp conv_to_text


multiply:
imul r12, rax
jmp conv_to_text

subtract:
sub r12, rax
jmp conv_to_text

add:
add r12, rax

conv_to_text:
sub rsp, 0x80
mov rsi, rsp
mov rdi, r12
call itoa

mov BYTE PTR [rsp+rax], 0x0a
inc rax

mov rdx, rax
lea rsi, [rsp]
mov rdi, 0x1
mov rax, 0x1
syscall

mov rdi, 0x0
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

loop:
movzx rax, BYTE PTR [rdi]
sub rax, 0x30
cmp rax, 0x9
ja done
imul r12, 0xa
add r12, rax
inc rbx
mov rdi, rbx
jmp loop

its_neg:
setz r13b
inc rbx
mov rdi, rbx
jmp loop


done:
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

loop2:
xor rdx, rdx
div rcx
add rdx, 0x30
push rdx
inc r8
cmp rax, 0x0
jne loop2

xor r11, r11

cmp r9, 1
jne pop_write
push 0x2d
inc r8

pop_write:
pop r9
mov [rsi+r11], r9b
inc r11
cmp r11, r8
je done2
jmp pop_write

is_negative:
mov r9b, 0x1
neg rax
jmp loop2

done2:
mov rax, r8
ret

error:
mov rdi, -1
mov rax, 0x3c
syscall
