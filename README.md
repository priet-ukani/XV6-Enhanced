# XV6 Enhanced

An extended version of the MIT xv6 RISC-V teaching operating system. This repository explores kernel internals by implementing system calls, user-level alarms, CPU scheduling policies, and networking exercises.

## Kernel extensions

### System calls and process alarms

- `getreadcount()`: expose a process read-call counter through a new system call.
- `sigalarm(interval, handler)`: deliver a user handler after a configured number of timer ticks.
- `sigreturn()`: restore the saved process trap frame after the handler returns.

### CPU scheduling

The scheduler can be selected at build time:

| Scheduler | Behavior |
|---|---|
| Round Robin (`RR`) | Default time-sliced scheduler |
| First Come First Served (`FCFS`) | Selects the runnable process with the earliest creation time |
| Multi-Level Feedback Queue (`MLFQ`) | Four priority levels, per-level time slices, and aging to reduce starvation |

The MLFQ implementation uses time slices of 1, 3, 9, and 15 ticks and promotes waiting runnable processes after an aging threshold. Benchmark figures in the original report are historical results from the included `schedulertest`; rerun them on your own QEMU/toolchain setup before using them as current performance claims.

## Repository layout

~~~text
.
├── initial-xv6/
│   ├── src/
│   │   ├── kernel/            # RISC-V kernel and system-call implementation
│   │   ├── user/              # User programs and scheduler tests
│   │   ├── Makefile
│   │   └── tests/             # xv6 grading/test fixtures
│   └── test-getreadcount.sh
├── networks/
│   ├── PartA/                 # TCP/UDP client-server and game exercises
│   └── PartB/                 # Reliable transport built over UDP
├── tester/                    # Test harness helpers
├── plot.png                   # MLFQ scheduling analysis
└── README.md
~~~

## Build requirements

- Linux or WSL2 (the original xv6 toolchain targets a Unix-like environment).
- RISC-V GNU cross compiler and binutils (`riscv64-unknown-elf-gcc`).
- GNU Make.
- QEMU system emulator for running the OS.

On Ubuntu, install the toolchain and emulator:

~~~bash
sudo apt-get update
sudo apt-get install -y build-essential gcc-riscv64-unknown-elf binutils-riscv64-unknown-elf qemu-system-misc
~~~

## Build xv6

~~~bash
cd initial-xv6/src
make clean
make
~~~

Run the default Round Robin scheduler:

~~~bash
make qemu
~~~

Select another scheduler at build time:

~~~bash
make clean
make qemu SCHEDULER=FCFS
~~~

~~~bash
make clean
make qemu SCHEDULER=MLFQ
~~~

The build creates kernel objects, user binaries, assembly listings, symbol tables, and a filesystem image. These are generated artifacts and are intentionally excluded from version control.

## Test system-call and scheduler changes

Run the read-count tests from the xv6 source directory:

~~~bash
cd initial-xv6/src
./test-getreadcount.sh
~~~

The repository also includes scheduler test programs and the original test harness under `initial-xv6/tests` and `tester`. Use the matching test runner documented in those directories for the assignment environment.

## Networking exercises

The `networks` directory contains:

- TCP and UDP echo/client-server exercises.
- A TCP/UDP Rock-Paper-Scissors client/server exercise.
- A reliable, full-duplex transport exercise implemented over UDP.

Build and run the C exercises from their respective directories using GCC. Run each client and server in separate terminals. These are standalone learning exercises and are not part of the xv6 kernel build.

## Design notes and limitations

This is an educational OS project, not a production operating system. The kernel changes are tied to the xv6 baseline and toolchain version in the repository. Scheduling benchmarks depend on QEMU configuration, CPU count, workload, and toolchain; do not compare them across environments without recording those settings.

## License

The xv6-derived source is distributed under the license in `initial-xv6/src/LICENSE`. Preserve the original notices when modifying upstream-derived files.
