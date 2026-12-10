.intel_syntax noprefix
.include "include/listen.inc"

.global main
.extern shell
.text
main:
.sock:
    mov rax,41
    mov rdi,AF_INET
    mov rsi,SOCK_STREAM
    mov rdx,IPPROTO_IP
    syscall
    test rax,rax 
    js .sock_err
    mov [listen_fd], rax
.setsockopt:
    mov rax,54
    mov edi,[listen_fd]
    mov rsi,1
    mov rdx,2
    lea r10,[optval]
    mov r8,4
    syscall
.bind:
    mov rax,49
    mov edi,[listen_fd]
    lea rsi,[sockaddr_struc]
    mov rdx,16
    syscall
    cmp rax,-98
    je .port_in_use
    test rax,rax
    js .err
.listen:
    mov rax,50
    mov rdi,[listen_fd]
    mov rsi,16
    syscall
    # listens for connections
.accept:
    push rax
    push rdi
    push rsi
    push rdx
# checks if file "/tmp/checker.txt" exists if true it will skip the msg at the start
.check:
    mov rax,257
    mov rdi,-100
    lea rsi,[path_to_checker]
    mov rdx,194
    mov r10,420
    syscall
    cmp rax,-17
    je .end
    mov rdi,rax
    mov rax,3
    syscall
    mov rax,1
    mov rdi,1
    lea rsi,[write_check]
    mov rdx,write_check_len
    syscall
.end:
    
    mov rax,1
    mov rdi,1
    lea rsi,[waiting]
    mov rdx,waiting_len
    syscall
    pop rdx
    pop rsi
    pop rdi
    pop rax
    # accept syscall
    mov rax,43
    mov edi,[listen_fd]
    mov rsi,0
    mov rdx,0
    syscall
    mov [client_fd],eax
    push rax
    push rdi
    push rsi
    push rdx
    mov dword ptr [peer_addr_len],16
    mov rax,52
    mov edi,[client_fd]
    lea rsi,[peer_addr]
    lea rdx,[peer_addr_len]
    syscall

    test rax,rax
    js .err
    mov rax,1
    mov rdi,1
    lea rsi,[rip + found_ip]
    mov rdx,[rip + found_ip_len]
    syscall
    # printing ipv4 ip
    lea r8,[ip_buf]
    lea r9,[peer_addr + 4]
    mov ecx,4
.ip:
    movzx eax, byte ptr [r9]
    inc r9
    mov edx, 5243
    imul edx, eax
    shr edx, 19
    imul r10d, edx, 100
    sub eax, r10d
    mov r10d, 205
    imul r10d, eax
    shr r10d, 11
    lea r11d, [r10 + r10*4]
    add r11d, r11d
    sub eax, r11d

    add al, '0'
    test edx, edx
    jz .name
    add dl, '0'
    mov [r8], dl
    inc r8
    add r10b, '0'
    jmp .p
.name:
    test r10d, r10d
    jz .put
    add r10b, '0'
.p:
    mov [r8], r10b
    inc r8
.put:
    mov [r8], al
    inc r8
    dec ecx
    jz .done
    mov byte ptr [r8], '.'
    inc r8
    jmp .ip
.done:
    mov rax,1
    mov rdi,1
    lea rsi,[found_ip]
    mov rdx,found_ip_len
    syscall
    mov rax, 1
    mov rdi, 1
    lea rsi, [rip + ip_buf]
    mov rdx, r8
    sub rdx, rsi
    syscall
    # printing newline
    mov rax,1
    mov rdi,1
    lea rsi,[nl]
    mov rdx,1
    syscall

    pop rdx
    pop rsi
    pop rdi
    pop rax
    # runs as loop to wait for a connection then shell runs
    mov [client_fd],eax
    mov rax,53
    mov rdi,1
    mov rsi,1
    xor rdx,rdx
    lea r10,[sv] # sv[0]
    syscall
    test rax,rax
    js .err
    mov rax,57
    syscall
    test rax,rax
    js .err
    je .child
