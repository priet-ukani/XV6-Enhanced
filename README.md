# xv6 Enhanced — Kernel Extensions, Scheduling & Networking

An educational systems project extending the RISC-V xv6 operating system with additional system calls, periodic process alarms, alternative CPU schedulers, and separate TCP/UDP networking exercises.

<p align="center">
  <img src="https://img.shields.io/badge/OS-xv6%20RISC--V-2F6F9F" alt="xv6 RISC-V"/>
  <img src="https://img.shields.io/badge/Language-C%20%2B%20Assembly-00599C?logo=c" alt="C and Assembly"/>
  <img src="https://img.shields.io/badge/Architecture-RISC--V-informational" alt="RISC-V"/>
  <img src="https://img.shields.io/badge/Build-Make-427819" alt="Make"/>
</p>

## Project overview

This repository combines three systems-programming themes:

1. **Kernel development:** add process-aware system calls and timer-driven user alarms to xv6.
2. **CPU scheduling:** compare round-robin, first-come-first-served, and multilevel feedback queue policies.
3. **Network programming:** build TCP/UDP client-server examples, a multiplayer rock-paper-scissors exercise, and a reliable full-duplex messaging protocol over UDP.

## Highlights

### Kernel extensions

- getreadcount: expose the number of read system calls performed by the calling process.
- sigalarm: deliver a user-space handler after a configured number of CPU timer ticks.
- sigreturn: restore the saved trapframe after the alarm handler completes.

### Scheduling policies

| Policy | Behavior | Main trade-off |
|---|---|---|
| RR | Time-sliced round robin | Fair, predictable sharing |
| FCFS | Runs the oldest runnable process until it blocks/exits | Low scheduling overhead; long jobs can delay short ones |
| MLFQ | Four queues with different time slices and ageing | Favors interactive jobs while reducing starvation |

The MLFQ implementation uses documented time slices of 1, 3, 9, and 15 ticks and an ageing threshold to promote waiting processes. The README's benchmark values are historical measurements from the project's schedulertest program.

### Networking exercises

- TCP and UDP client/server basics.
- A two-client rock-paper-scissors game with a server-side judge.
- A reliable, full-duplex messaging exercise over UDP using sequence numbers and acknowledgements.

## Repository layout

~~~text
.
├── initial-xv6/
│   ├── src/
│   │   ├── kernel/          # xv6 kernel and system-call changes
│   │   ├── user/            # User programs and scheduler/alarm tests
│   │   ├── Makefile         # Scheduler selection and RISC-V build
│   │   └── tests/           # Project test programs
│   └── test-getreadcount.sh
├── networks/
│   ├── PartA/basic/         # TCP and UDP fundamentals
│   ├── PartA/rpc/           # Multiplayer rock-paper-scissors
│   └── PartB/               # Reliable UDP messaging
├── docs/
│   └── IMPLEMENTATION.md
├── Makefile                 # Root build shortcuts
└── README.md
~~~

## Build requirements

- Linux or macOS with GNU Make.
- RISC-V bare-metal GCC/binutils (typically riscv64-unknown-elf).
- QEMU with RISC-V system emulation for running the OS.

On Ubuntu, install the compiler:

~~~bash
sudo apt-get update
sudo apt-get install build-essential gcc-riscv64-unknown-elf binutils-riscv64-unknown-elf qemu-system-misc
~~~

## Build xv6

From the repository root:

~~~bash
make clean
make xv6 SCHEDULER=RR
~~~

Build the other schedulers:

~~~bash
make clean
make xv6 SCHEDULER=FCFS
make clean
make xv6 SCHEDULER=MLFQ
~~~

The root Makefile defaults to the riscv64-unknown-elf- toolchain prefix. Override it if your toolchain uses another prefix:

~~~bash
make xv6 TOOLPREFIX=riscv64-linux-gnu- SCHEDULER=RR
~~~

## Run xv6

~~~bash
make qemu SCHEDULER=RR
~~~

Inside the xv6 shell, useful commands include:

~~~text
schedulertest
usertests
alarmtest
~~~

The getreadcount test helper is in initial-xv6/test-getreadcount.sh. See [initial-xv6/README.md](initial-xv6/README.md) for the original test instructions.

## Scheduler benchmark snapshot

The following values were recorded by the project's schedulertest benchmark on a single CPU:

| Scheduler | Response time | Wait time |
|---|---:|---:|
| Round robin | 13 | 154 |
| FCFS | 13 | 127 |
| MLFQ | 12 | 148 |

These values are workload- and environment-specific. They are included as a historical comparison, not a general performance guarantee.

## CI

GitHub Actions builds the xv6 kernel and filesystem image for RR, FCFS, and MLFQ. The workflow verifies compilation; it does not yet boot QEMU or run the interactive kernel test programs.

## Engineering roadmap

- [ ] Add deterministic QEMU-driven tests for getreadcount and sigalarm/sigreturn.
- [ ] Add repeatable scheduler benchmark scripts and machine-readable output.
- [ ] Verify MLFQ demotion, ageing, and starvation behavior under stress.
- [ ] Add kernel invariants and race-focused tests for process lifecycle paths.
- [ ] Add automated TCP/UDP integration tests, including loss/reordering tests for the reliable UDP exercise.
- [ ] Separate kernel patches from networking assignments for easier review.

## Design notes

See [docs/IMPLEMENTATION.md](docs/IMPLEMENTATION.md) for kernel-extension paths, scheduling behavior, and networking exercise boundaries.

## Disclaimer

This is an educational xv6-derived project. It is not a general-purpose operating system and should be used as a learning and experimentation environment.
