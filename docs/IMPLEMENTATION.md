# Implementation guide

## xv6 kernel extensions

### Process read counter

The getreadcount system call exposes the process read-call counter. The syscall path spans the user declarations/stubs, syscall number table, dispatch logic, and kernel implementation. Review the counter's ownership and synchronization if adding SMP support.

### Periodic user alarms

sigalarm(interval, handler) records a per-process timer interval and handler. Timer interrupts advance the process counter; when the interval expires, the trap path redirects execution to the handler. sigreturn restores the saved trapframe so the interrupted program can continue.

The implementation stores alarm state in the process structure and initializes/resets it during process allocation and teardown. The alarm path must prevent nested handler delivery until sigreturn completes.

### Scheduling policies

The Makefile selects a scheduler using SCHEDULER:

- RR: default round-robin behavior.
- FCFS: non-preemptive first-come-first-served scheduling.
- MLFQ: four priority levels with different time slices and periodic ageing/boosting.

The documented MLFQ quanta are 1, 3, 9, and 15 timer ticks; the implementation also promotes runnable processes after a configured waiting threshold. Benchmark values in the README are historical measurements from the project's schedulertest program, not universal performance claims.

## Networking exercises

The networks directory contains separate learning exercises:

- PartA/basic: TCP and UDP client/server examples.
- PartA/rpc: a two-client rock-paper-scissors game with a server acting as judge.
- PartB: a reliable, full-duplex messaging exercise implemented over UDP using sequence numbers and acknowledgements.

These are independent exercises, not part of the xv6 kernel.

## Build matrix

The CI workflow compiles the kernel and filesystem image for RR, FCFS, and MLFQ using the RISC-V bare-metal toolchain. It does not boot QEMU or claim the interactive user tests have run. Use the project scripts and QEMU locally for runtime validation.
