.intel_syntax noprefix

.global _start

.section .text
_start:
mov edi, 2
mov esi, 1
mov edx, 0
mov eax, 41
syscall       #socket

mov r12, rax

push 0
mov DWORD PTR [rsp-4], 0
mov WORD PTR [rsp-6], 0x5000
mov WORD PTR [rsp-8], 2
sub rsp, 8     #sock_addr

mov rdi, r12
mov rsi, rsp
mov edx, 16
mov eax, 49
syscall      #bind

mov rdi, r12
mov esi, 0
mov eax, 50
syscall     #listen

sub rsp, 1024

accept_loop:
mov rdi, r12
mov esi, 0
mov edx, 0
mov eax, 43
syscall    #accept

mov r13, rax

mov eax, 57
syscall    #fork

cmp eax, 0
je child_process

parent_process:
mov rdi, r13
mov eax, 3
syscall    #parent closes client's fd (r13)
jmp accept_loop

child_process:
mov rdi, r12
mov eax, 3
syscall   #close listening socket (child doesn't accept new clients)

mov rdi, r13
mov rsi, rsp
mov edx, 1024
mov eax, 0
syscall	   #read

mov r14, rax  #r14 holds total bytes read from the socket

#which request (GET or POST)
cmp BYTE PTR [rsp], 0x47
je handle_get

#handle_post
lea rbx, [rsp+5]

find_space_post:
cmp BYTE PTR [rbx], 0x20
je found_space_post
inc rbx
jmp find_space_post

found_space_post:
mov BYTE PTR [rbx], 0x0
inc rbx

find_body:
cmp DWORD PTR [rbx], 0x0a0d0a0d
je found_body
inc rbx
jmp find_body

found_body:
add rbx, 4 #rbx sits at the first byte of the POST body

mov rdx, rbx
sub rdx, rsp   #header length is in rdx
mov r15, r14
sub r15, rdx  #body length is in r15

lea rdi, [rsp+5]
mov esi, 0x241
mov edx, 0777
mov eax, 2
syscall   # open file to write the POST body

mov r14, rax    #fd of opened file (for writing)

mov rdi, r14
mov rsi, rbx  # pointer to start of POST body
mov rdx, r15  #length of POST body
mov eax, 1
syscall   #write syscall

mov rdi, r14
mov eax, 3
syscall    #close file opened for writing

mov rdi, r13
lea rsi, [rip+response]
mov edx, 19
mov eax, 1
syscall     #write (HTTP/1.0 200 OK\r\n\r\n)

mov rdi, r13
mov eax, 3
syscall  #close  clent socket fd


mov edi, 0
mov eax, 60
syscall  #exit


handle_get:
lea rbx, [rsp+4]

find_space:
cmp BYTE PTR [rbx], 0x20
je found_space
inc rbx
jmp find_space

found_space:
mov BYTE PTR [rbx], 0x0

lea rdi, [rsp+4]
mov esi, 0
mov eax, 2
syscall   #open file_path

mov r14, rax

mov rdi, r14
mov rsi, rsp
mov edx, 1024
mov eax, 0
syscall   #read file path

mov r15, rax

mov rdi, r14
mov eax, 3
syscall   #close file path



mov rdi, r13
lea rsi, [rip+response]
mov edx, 19
mov eax, 1
syscall   #write


mov rdi, r13
mov rsi, rsp
mov rdx, r15
mov eax, 1
syscall  #write contents of opened file 

mov rdi, r13
mov eax, 3
syscall    #close

mov edi, 0
mov eax, 60
syscall

.section .data
response:
  .ascii "HTTP/1.0 200 OK\r\n\r\n"
