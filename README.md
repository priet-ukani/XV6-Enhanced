# XV6 Enhanced
This is a modified version of the XV6 Operating System. Xv6 is a lightweight, educational operating system developed at MIT as a successor to the original JOS (JOS Operating System). It is designed primarily for teaching and learning purposes, providing students with a hands-on experience in understanding the fundamental concepts of operating systems. xv6 serves as a simplified yet practical model of a Unix-like operating system and is widely used in computer science courses to illustrate the inner workings of an OS.

---

## **_Specification 1 - Getreadcount, Sigalarm, Sigreturn_** 

### _Getreadcount_
The getreadcount system call returns how many times read has been called in this process so far. This can be tested by running the following command in the `kernel`. Second test won't pass as there is no multi threading implemented.
```bash
./test-getreadcount.sh
```

#### Implementation
A global variable of count is kept which is updated everytime read is called. `Getreadcount()` function returns the value of this count. The changes made are as follows:
- Added function `getreadcount()` to the `sysproc.c`.
- Added entries and function declarations to `usys.pl` and `user.h`.


### _Sigalarm and Sigreturn_

In this specification, we've introduced a new feature to xv6 that allows processes to be periodically alerted as they consume CPU time. This feature can be valuable for compute-bound processes that wish to limit their CPU usage or for processes that need to perform periodic actions. We've implemented a new system call called sigalarm(interval, handler). 

When an application invokes `alarm(n, fn)`, the kernel will track the CPU time consumed by the program. After every n "ticks" of CPU time, the kernel will interrupt the program's execution and execute the specified function (fn). Once fn has completed, the process will resume from where it left off.

Additionally, we've introduced another system call called `sigreturn()`. This call is used to reset the process's state to its state before the handler was invoked. It's crucial to invoke sigreturn() at the end of the handler so that the process can continue its execution from where it was paused.

#### Implementation
Added new variables to the `struct proc` in `kernel/proc.h`. Added a function `sigalarm()` and `sigreturn()` in `kernel/sysproc.c`. A modification has been made in the `kernel/trap.c` where user ticks and bool sigalarm are changed. The changes made are as follows:
- Added `sigalarm()` and `sigreturn` functions in `sysproc.c`. 
- Added variables for storing previous trapframe, to keep check of sigalarm, handler to store handler, current ticks count in `proc.c`.
- In `proc.c` we update `allocproc` to initialize the newly added attributes in `struct proc`. All information is set to 0 on `freeproc`.
- Trap.c has to be modified by making changes to the function `usertrap`. We add a section to check when the `devintr()` function returns 2 which corresponds to a timer interrupt. Here, we increment the `curret_ticks_count` by 1, and check if the conditions for a handler call have been satisfied. If so, we enable `sigalarm_en` and reinitialize `sigalarm_ticks_count` to 0. Further, create the copy of the `trapframe` in `tm_backup` and update the program counter, `epc`, to call the handler function.
- `sys_sigalarm` in `sysproc.c` just reads the information from registers passed by the `sigalarm` function and sets it into `sigalarm_ticks` and `sigalarm_handler`. `sys_sigreturn` copied the backup trapframe `tm_backup` back into the trapframe to counter the effect of changed registers by the handler function and sets `sigalarm_en` to 0 thereby saying that the sequence has ended. It returns the a0 register, i.e., the return value of the process that sigreturn was called on.

---

## **_Specification 2 - Scheduling_**

```bash
make clean
make qemu SCHEDULER = [FCFS|MLFQ]
```
- Modified Makefile to take argument which then defines a macro with the compiler to identify the scheduling algorithm.
- If the scheduler is not specified, it takes round robin scheduler by default. 2 additional scheduling policies have been implemented:
1. First Come First Serve (FCFS)
2. Multi Level Feedback Queue (MLFQ)

### _1. First Come First Serve_

This is a non-preemptive policy which selects the process with the least creation time and schedules it for running. The process will run until it is finished.

#### Implementation

The FCFS scheduler has been implemented in `kernel/proc.c` in `scheduler()` function, where a simple loop finds the process with the minimum creation time and schedules it. As FCFS is non-preemptive, yield is disabled in the case of FCFS. The changes made are as follows:
- Edited `struct proc` to store the time it was created.
- Edited `allocproc()` to initialise the new variable created above.
- Edited `scheduler()` to find and run the process with the lowest time created.
- Edited `kerneltrap()` in kernel/trap.c to disable premption with timer interrupts for FCFS.

### 2. _Multi Level Feedback Queue_

