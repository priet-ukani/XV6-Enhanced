#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "proc.h"

// PRIET
uint64
sys_getreadcount(void)
{
  return counter;
}
uint64 sys_sigalarm(void)
{
  uint64 handler;
  argaddr(1, &handler);
  if (handler < 0)
    return -1;
  int ticks;
  argint(0, &ticks);
  if (ticks < 0)
    return -1;
  myproc()->interval = ticks;
  myproc()->tick_till = 0;
  myproc()->bool_sigalarm = 0;
  myproc()->handler = handler;
  return 0;
}
uint64 sys_sigreturn(void)
{
  struct proc *p = myproc();
  p->new_tf->kernel_sp = p->trapframe->kernel_sp;
  p->new_tf->kernel_trap = p->trapframe->kernel_trap;
  p->new_tf->kernel_satp = p->trapframe->kernel_satp;
  p->new_tf->kernel_hartid = p->trapframe->kernel_hartid;
  *(p->trapframe) = *(p->new_tf);
//   kfree((void*)p->new_tf);
  p->bool_sigalarm = 0;
  return p->trapframe->a0;
return 0;
}

uint64
sys_exit(void)
{
  int n;
  argint(0, &n);
  exit(n);
  return 0; // not reached
}

uint64
sys_getpid(void)
{
  return myproc()->pid;
}

uint64
sys_fork(void)
{
  return fork();
}

uint64
sys_wait(void)
{
  uint64 p;
  argaddr(0, &p);
  return wait(p);
}

uint64
sys_sbrk(void)
{
  uint64 addr;
  int n;

  argint(0, &n);
  addr = myproc()->sz;
  if (growproc(n) < 0)
    return -1;
  return addr;
}

uint64
sys_sleep(void)
{
  int n;
  uint ticks0;

  argint(0, &n);
  acquire(&tickslock);
  ticks0 = ticks;
  while (ticks - ticks0 < n)
  {
    if (killed(myproc()))
    {
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
  }
  release(&tickslock);
  return 0;
}

uint64
sys_kill(void)
{
  int pid;

  argint(0, &pid);
  return kill(pid);
}

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
  uint xticks;

  acquire(&tickslock);
  xticks = ticks;
  release(&tickslock);
  return xticks;
}

uint64
sys_waitx(void)
{
  uint64 addr, addr1, addr2;
  uint wtime, rtime;
  argaddr(0, &addr);
  argaddr(1, &addr1); // user virtual memory
  argaddr(2, &addr2);
  int ret = waitx(addr, &wtime, &rtime);
  struct proc *p = myproc();
  if (copyout(p->pagetable, addr1, (char *)&wtime, sizeof(int)) < 0)
    return -1;
  if (copyout(p->pagetable, addr2, (char *)&rtime, sizeof(int)) < 0)
    return -1;
  return ret;
}