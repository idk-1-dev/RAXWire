.intel_syntax noprefix
.global shell
.include "include/shell.inc"
.text
shell:
.sck_pair:
mov eax,dword ptr [r12] # sv[0]
mov dword ptr [rip + sv_s],eax
mov eax,dword ptr [r12 + 4] # sv[1]
mov dword ptr [rip + sv_s + 4],eax

.write_loop:
    mov rax,1
    mov rdi,1
    lea rsi,[shell_starter]
    mov rdx,2
    syscall
    mov r12,0
.syscall_read:
    mov rax,0
    mov rdi,0
    lea rsi,[send_input_buf]
    add rsi,r12
    mov rdx,1
    syscall
    cmp rax,0
    jle .err_e
    mov al,byte ptr [rsi]
    cmp al,10
    je .done_line
    inc r12
    cmp r12,127
    jl .syscall_read
.done_line:
    mov byte ptr [rsi],0
    mov al,byte ptr [send_input_buf]
    test al,al
    je .write_loop

# sending our command to listen.s
.send_to_socket:
    mov rax,1
    mov edi,[sv_s + 4]
    lea rsi,[send_input_buf]
    mov rdx,r12 
    syscall
.reading_from_connection:
    mov rax,0
    mov edi,[sv_s + 4]
    lea rsi,[buf]
    mov rdx,128
    syscall
    test rax,rax
    jl .err_e
    jz .eof
    mov rdx,rax
    mov rax,1
    mov rdi,1
    lea rsi,[buf]
    syscall
    jmp .write_loop
.eof:
    mov rax,1
    mov rdi,1
    lea rsi,[eof]
    mov rdx,eof_len
    syscall
    mov rax,60
    mov rdi,0
    syscall
.err_e:
    mov rax,1
    mov rdi,1
    lea rsi,[unk_err]
    mov rdx,unk_len
    syscall
    jmp .write_loop
.ex:
    mov rax,60
    mov rdi,0
    syscall
