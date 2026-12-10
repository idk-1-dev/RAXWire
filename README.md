# RAXWire (x86-64 Linux Assembly)

A small remote-access poc written in x86-64 Linux assembly (Intel syntax, raw Linux syscalls). It has two pieces:

- a **listener** (the controller/server you run on your machine)
- a **sender** (the client/agent that connects back to the listener)

## Warning / Disclaimer

This is for educational and research purposes only.  
I’m not liable for any misuse, damage, or legal issues caused by this project. Only use it on systems you own or have explicit permission to test.

## What’s in here

- `listener/listen.s` — Main listener/server. Accepts a connection, prints the client IP, and relays traffic.
- `listener/shell/shell.s` — Simple local prompt (`> `) so you can type commands.
- `sender/sender.s` — Sender/client. Connects to the listener and handles commands.
- `include/listen.inc` — Listener config, messages, and buffers.
- `include/shell.inc` — Shell config/messages/buffers.
- `include/sender.inc` — Sender config, X11/BMP structures, paths, and buffers.

## How it works (quick version)

### Listener (your machine)
1. The listener creates a TCP socket, binds to port `4444`, and waits for a connection.
2. When a sender connects, it prints the sender’s IPv4 address.
3. It spawns a small local shell UI and relays data between:
   - your keyboard/shell input
   - the remote sender over TCP
4. If you run `sc`, the listener switches into “receive screenshot mode” and saves the incoming image as `image.bmp`.

### Sender (remote machine)
1. The sender connects to the listener IP/port configured in `include/sender.inc`.
2. It waits for commands.
3. Depending on the command, it either exits, runs a program, or captures a screenshot and sends it back.

## Supported commands

- `exit`  
  Closes the connection and exits the sender.

- `run <cmd>`  
  Runs a command on the sender machine.
  - The sender tries to resolve the command from:
    - the exact path (if it starts with `/`)
    - `/bin/`
    - `/usr/bin/`
    - `/usr/local/bin/`
  - It uses a minimal environment (`DISPLAY=:0`, fixed `PATH`).
  - Command output is sent back through the socket.

- `sc`  
  Takes a screenshot and sends it to the listener as `image.bmp`.  
  **Important:** `sc` only works on X11 (it connects to `/tmp/.X11-unix/X0` and uses X11 `GetImage`). It won’t work on a pure Wayland session or Xwayland.

Anything else (or an empty command) gets a `command not found` response.

## Build

This project is built with `make` (uses `as` and `ld` under the hood).

```sh
make
```

That builds:
- `binaries/listener`
- `binaries/sender`

If you want to rebuild from scratch:

```sh
make clean
make
```

## Run

1. **Start the listener first** (on your machine):
   ```sh
   ./binaries/listener
   ```

2. **Set the sender target IP** before building/running the sender:  
   Open `include/sender.inc` and change the IP in `sockaddr_struc` to the IP of the machine where you launch the listener.

3. **Run the sender** (on the machine you want to connect back from):
   ```sh
   ./binaries/sender
   ```

Once connected, you’ll see a prompt on the listener side and can type commands like:
- `run whoami`
- `run ls`
- `sc`
- `exit`

## Notes / limitations

- Linux x86-64 only (uses raw syscalls).
- No encryption and no authentication (plain TCP).
- Port is hardcoded to `4444`.
- `sc` only works on X11 and assumes the local X11 socket is available at `/tmp/.X11-unix/X0`.
- limited error handling
- This is a simple poc, so input handling and protocol behavior are pretty minimal.
