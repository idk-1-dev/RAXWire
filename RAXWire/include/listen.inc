.equ AF_INET, 2
.equ SOCK_STREAM, 1
.equ IPPROTO_IP, 0

.data
    sock_err_msg: .string "sock err"
    sock_err_len =  .-sock_err_msg
    optval: .long 1
    sockaddr_struc:
        .word 2 # ipv4
        .word 0x5c11 # port 4444
        .long 0
        .quad 0
    waiting: .string "[*] waiting\n"
    waiting_len = .-waiting
    found_ip: .string "[*] Connected to ip: "
    found_ip_len =.-found_ip
    nl: .byte 0x0a
    write_check: .string "This has been made by idk-1-dev on github, Shown once per boot.\n"
    write_check_len = .-write_check
    path_to_checker: .string "/tmp/checker.txt"
    unk_e: .string "unknown error\n"
    unk_e_len = .-unk_err
    port_use: .string "port \"4444\" is in use.\n"
    port_use_len = .-port_use
    expect_bmp: .byte 0
    bmp_fd: .quad 0
    bmp_rem: .quad 0
    bmp_file: .string "image.bmp"
.bss
    listen_fd: .skip 4
    client_fd: .skip 4
    peer_addr: .skip 16
    peer_addr_len:  .skip 4
    ip_buf: .skip 16
    sv: .long 0,0
    buf: .skip 128
