# Low-Level Systems in x86-64 Assembly

A collection of zero-dependency systems utilities written from scratch in **Intel-syntax x86-64 assembly** on Linux, interacting directly with the kernel via raw `syscall` instructions without `libc` or external libraries.

---

## Projects

### 1. Concurrent HTTP/1.0 Web Server (`web_server.s`)
A multi-process HTTP web server capable of serving static files and handling file uploads concurrently.
* **Networking Syscalls:** Sets up a TCP/IPv4 socket (`socket`, `bind`, `listen`, `accept`) bound to `0.0.0.0:80` using a manually packed 16-byte `sockaddr_in` struct in Big-Endian network byte order (`0x5000`).
* **Concurrency:** Spawns a dedicated child process via `fork` (`57`) for each incoming client connection while closing unused file descriptors in both parent and child processes.
* **HTTP Parsing & File I/O:** Inspects incoming request methods (`GET` vs. `POST`), null-terminates URL paths in place, scans for `\r\n\r\n` (`0x0a0d0a0d`) to isolate request bodies, and executes `open`, `read`, `write`, and `close` syscalls directly against the filesystem.

### 2. Custom `printf` (`custom_printf.s`)
A lightweight, bare-metal reimplementation of formatted standard output using direct `write` (`1`) syscalls.
* **Supported Specifiers & Escapes:** Handles decimal integers (`%d`), null-terminated strings (`%s`), literal escapes (`%%`, `\\`, `\n`), and hexadecimal byte escapes (`\xHH`) without relying on `libc`.
* **Under the Hood:** Scans format strings character-by-character from `argv`, converts integers to ASCII digits in registers (`itoa`), and flushes output directly to `stdout` (`fd 1`).

### 3. Command-Line Calculator (`calc.s`)
A CLI arithmetic and bitwise calculator taking expression tokens via `argv` in x86-64 assembly.
* **Supported Operations:**
  * **Binary Arithmetic:** Addition (`+`), subtraction (`-`), multiplication (`*`), signed division (`/`), and modulo (`%`).
  * **Bitwise Logic:** Bitwise AND (`&`), OR (`|`), and XOR (`^`).
  * **Unary Operations:** Negation (`- <num>`) and bitwise NOT (`~ <num>`).
* **Under the Hood:** Parses `argv` tokens, converts ASCII strings to signed 64-bit integers (`atoi`), executes native ALU instructions (`imul`, `cqo`/`idiv`, `and`, `or`, `xor`, `neg`, `not`), and formats signed results back to ASCII (`itoa`).

---

## Build & Run

All programs are assembled with GNU `as` and linked directly with `ld` on x86-64 Linux.

### Web Server
> **Note:** Binding to privileged port `80` requires root privileges (`sudo`).

```bash
as -o web_server.o web_server.s && ld -o web_server web_server.o
sudo ./web_server
```

**Test with `curl` (in a second terminal):**
```bash
# Upload data via POST
curl -X POST http://localhost/tmp/hello.txt -d "Hello from x86-64 assembly!"

# Retrieve file via GET
curl http://localhost/tmp/hello.txt
```

### Custom `printf`
```bash
as -o custom_printf.o custom_printf.s && ld -o custom_printf custom_printf.o
./custom_printf "User: %s | ID: %d | Hex: \x41\x42\x43 | 100%%" "alice" -42
```

### Command-Line Calculator
> **Note:** Quote shell metacharacters (`*`, `&`, `|`, `^`, `~`) so your shell passes them literally to `calc`.

```bash
as -o calc.o calc.s && ld -o calc calc.o
./calc 42 + 8
./calc 10 '*' -3
./calc 255 '&' 15
./calc '~' 0
```

---

## Repository Contents

* `web_server.s` — Concurrent HTTP `GET`/`POST` server
* `web_server_notes.txt` — Syscall and debugging reference notes
* `custom_printf.s` — Bare-metal formatted output routine
* `calc.s` — Command-line arithmetic and bitwise calculator
