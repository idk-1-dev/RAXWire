.data
    shell_starter: .string "> "
    sv_s: .long 0,0
    send_input_buf: .skip 128
    unk_err: .string "unknown error\n"
    unk_len = .-unk_err
    eof: .string "EOF: peer closed connection.\n"
    eof_len = .-eof
    exit_msg: .string "exit"

.bss
    tiny_buf: .skip 128