This is a simplified preemptive scheduling policy that allows processes to move between different priority queues based on their behavior and allowes more the interative jobs more frequently.
- If a process uses too much CPU time, it is pushed down the priority queue. This keeps the interactive and I/O bound proccesses high in the queue.
- To prevent starvation of the processes, after 30 ticks of waiting, a process is moved one above in the priority queue. 


#### Implementation

Four priority queues are made for processes to be scheduled in priority order. Physical data structure implemented queues are not used, rather a virtual queue number is associated with each process in the `struct proc`. This decreases the extra overhead of pushing, popping and maintaining queues. When we want to find the processes of a particular priority queue, we can iterate over all processes and see the current queue number of all processes and choose the process.

- Each queue has a unique time slice according to which processes are demoted to a lower priority queue.
1. Priority 1: 1 timer ticks
2. Priority 2: 3 timer ticks
3. Priority 3: 9 timer ticks
4. Priority 4: 15 timer ticks

- Ageing has been implemented which burts the starving processes by just running a single loop over all processes at the time of scheduling. If the runnable process have a wait time of more than 30 timer ticks, they are boosted and moves 1 up the priority queue. This is done in `kernel/proc.c`
- Whenever a timer interrupt occurs, if a process has used more than it's time slice we move it down the priority. This is done in `kernel/trap.c`.

The changes made are as follows:
- Edited `struct proc` to store the current queue number, time slice and the time spent in each queue.
- Edited `allocproc()` to initilialise the variables declared above.
- Edited `scheduler()` to find and schedule the process with the highest priority. 
- Edited `scheduler()` to perform ageing/boosting of the process to avoid starvation. 
- Edited `kerneltrap()` and `usertrap()` to yield when process has exhausted its time slice.

---

## **_Specification 3 - Report and Analysis_**

Explanation regarding implementations of various scheduling policies is given above in Specification 2. 

### Performance Analysis 
These results have been obtained by the `user/schedulertest.c` benchmark program.

- **Benchmarking**

  |         Scheduler         |  rtime  |  wtime  |
  | :-----------------------: | :-----: | :-----: |
  |        Round robin        |   13    |   154   |
  |  First come first serve   |   13    |   127   |
  | Multilevel Feedback queue |   12    |   148   |

The above results are obtained by running `schedulertest` on a single CPU.
Clearly, FCFS performs the best. The average response time for all the schedulers is almost the same. While the average waittime of FCFS is the least. Round robin and MLFQ perform quite comparable. But in general cases with more number of various types of processes MLFQ would perform better on the basis of response times while leaveraging average waittime.

### MLFQ Scheduling Analysis
Below is the graph of queue position of 5 processes. (These are the last 5 processes of the `schedulertest` command.) IO bound processes aren't included as they remain in queue 0 for the entire time. The graph is a timeline  plot between queue_id(y-axis) and time elapsed(x-axis) from start with color-coded processes.

![MLFQ ANALYSIS](plot.png)
In the plot, the processes go up the graph when they use up their time slices and come down when ageing/boosting happens.

---

## **_Specification 4 - Networking_**

### _Part A - Using Library Functions_

#### Basic
This is implemented in `/networks/partA/basic`.
A basic TCP server and client has been made for communication. Similarly UDP server and client have been created. 

#### Rock Paper Scissors
A rock paper scissors game has been implemented between 2 clients with judge being the server. 2 clients have different files. This is implemented in the `/networks/partA/rpc`. The same is also implemented with UDP. 

- How to run ?
Open `TCP_server.c`, `TCP_client.c` and `TCP_client_2.c` in 3 different terminal tabs and enjoy :). 

References
- [TCP](https://github.com/nikhilroxtomar/TCP-Client-Server-Implementation-in-C)
- [UDP](https://github.com/nikhilroxtomar/UDP-Client-Server-implementation-in-C)

### _Part B - Implementing TCP uusing UDP_
Implemented in `/networks/partB`. Run `server.c` and `client.c` at the same time in 2 terminal windows and follow the instructions on the terminal for usage. It supports full duplex communication with the client and server both being able to send and recieve. 

#### Implementation Details  
- The sender breaks the data down into chunks with appropriate chunk size(here 12 characters). A struct is made containing the data, sequence number of the chunk and the total number of packets. This struct is sent by the sender. Both the sender and the reciever keep the track of all the sequence numbers of the chunks which are recieved correctly. The ones who's acknowledgement is not recieved is sent again. On the reciever side, the chunks are combined in the order of seqeunce number.