.parent:
.read_loop:
    mov rax,0
    mov edi,dword ptr [sv]
    lea rsi, [buf]
    mov rdx,128
    syscall
    cmp rax,-4
    je .read_loop
    test rax,rax
    jle .exit
    mov r12,rax
    cmp r12,2
    jb .send_to_other_sck
    cmp word ptr [buf],0x6373
    jne .send_to_other_sck
    mov byte ptr [expect_bmp],1
.send_to_other_sck:
    mov rax,44
    mov edi,[client_fd]
    lea rsi,[buf]
    mov rdx,r12
    mov r10,0
    xor r8,r8
    xor r9,r9
    syscall
    test rax,rax
    js .err
.read_from_other_sck:
    cmp byte ptr [expect_bmp],1
    je .recv_bmp
    mov rax,0
    mov edi,[client_fd]
    lea rsi,[buf]
    mov rdx,128
    syscall
    cmp rax,-4
    je .read_from_other_sck
    test rax,rax
    jle .exit
    mov r13,rax
.send_to_socket_peer:
    mov rax,1
    mov edi,[sv]
    lea rsi,[buf]
    mov rdx,r13

    syscall
    jmp .read_loop

.recv_bmp:
    xor r12,r12
.read_len_loop:
    cmp r12,8
    jae .open_bmp
    mov rax,0
    mov edi,[client_fd]
    lea rsi,[bmp_rem + r12]
    mov rdx,8
    sub rdx,r12
    syscall
    cmp rax,-4
    je .read_len_loop
    test rax,rax
    jle .exit
    add r12,rax
    jmp .read_len_loop
.open_bmp:
    mov rax,2
    lea rdi,[bmp_file]
    mov rsi,0x241
    mov rdx,0644
    syscall
    test rax,rax
    js .err
    mov [bmp_fd],rax
.stream_loop:
    mov r12,[bmp_rem]
    test r12,r12
    jz .close_bmp_file
    cmp r12,128
    jbe .do_bmp_read
    mov r12,128
.do_bmp_read:
    mov rax,0
    mov edi,[client_fd]
    lea rsi,[buf]
    mov rdx,r12
    syscall
    cmp rax,-4
    je .do_bmp_read
    test rax,rax
    jle .exit
    mov r13,rax
    xor r14,r14
.do_bmp_write:
    mov rax,1
    mov rdi,[bmp_fd]
    lea rsi,[buf + r14]
    mov rdx,r13
    sub rdx,r14
    syscall
    cmp rax,-4
    je .do_bmp_write
    test rax,rax
    jle .err
    add r14,rax
    cmp r14,r13
    jb .do_bmp_write
    sub qword ptr [bmp_rem],r13
    jmp .stream_loop
.close_bmp_file:
    mov rax,3
    mov rdi,[bmp_fd]
    syscall
    mov byte ptr [expect_bmp],0
    jmp .read_from_other_sck
.child:
    # closing some file_fds before child
    mov rax,3
    mov edi,dword ptr [sv]
    syscall
    mov rax,3
    mov edi,[listen_fd]
    syscall
    mov rax,3
    mov edi,[client_fd]
    syscall

    lea r12,[sv]
    jmp shell
.close:
    mov rax,3
    mov edi,[client_fd]
    syscall
    mov rax,3
    mov edi,[listen_fd]
    syscall
.exit:
    mov rax,60
    mov rdi,0
    syscall

.sock_err:
    mov rax,1
    mov rdi,1
    lea rsi,[sock_err_msg]
    mov rdx,sock_err_len
    syscall
    mov rax,60
    mov rdi,1
    syscall
.unk_e:
    mov rax,1
    mov rdi,[sv]
    lea rsi,[unk_e]
    mov rdx,unk_e_len
    syscall
    jmp .read_loop
.err:
    mov rax,60
    mov rdi,1
    syscall
.port_in_use:
    mov rax,1
    mov rdi,[sv]
    lea rsi,port_use
    mov rdx,port_use_len
    syscall
    mov rax,60
    mov rdi,1
    syscall
