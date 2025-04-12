
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
    80000000:	00009117          	auipc	sp,0x9
    80000004:	8c013103          	ld	sp,-1856(sp) # 800088c0 <_GLOBAL_OFFSET_TABLE_+0x8>
    80000008:	6505                	lui	a0,0x1
    8000000a:	f14025f3          	csrr	a1,mhartid
    8000000e:	0585                	add	a1,a1,1
    80000010:	02b50533          	mul	a0,a0,a1
    80000014:	912a                	add	sp,sp,a0
    80000016:	076000ef          	jal	8000008c <start>

000000008000001a <spin>:
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
// at timervec in kernelvec.S,
// which turns them into software interrupts for
// devintr() in trap.c.
void
timerinit()
{
    8000001c:	1141                	add	sp,sp,-16
    8000001e:	e422                	sd	s0,8(sp)
    80000020:	0800                	add	s0,sp,16
// which hart (core) is this?
static inline uint64
r_mhartid()
{
  uint64 x;
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    80000022:	f14027f3          	csrr	a5,mhartid
  // each CPU has a separate source of timer interrupts.
  int id = r_mhartid();
    80000026:	0007859b          	sext.w	a1,a5

  // ask the CLINT for a timer interrupt.
  int interval = 1000000; // cycles; about 1/10th second in qemu.
  *(uint64*)CLINT_MTIMECMP(id) = *(uint64*)CLINT_MTIME + interval;
    8000002a:	0037979b          	sllw	a5,a5,0x3
    8000002e:	02004737          	lui	a4,0x2004
    80000032:	97ba                	add	a5,a5,a4
    80000034:	0200c737          	lui	a4,0x200c
    80000038:	ff873703          	ld	a4,-8(a4) # 200bff8 <_entry-0x7dff4008>
    8000003c:	000f4637          	lui	a2,0xf4
    80000040:	24060613          	add	a2,a2,576 # f4240 <_entry-0x7ff0bdc0>
    80000044:	9732                	add	a4,a4,a2
    80000046:	e398                	sd	a4,0(a5)

  // prepare information in scratch[] for timervec.
  // scratch[0..2] : space for timervec to save registers.
  // scratch[3] : address of CLINT MTIMECMP register.
  // scratch[4] : desired interval (in cycles) between timer interrupts.
  uint64 *scratch = &timer_scratch[id][0];
    80000048:	00259693          	sll	a3,a1,0x2
    8000004c:	96ae                	add	a3,a3,a1
    8000004e:	068e                	sll	a3,a3,0x3
    80000050:	00009717          	auipc	a4,0x9
    80000054:	8d070713          	add	a4,a4,-1840 # 80008920 <timer_scratch>
    80000058:	9736                	add	a4,a4,a3
  scratch[3] = CLINT_MTIMECMP(id);
    8000005a:	ef1c                	sd	a5,24(a4)
  scratch[4] = interval;
    8000005c:	f310                	sd	a2,32(a4)
}

static inline void 
w_mscratch(uint64 x)
{
  asm volatile("csrw mscratch, %0" : : "r" (x));
    8000005e:	34071073          	csrw	mscratch,a4
  asm volatile("csrw mtvec, %0" : : "r" (x));
    80000062:	00006797          	auipc	a5,0x6
    80000066:	fce78793          	add	a5,a5,-50 # 80006030 <timervec>
    8000006a:	30579073          	csrw	mtvec,a5
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    8000006e:	300027f3          	csrr	a5,mstatus

  // set the machine-mode trap handler.
  w_mtvec((uint64)timervec);

  // enable machine-mode interrupts.
  w_mstatus(r_mstatus() | MSTATUS_MIE);
    80000072:	0087e793          	or	a5,a5,8
  asm volatile("csrw mstatus, %0" : : "r" (x));
    80000076:	30079073          	csrw	mstatus,a5
  asm volatile("csrr %0, mie" : "=r" (x) );
    8000007a:	304027f3          	csrr	a5,mie

  // enable machine-mode timer interrupts.
  w_mie(r_mie() | MIE_MTIE);
    8000007e:	0807e793          	or	a5,a5,128
  asm volatile("csrw mie, %0" : : "r" (x));
    80000082:	30479073          	csrw	mie,a5
}
    80000086:	6422                	ld	s0,8(sp)
    80000088:	0141                	add	sp,sp,16
    8000008a:	8082                	ret

000000008000008c <start>:
{
    8000008c:	1141                	add	sp,sp,-16
    8000008e:	e406                	sd	ra,8(sp)
    80000090:	e022                	sd	s0,0(sp)
    80000092:	0800                	add	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    80000094:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    80000098:	7779                	lui	a4,0xffffe
    8000009a:	7ff70713          	add	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffdb86f>
    8000009e:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    800000a0:	6705                	lui	a4,0x1
    800000a2:	80070713          	add	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    800000a6:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    800000a8:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    800000ac:	00001797          	auipc	a5,0x1
    800000b0:	dc678793          	add	a5,a5,-570 # 80000e72 <main>
    800000b4:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    800000b8:	4781                	li	a5,0
    800000ba:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    800000be:	67c1                	lui	a5,0x10
    800000c0:	17fd                	add	a5,a5,-1 # ffff <_entry-0x7fff0001>
    800000c2:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    800000c6:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    800000ca:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE | SIE_SSIE);
    800000ce:	2227e793          	or	a5,a5,546
  asm volatile("csrw sie, %0" : : "r" (x));
    800000d2:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    800000d6:	57fd                	li	a5,-1
    800000d8:	83a9                	srl	a5,a5,0xa
    800000da:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    800000de:	47bd                	li	a5,15
    800000e0:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    800000e4:	00000097          	auipc	ra,0x0
    800000e8:	f38080e7          	jalr	-200(ra) # 8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800000ec:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000f0:	2781                	sext.w	a5,a5
}

static inline void 
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r" (x));
    800000f2:	823e                	mv	tp,a5
  asm volatile("mret");
    800000f4:	30200073          	mret
}
    800000f8:	60a2                	ld	ra,8(sp)
    800000fa:	6402                	ld	s0,0(sp)
    800000fc:	0141                	add	sp,sp,16
    800000fe:	8082                	ret

0000000080000100 <consolewrite>:
//
// user write()s to the console go here.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    80000100:	715d                	add	sp,sp,-80
    80000102:	e486                	sd	ra,72(sp)
    80000104:	e0a2                	sd	s0,64(sp)
    80000106:	fc26                	sd	s1,56(sp)
    80000108:	f84a                	sd	s2,48(sp)
    8000010a:	f44e                	sd	s3,40(sp)
    8000010c:	f052                	sd	s4,32(sp)
    8000010e:	ec56                	sd	s5,24(sp)
    80000110:	0880                	add	s0,sp,80
  int i;

  for(i = 0; i < n; i++){
    80000112:	04c05763          	blez	a2,80000160 <consolewrite+0x60>
    80000116:	8a2a                	mv	s4,a0
    80000118:	84ae                	mv	s1,a1
    8000011a:	89b2                	mv	s3,a2
    8000011c:	4901                	li	s2,0
    char c;
    if(either_copyin(&c, user_src, src+i, 1) == -1)
    8000011e:	5afd                	li	s5,-1
    80000120:	4685                	li	a3,1
    80000122:	8626                	mv	a2,s1
    80000124:	85d2                	mv	a1,s4
    80000126:	fbf40513          	add	a0,s0,-65
    8000012a:	00002097          	auipc	ra,0x2
    8000012e:	40a080e7          	jalr	1034(ra) # 80002534 <either_copyin>
    80000132:	01550d63          	beq	a0,s5,8000014c <consolewrite+0x4c>
      break;
    uartputc(c);
    80000136:	fbf44503          	lbu	a0,-65(s0)
    8000013a:	00000097          	auipc	ra,0x0
    8000013e:	780080e7          	jalr	1920(ra) # 800008ba <uartputc>
  for(i = 0; i < n; i++){
    80000142:	2905                	addw	s2,s2,1
    80000144:	0485                	add	s1,s1,1
    80000146:	fd299de3          	bne	s3,s2,80000120 <consolewrite+0x20>
    8000014a:	894e                	mv	s2,s3
  }

  return i;
}
    8000014c:	854a                	mv	a0,s2
    8000014e:	60a6                	ld	ra,72(sp)
    80000150:	6406                	ld	s0,64(sp)
    80000152:	74e2                	ld	s1,56(sp)
    80000154:	7942                	ld	s2,48(sp)
    80000156:	79a2                	ld	s3,40(sp)
    80000158:	7a02                	ld	s4,32(sp)
    8000015a:	6ae2                	ld	s5,24(sp)
    8000015c:	6161                	add	sp,sp,80
    8000015e:	8082                	ret
  for(i = 0; i < n; i++){
    80000160:	4901                	li	s2,0
    80000162:	b7ed                	j	8000014c <consolewrite+0x4c>

0000000080000164 <consoleread>:
// user_dist indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    80000164:	711d                	add	sp,sp,-96
    80000166:	ec86                	sd	ra,88(sp)
    80000168:	e8a2                	sd	s0,80(sp)
    8000016a:	e4a6                	sd	s1,72(sp)
    8000016c:	e0ca                	sd	s2,64(sp)
    8000016e:	fc4e                	sd	s3,56(sp)
    80000170:	f852                	sd	s4,48(sp)
    80000172:	f456                	sd	s5,40(sp)
    80000174:	f05a                	sd	s6,32(sp)
    80000176:	ec5e                	sd	s7,24(sp)
    80000178:	1080                	add	s0,sp,96
    8000017a:	8aaa                	mv	s5,a0
    8000017c:	8a2e                	mv	s4,a1
    8000017e:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000180:	00060b1b          	sext.w	s6,a2
  acquire(&cons.lock);
    80000184:	00011517          	auipc	a0,0x11
    80000188:	8dc50513          	add	a0,a0,-1828 # 80010a60 <cons>
    8000018c:	00001097          	auipc	ra,0x1
    80000190:	a46080e7          	jalr	-1466(ra) # 80000bd2 <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    80000194:	00011497          	auipc	s1,0x11
    80000198:	8cc48493          	add	s1,s1,-1844 # 80010a60 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    8000019c:	00011917          	auipc	s2,0x11
    800001a0:	95c90913          	add	s2,s2,-1700 # 80010af8 <cons+0x98>
  while(n > 0){
    800001a4:	09305263          	blez	s3,80000228 <consoleread+0xc4>
    while(cons.r == cons.w){
    800001a8:	0984a783          	lw	a5,152(s1)
    800001ac:	09c4a703          	lw	a4,156(s1)
    800001b0:	02f71763          	bne	a4,a5,800001de <consoleread+0x7a>
      if(killed(myproc())){
    800001b4:	00001097          	auipc	ra,0x1
    800001b8:	7fa080e7          	jalr	2042(ra) # 800019ae <myproc>
    800001bc:	00002097          	auipc	ra,0x2
    800001c0:	1c2080e7          	jalr	450(ra) # 8000237e <killed>
    800001c4:	ed2d                	bnez	a0,8000023e <consoleread+0xda>
      sleep(&cons.r, &cons.lock);
    800001c6:	85a6                	mv	a1,s1
    800001c8:	854a                	mv	a0,s2
    800001ca:	00002097          	auipc	ra,0x2
    800001ce:	f00080e7          	jalr	-256(ra) # 800020ca <sleep>
    while(cons.r == cons.w){
    800001d2:	0984a783          	lw	a5,152(s1)
    800001d6:	09c4a703          	lw	a4,156(s1)
    800001da:	fcf70de3          	beq	a4,a5,800001b4 <consoleread+0x50>
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001de:	00011717          	auipc	a4,0x11
    800001e2:	88270713          	add	a4,a4,-1918 # 80010a60 <cons>
    800001e6:	0017869b          	addw	a3,a5,1
    800001ea:	08d72c23          	sw	a3,152(a4)
    800001ee:	07f7f693          	and	a3,a5,127
    800001f2:	9736                	add	a4,a4,a3
    800001f4:	01874703          	lbu	a4,24(a4)
    800001f8:	00070b9b          	sext.w	s7,a4

    if(c == C('D')){  // end-of-file
    800001fc:	4691                	li	a3,4
    800001fe:	06db8463          	beq	s7,a3,80000266 <consoleread+0x102>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    80000202:	fae407a3          	sb	a4,-81(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000206:	4685                	li	a3,1
    80000208:	faf40613          	add	a2,s0,-81
    8000020c:	85d2                	mv	a1,s4
    8000020e:	8556                	mv	a0,s5
    80000210:	00002097          	auipc	ra,0x2
    80000214:	2ce080e7          	jalr	718(ra) # 800024de <either_copyout>
    80000218:	57fd                	li	a5,-1
    8000021a:	00f50763          	beq	a0,a5,80000228 <consoleread+0xc4>
      break;

    dst++;
    8000021e:	0a05                	add	s4,s4,1
    --n;
    80000220:	39fd                	addw	s3,s3,-1

    if(c == '\n'){
    80000222:	47a9                	li	a5,10
    80000224:	f8fb90e3          	bne	s7,a5,800001a4 <consoleread+0x40>
      // a whole line has arrived, return to
      // the user-level read().
      break;
    }
  }
  release(&cons.lock);
    80000228:	00011517          	auipc	a0,0x11
    8000022c:	83850513          	add	a0,a0,-1992 # 80010a60 <cons>
    80000230:	00001097          	auipc	ra,0x1
    80000234:	a56080e7          	jalr	-1450(ra) # 80000c86 <release>

  return target - n;
    80000238:	413b053b          	subw	a0,s6,s3
    8000023c:	a811                	j	80000250 <consoleread+0xec>
        release(&cons.lock);
    8000023e:	00011517          	auipc	a0,0x11
    80000242:	82250513          	add	a0,a0,-2014 # 80010a60 <cons>
    80000246:	00001097          	auipc	ra,0x1
    8000024a:	a40080e7          	jalr	-1472(ra) # 80000c86 <release>
        return -1;
    8000024e:	557d                	li	a0,-1
}
    80000250:	60e6                	ld	ra,88(sp)
    80000252:	6446                	ld	s0,80(sp)
    80000254:	64a6                	ld	s1,72(sp)
    80000256:	6906                	ld	s2,64(sp)
    80000258:	79e2                	ld	s3,56(sp)
    8000025a:	7a42                	ld	s4,48(sp)
    8000025c:	7aa2                	ld	s5,40(sp)
    8000025e:	7b02                	ld	s6,32(sp)
    80000260:	6be2                	ld	s7,24(sp)
    80000262:	6125                	add	sp,sp,96
    80000264:	8082                	ret
      if(n < target){
    80000266:	0009871b          	sext.w	a4,s3
    8000026a:	fb677fe3          	bgeu	a4,s6,80000228 <consoleread+0xc4>
        cons.r--;
    8000026e:	00011717          	auipc	a4,0x11
    80000272:	88f72523          	sw	a5,-1910(a4) # 80010af8 <cons+0x98>
    80000276:	bf4d                	j	80000228 <consoleread+0xc4>

0000000080000278 <consputc>:
{
    80000278:	1141                	add	sp,sp,-16
    8000027a:	e406                	sd	ra,8(sp)
    8000027c:	e022                	sd	s0,0(sp)
    8000027e:	0800                	add	s0,sp,16
  if(c == BACKSPACE){
    80000280:	10000793          	li	a5,256
    80000284:	00f50a63          	beq	a0,a5,80000298 <consputc+0x20>
    uartputc_sync(c);
    80000288:	00000097          	auipc	ra,0x0
    8000028c:	560080e7          	jalr	1376(ra) # 800007e8 <uartputc_sync>
}
    80000290:	60a2                	ld	ra,8(sp)
    80000292:	6402                	ld	s0,0(sp)
    80000294:	0141                	add	sp,sp,16
    80000296:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    80000298:	4521                	li	a0,8
    8000029a:	00000097          	auipc	ra,0x0
    8000029e:	54e080e7          	jalr	1358(ra) # 800007e8 <uartputc_sync>
    800002a2:	02000513          	li	a0,32
    800002a6:	00000097          	auipc	ra,0x0
    800002aa:	542080e7          	jalr	1346(ra) # 800007e8 <uartputc_sync>
    800002ae:	4521                	li	a0,8
    800002b0:	00000097          	auipc	ra,0x0
    800002b4:	538080e7          	jalr	1336(ra) # 800007e8 <uartputc_sync>
    800002b8:	bfe1                	j	80000290 <consputc+0x18>

00000000800002ba <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002ba:	1101                	add	sp,sp,-32
    800002bc:	ec06                	sd	ra,24(sp)
    800002be:	e822                	sd	s0,16(sp)
    800002c0:	e426                	sd	s1,8(sp)
    800002c2:	e04a                	sd	s2,0(sp)
    800002c4:	1000                	add	s0,sp,32
    800002c6:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002c8:	00010517          	auipc	a0,0x10
    800002cc:	79850513          	add	a0,a0,1944 # 80010a60 <cons>
    800002d0:	00001097          	auipc	ra,0x1
    800002d4:	902080e7          	jalr	-1790(ra) # 80000bd2 <acquire>

  switch(c){
    800002d8:	47d5                	li	a5,21
    800002da:	0af48663          	beq	s1,a5,80000386 <consoleintr+0xcc>
    800002de:	0297ca63          	blt	a5,s1,80000312 <consoleintr+0x58>
    800002e2:	47a1                	li	a5,8
    800002e4:	0ef48763          	beq	s1,a5,800003d2 <consoleintr+0x118>
    800002e8:	47c1                	li	a5,16
    800002ea:	10f49a63          	bne	s1,a5,800003fe <consoleintr+0x144>
  case C('P'):  // Print process list.
    procdump();
    800002ee:	00002097          	auipc	ra,0x2
    800002f2:	29c080e7          	jalr	668(ra) # 8000258a <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    800002f6:	00010517          	auipc	a0,0x10
    800002fa:	76a50513          	add	a0,a0,1898 # 80010a60 <cons>
    800002fe:	00001097          	auipc	ra,0x1
    80000302:	988080e7          	jalr	-1656(ra) # 80000c86 <release>
}
    80000306:	60e2                	ld	ra,24(sp)
    80000308:	6442                	ld	s0,16(sp)
    8000030a:	64a2                	ld	s1,8(sp)
    8000030c:	6902                	ld	s2,0(sp)
    8000030e:	6105                	add	sp,sp,32
    80000310:	8082                	ret
  switch(c){
    80000312:	07f00793          	li	a5,127
    80000316:	0af48e63          	beq	s1,a5,800003d2 <consoleintr+0x118>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    8000031a:	00010717          	auipc	a4,0x10
    8000031e:	74670713          	add	a4,a4,1862 # 80010a60 <cons>
    80000322:	0a072783          	lw	a5,160(a4)
    80000326:	09872703          	lw	a4,152(a4)
    8000032a:	9f99                	subw	a5,a5,a4
    8000032c:	07f00713          	li	a4,127
    80000330:	fcf763e3          	bltu	a4,a5,800002f6 <consoleintr+0x3c>
      c = (c == '\r') ? '\n' : c;
    80000334:	47b5                	li	a5,13
    80000336:	0cf48763          	beq	s1,a5,80000404 <consoleintr+0x14a>
      consputc(c);
    8000033a:	8526                	mv	a0,s1
    8000033c:	00000097          	auipc	ra,0x0
    80000340:	f3c080e7          	jalr	-196(ra) # 80000278 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000344:	00010797          	auipc	a5,0x10
    80000348:	71c78793          	add	a5,a5,1820 # 80010a60 <cons>
    8000034c:	0a07a683          	lw	a3,160(a5)
    80000350:	0016871b          	addw	a4,a3,1
    80000354:	0007061b          	sext.w	a2,a4
    80000358:	0ae7a023          	sw	a4,160(a5)
    8000035c:	07f6f693          	and	a3,a3,127
    80000360:	97b6                	add	a5,a5,a3
    80000362:	00978c23          	sb	s1,24(a5)
      if(c == '\n' || c == C('D') || cons.e-cons.r == INPUT_BUF_SIZE){
    80000366:	47a9                	li	a5,10
    80000368:	0cf48563          	beq	s1,a5,80000432 <consoleintr+0x178>
    8000036c:	4791                	li	a5,4
    8000036e:	0cf48263          	beq	s1,a5,80000432 <consoleintr+0x178>
    80000372:	00010797          	auipc	a5,0x10
    80000376:	7867a783          	lw	a5,1926(a5) # 80010af8 <cons+0x98>
    8000037a:	9f1d                	subw	a4,a4,a5
    8000037c:	08000793          	li	a5,128
    80000380:	f6f71be3          	bne	a4,a5,800002f6 <consoleintr+0x3c>
    80000384:	a07d                	j	80000432 <consoleintr+0x178>
    while(cons.e != cons.w &&
    80000386:	00010717          	auipc	a4,0x10
    8000038a:	6da70713          	add	a4,a4,1754 # 80010a60 <cons>
    8000038e:	0a072783          	lw	a5,160(a4)
    80000392:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000396:	00010497          	auipc	s1,0x10
    8000039a:	6ca48493          	add	s1,s1,1738 # 80010a60 <cons>
    while(cons.e != cons.w &&
    8000039e:	4929                	li	s2,10
    800003a0:	f4f70be3          	beq	a4,a5,800002f6 <consoleintr+0x3c>
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    800003a4:	37fd                	addw	a5,a5,-1
    800003a6:	07f7f713          	and	a4,a5,127
    800003aa:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    800003ac:	01874703          	lbu	a4,24(a4)
    800003b0:	f52703e3          	beq	a4,s2,800002f6 <consoleintr+0x3c>
      cons.e--;
    800003b4:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    800003b8:	10000513          	li	a0,256
    800003bc:	00000097          	auipc	ra,0x0
    800003c0:	ebc080e7          	jalr	-324(ra) # 80000278 <consputc>
    while(cons.e != cons.w &&
    800003c4:	0a04a783          	lw	a5,160(s1)
    800003c8:	09c4a703          	lw	a4,156(s1)
    800003cc:	fcf71ce3          	bne	a4,a5,800003a4 <consoleintr+0xea>
    800003d0:	b71d                	j	800002f6 <consoleintr+0x3c>
    if(cons.e != cons.w){
    800003d2:	00010717          	auipc	a4,0x10
    800003d6:	68e70713          	add	a4,a4,1678 # 80010a60 <cons>
    800003da:	0a072783          	lw	a5,160(a4)
    800003de:	09c72703          	lw	a4,156(a4)
    800003e2:	f0f70ae3          	beq	a4,a5,800002f6 <consoleintr+0x3c>
      cons.e--;
    800003e6:	37fd                	addw	a5,a5,-1
    800003e8:	00010717          	auipc	a4,0x10
    800003ec:	70f72c23          	sw	a5,1816(a4) # 80010b00 <cons+0xa0>
      consputc(BACKSPACE);
    800003f0:	10000513          	li	a0,256
    800003f4:	00000097          	auipc	ra,0x0
    800003f8:	e84080e7          	jalr	-380(ra) # 80000278 <consputc>
    800003fc:	bded                	j	800002f6 <consoleintr+0x3c>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800003fe:	ee048ce3          	beqz	s1,800002f6 <consoleintr+0x3c>
    80000402:	bf21                	j	8000031a <consoleintr+0x60>
      consputc(c);
    80000404:	4529                	li	a0,10
    80000406:	00000097          	auipc	ra,0x0
    8000040a:	e72080e7          	jalr	-398(ra) # 80000278 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    8000040e:	00010797          	auipc	a5,0x10
    80000412:	65278793          	add	a5,a5,1618 # 80010a60 <cons>
    80000416:	0a07a703          	lw	a4,160(a5)
    8000041a:	0017069b          	addw	a3,a4,1
    8000041e:	0006861b          	sext.w	a2,a3
    80000422:	0ad7a023          	sw	a3,160(a5)
    80000426:	07f77713          	and	a4,a4,127
    8000042a:	97ba                	add	a5,a5,a4
    8000042c:	4729                	li	a4,10
    8000042e:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    80000432:	00010797          	auipc	a5,0x10
    80000436:	6cc7a523          	sw	a2,1738(a5) # 80010afc <cons+0x9c>
        wakeup(&cons.r);
    8000043a:	00010517          	auipc	a0,0x10
    8000043e:	6be50513          	add	a0,a0,1726 # 80010af8 <cons+0x98>
    80000442:	00002097          	auipc	ra,0x2
    80000446:	cec080e7          	jalr	-788(ra) # 8000212e <wakeup>
    8000044a:	b575                	j	800002f6 <consoleintr+0x3c>

000000008000044c <consoleinit>:

void
consoleinit(void)
{
    8000044c:	1141                	add	sp,sp,-16
    8000044e:	e406                	sd	ra,8(sp)
    80000450:	e022                	sd	s0,0(sp)
    80000452:	0800                	add	s0,sp,16
  initlock(&cons.lock, "cons");
    80000454:	00008597          	auipc	a1,0x8
    80000458:	bbc58593          	add	a1,a1,-1092 # 80008010 <etext+0x10>
    8000045c:	00010517          	auipc	a0,0x10
    80000460:	60450513          	add	a0,a0,1540 # 80010a60 <cons>
    80000464:	00000097          	auipc	ra,0x0
    80000468:	6de080e7          	jalr	1758(ra) # 80000b42 <initlock>

  uartinit();
    8000046c:	00000097          	auipc	ra,0x0
    80000470:	32c080e7          	jalr	812(ra) # 80000798 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000474:	00022797          	auipc	a5,0x22
    80000478:	98478793          	add	a5,a5,-1660 # 80021df8 <devsw>
    8000047c:	00000717          	auipc	a4,0x0
    80000480:	ce870713          	add	a4,a4,-792 # 80000164 <consoleread>
    80000484:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    80000486:	00000717          	auipc	a4,0x0
    8000048a:	c7a70713          	add	a4,a4,-902 # 80000100 <consolewrite>
    8000048e:	ef98                	sd	a4,24(a5)
}
    80000490:	60a2                	ld	ra,8(sp)
    80000492:	6402                	ld	s0,0(sp)
    80000494:	0141                	add	sp,sp,16
    80000496:	8082                	ret

0000000080000498 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(int xx, int base, int sign)
{
    80000498:	7179                	add	sp,sp,-48
    8000049a:	f406                	sd	ra,40(sp)
    8000049c:	f022                	sd	s0,32(sp)
    8000049e:	ec26                	sd	s1,24(sp)
    800004a0:	e84a                	sd	s2,16(sp)
    800004a2:	1800                	add	s0,sp,48
  char buf[16];
  int i;
  uint x;

  if(sign && (sign = xx < 0))
    800004a4:	c219                	beqz	a2,800004aa <printint+0x12>
    800004a6:	08054763          	bltz	a0,80000534 <printint+0x9c>
    x = -xx;
  else
    x = xx;
    800004aa:	2501                	sext.w	a0,a0
    800004ac:	4881                	li	a7,0
    800004ae:	fd040693          	add	a3,s0,-48

  i = 0;
    800004b2:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    800004b4:	2581                	sext.w	a1,a1
    800004b6:	00008617          	auipc	a2,0x8
    800004ba:	b8a60613          	add	a2,a2,-1142 # 80008040 <digits>
    800004be:	883a                	mv	a6,a4
    800004c0:	2705                	addw	a4,a4,1
    800004c2:	02b577bb          	remuw	a5,a0,a1
    800004c6:	1782                	sll	a5,a5,0x20
    800004c8:	9381                	srl	a5,a5,0x20
    800004ca:	97b2                	add	a5,a5,a2
    800004cc:	0007c783          	lbu	a5,0(a5)
    800004d0:	00f68023          	sb	a5,0(a3)
  } while((x /= base) != 0);
    800004d4:	0005079b          	sext.w	a5,a0
    800004d8:	02b5553b          	divuw	a0,a0,a1
    800004dc:	0685                	add	a3,a3,1
    800004de:	feb7f0e3          	bgeu	a5,a1,800004be <printint+0x26>

  if(sign)
    800004e2:	00088c63          	beqz	a7,800004fa <printint+0x62>
    buf[i++] = '-';
    800004e6:	fe070793          	add	a5,a4,-32
    800004ea:	00878733          	add	a4,a5,s0
    800004ee:	02d00793          	li	a5,45
    800004f2:	fef70823          	sb	a5,-16(a4)
    800004f6:	0028071b          	addw	a4,a6,2

  while(--i >= 0)
    800004fa:	02e05763          	blez	a4,80000528 <printint+0x90>
    800004fe:	fd040793          	add	a5,s0,-48
    80000502:	00e784b3          	add	s1,a5,a4
    80000506:	fff78913          	add	s2,a5,-1
    8000050a:	993a                	add	s2,s2,a4
    8000050c:	377d                	addw	a4,a4,-1
    8000050e:	1702                	sll	a4,a4,0x20
    80000510:	9301                	srl	a4,a4,0x20
    80000512:	40e90933          	sub	s2,s2,a4
    consputc(buf[i]);
    80000516:	fff4c503          	lbu	a0,-1(s1)
    8000051a:	00000097          	auipc	ra,0x0
    8000051e:	d5e080e7          	jalr	-674(ra) # 80000278 <consputc>
  while(--i >= 0)
    80000522:	14fd                	add	s1,s1,-1
    80000524:	ff2499e3          	bne	s1,s2,80000516 <printint+0x7e>
}
    80000528:	70a2                	ld	ra,40(sp)
    8000052a:	7402                	ld	s0,32(sp)
    8000052c:	64e2                	ld	s1,24(sp)
    8000052e:	6942                	ld	s2,16(sp)
    80000530:	6145                	add	sp,sp,48
    80000532:	8082                	ret
    x = -xx;
    80000534:	40a0053b          	negw	a0,a0
  if(sign && (sign = xx < 0))
    80000538:	4885                	li	a7,1
    x = -xx;
    8000053a:	bf95                	j	800004ae <printint+0x16>

000000008000053c <panic>:
    release(&pr.lock);
}

void
panic(char *s)
{
    8000053c:	1101                	add	sp,sp,-32
    8000053e:	ec06                	sd	ra,24(sp)
    80000540:	e822                	sd	s0,16(sp)
    80000542:	e426                	sd	s1,8(sp)
    80000544:	1000                	add	s0,sp,32
    80000546:	84aa                	mv	s1,a0
  pr.locking = 0;
    80000548:	00010797          	auipc	a5,0x10
    8000054c:	5c07ac23          	sw	zero,1496(a5) # 80010b20 <pr+0x18>
  printf("panic: ");
    80000550:	00008517          	auipc	a0,0x8
    80000554:	ac850513          	add	a0,a0,-1336 # 80008018 <etext+0x18>
    80000558:	00000097          	auipc	ra,0x0
    8000055c:	02e080e7          	jalr	46(ra) # 80000586 <printf>
  printf(s);
    80000560:	8526                	mv	a0,s1
    80000562:	00000097          	auipc	ra,0x0
    80000566:	024080e7          	jalr	36(ra) # 80000586 <printf>
  printf("\n");
    8000056a:	00008517          	auipc	a0,0x8
    8000056e:	b5e50513          	add	a0,a0,-1186 # 800080c8 <digits+0x88>
    80000572:	00000097          	auipc	ra,0x0
    80000576:	014080e7          	jalr	20(ra) # 80000586 <printf>
  panicked = 1; // freeze uart output from other CPUs
    8000057a:	4785                	li	a5,1
    8000057c:	00008717          	auipc	a4,0x8
    80000580:	36f72223          	sw	a5,868(a4) # 800088e0 <panicked>
  for(;;)
    80000584:	a001                	j	80000584 <panic+0x48>

0000000080000586 <printf>:
{
    80000586:	7131                	add	sp,sp,-192
    80000588:	fc86                	sd	ra,120(sp)
    8000058a:	f8a2                	sd	s0,112(sp)
    8000058c:	f4a6                	sd	s1,104(sp)
    8000058e:	f0ca                	sd	s2,96(sp)
    80000590:	ecce                	sd	s3,88(sp)
    80000592:	e8d2                	sd	s4,80(sp)
    80000594:	e4d6                	sd	s5,72(sp)
    80000596:	e0da                	sd	s6,64(sp)
    80000598:	fc5e                	sd	s7,56(sp)
    8000059a:	f862                	sd	s8,48(sp)
    8000059c:	f466                	sd	s9,40(sp)
    8000059e:	f06a                	sd	s10,32(sp)
    800005a0:	ec6e                	sd	s11,24(sp)
    800005a2:	0100                	add	s0,sp,128
    800005a4:	8a2a                	mv	s4,a0
    800005a6:	e40c                	sd	a1,8(s0)
    800005a8:	e810                	sd	a2,16(s0)
    800005aa:	ec14                	sd	a3,24(s0)
    800005ac:	f018                	sd	a4,32(s0)
    800005ae:	f41c                	sd	a5,40(s0)
    800005b0:	03043823          	sd	a6,48(s0)
    800005b4:	03143c23          	sd	a7,56(s0)
  locking = pr.locking;
    800005b8:	00010d97          	auipc	s11,0x10
    800005bc:	568dad83          	lw	s11,1384(s11) # 80010b20 <pr+0x18>
  if(locking)
    800005c0:	020d9b63          	bnez	s11,800005f6 <printf+0x70>
  if (fmt == 0)
    800005c4:	040a0263          	beqz	s4,80000608 <printf+0x82>
  va_start(ap, fmt);
    800005c8:	00840793          	add	a5,s0,8
    800005cc:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
    800005d0:	000a4503          	lbu	a0,0(s4)
    800005d4:	14050f63          	beqz	a0,80000732 <printf+0x1ac>
    800005d8:	4981                	li	s3,0
    if(c != '%'){
    800005da:	02500a93          	li	s5,37
    switch(c){
    800005de:	07000b93          	li	s7,112
  consputc('x');
    800005e2:	4d41                	li	s10,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800005e4:	00008b17          	auipc	s6,0x8
    800005e8:	a5cb0b13          	add	s6,s6,-1444 # 80008040 <digits>
    switch(c){
    800005ec:	07300c93          	li	s9,115
    800005f0:	06400c13          	li	s8,100
    800005f4:	a82d                	j	8000062e <printf+0xa8>
    acquire(&pr.lock);
    800005f6:	00010517          	auipc	a0,0x10
    800005fa:	51250513          	add	a0,a0,1298 # 80010b08 <pr>
    800005fe:	00000097          	auipc	ra,0x0
    80000602:	5d4080e7          	jalr	1492(ra) # 80000bd2 <acquire>
    80000606:	bf7d                	j	800005c4 <printf+0x3e>
    panic("null fmt");
    80000608:	00008517          	auipc	a0,0x8
    8000060c:	a2050513          	add	a0,a0,-1504 # 80008028 <etext+0x28>
    80000610:	00000097          	auipc	ra,0x0
    80000614:	f2c080e7          	jalr	-212(ra) # 8000053c <panic>
      consputc(c);
    80000618:	00000097          	auipc	ra,0x0
    8000061c:	c60080e7          	jalr	-928(ra) # 80000278 <consputc>
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
    80000620:	2985                	addw	s3,s3,1
    80000622:	013a07b3          	add	a5,s4,s3
    80000626:	0007c503          	lbu	a0,0(a5)
    8000062a:	10050463          	beqz	a0,80000732 <printf+0x1ac>
    if(c != '%'){
    8000062e:	ff5515e3          	bne	a0,s5,80000618 <printf+0x92>
    c = fmt[++i] & 0xff;
    80000632:	2985                	addw	s3,s3,1
    80000634:	013a07b3          	add	a5,s4,s3
    80000638:	0007c783          	lbu	a5,0(a5)
    8000063c:	0007849b          	sext.w	s1,a5
    if(c == 0)
    80000640:	cbed                	beqz	a5,80000732 <printf+0x1ac>
    switch(c){
    80000642:	05778a63          	beq	a5,s7,80000696 <printf+0x110>
    80000646:	02fbf663          	bgeu	s7,a5,80000672 <printf+0xec>
    8000064a:	09978863          	beq	a5,s9,800006da <printf+0x154>
    8000064e:	07800713          	li	a4,120
    80000652:	0ce79563          	bne	a5,a4,8000071c <printf+0x196>
      printint(va_arg(ap, int), 16, 1);
    80000656:	f8843783          	ld	a5,-120(s0)
    8000065a:	00878713          	add	a4,a5,8
    8000065e:	f8e43423          	sd	a4,-120(s0)
    80000662:	4605                	li	a2,1
    80000664:	85ea                	mv	a1,s10
    80000666:	4388                	lw	a0,0(a5)
    80000668:	00000097          	auipc	ra,0x0
    8000066c:	e30080e7          	jalr	-464(ra) # 80000498 <printint>
      break;
    80000670:	bf45                	j	80000620 <printf+0x9a>
    switch(c){
    80000672:	09578f63          	beq	a5,s5,80000710 <printf+0x18a>
    80000676:	0b879363          	bne	a5,s8,8000071c <printf+0x196>
      printint(va_arg(ap, int), 10, 1);
    8000067a:	f8843783          	ld	a5,-120(s0)
    8000067e:	00878713          	add	a4,a5,8
    80000682:	f8e43423          	sd	a4,-120(s0)
    80000686:	4605                	li	a2,1
    80000688:	45a9                	li	a1,10
    8000068a:	4388                	lw	a0,0(a5)
    8000068c:	00000097          	auipc	ra,0x0
    80000690:	e0c080e7          	jalr	-500(ra) # 80000498 <printint>
      break;
    80000694:	b771                	j	80000620 <printf+0x9a>
      printptr(va_arg(ap, uint64));
    80000696:	f8843783          	ld	a5,-120(s0)
    8000069a:	00878713          	add	a4,a5,8
    8000069e:	f8e43423          	sd	a4,-120(s0)
    800006a2:	0007b903          	ld	s2,0(a5)
  consputc('0');
    800006a6:	03000513          	li	a0,48
    800006aa:	00000097          	auipc	ra,0x0
    800006ae:	bce080e7          	jalr	-1074(ra) # 80000278 <consputc>
  consputc('x');
    800006b2:	07800513          	li	a0,120
    800006b6:	00000097          	auipc	ra,0x0
    800006ba:	bc2080e7          	jalr	-1086(ra) # 80000278 <consputc>
    800006be:	84ea                	mv	s1,s10
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800006c0:	03c95793          	srl	a5,s2,0x3c
    800006c4:	97da                	add	a5,a5,s6
    800006c6:	0007c503          	lbu	a0,0(a5)
    800006ca:	00000097          	auipc	ra,0x0
    800006ce:	bae080e7          	jalr	-1106(ra) # 80000278 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    800006d2:	0912                	sll	s2,s2,0x4
    800006d4:	34fd                	addw	s1,s1,-1
    800006d6:	f4ed                	bnez	s1,800006c0 <printf+0x13a>
    800006d8:	b7a1                	j	80000620 <printf+0x9a>
      if((s = va_arg(ap, char*)) == 0)
    800006da:	f8843783          	ld	a5,-120(s0)
    800006de:	00878713          	add	a4,a5,8
    800006e2:	f8e43423          	sd	a4,-120(s0)
    800006e6:	6384                	ld	s1,0(a5)
    800006e8:	cc89                	beqz	s1,80000702 <printf+0x17c>
      for(; *s; s++)
    800006ea:	0004c503          	lbu	a0,0(s1)
    800006ee:	d90d                	beqz	a0,80000620 <printf+0x9a>
        consputc(*s);
    800006f0:	00000097          	auipc	ra,0x0
    800006f4:	b88080e7          	jalr	-1144(ra) # 80000278 <consputc>
      for(; *s; s++)
    800006f8:	0485                	add	s1,s1,1
    800006fa:	0004c503          	lbu	a0,0(s1)
    800006fe:	f96d                	bnez	a0,800006f0 <printf+0x16a>
    80000700:	b705                	j	80000620 <printf+0x9a>
        s = "(null)";
    80000702:	00008497          	auipc	s1,0x8
    80000706:	91e48493          	add	s1,s1,-1762 # 80008020 <etext+0x20>
      for(; *s; s++)
    8000070a:	02800513          	li	a0,40
    8000070e:	b7cd                	j	800006f0 <printf+0x16a>
      consputc('%');
    80000710:	8556                	mv	a0,s5
    80000712:	00000097          	auipc	ra,0x0
    80000716:	b66080e7          	jalr	-1178(ra) # 80000278 <consputc>
      break;
    8000071a:	b719                	j	80000620 <printf+0x9a>
      consputc('%');
    8000071c:	8556                	mv	a0,s5
    8000071e:	00000097          	auipc	ra,0x0
    80000722:	b5a080e7          	jalr	-1190(ra) # 80000278 <consputc>
      consputc(c);
    80000726:	8526                	mv	a0,s1
    80000728:	00000097          	auipc	ra,0x0
    8000072c:	b50080e7          	jalr	-1200(ra) # 80000278 <consputc>
      break;
    80000730:	bdc5                	j	80000620 <printf+0x9a>
  if(locking)
    80000732:	020d9163          	bnez	s11,80000754 <printf+0x1ce>
}
    80000736:	70e6                	ld	ra,120(sp)
    80000738:	7446                	ld	s0,112(sp)
    8000073a:	74a6                	ld	s1,104(sp)
    8000073c:	7906                	ld	s2,96(sp)
    8000073e:	69e6                	ld	s3,88(sp)
    80000740:	6a46                	ld	s4,80(sp)
    80000742:	6aa6                	ld	s5,72(sp)
    80000744:	6b06                	ld	s6,64(sp)
    80000746:	7be2                	ld	s7,56(sp)
    80000748:	7c42                	ld	s8,48(sp)
    8000074a:	7ca2                	ld	s9,40(sp)
    8000074c:	7d02                	ld	s10,32(sp)
    8000074e:	6de2                	ld	s11,24(sp)
    80000750:	6129                	add	sp,sp,192
    80000752:	8082                	ret
    release(&pr.lock);
    80000754:	00010517          	auipc	a0,0x10
    80000758:	3b450513          	add	a0,a0,948 # 80010b08 <pr>
    8000075c:	00000097          	auipc	ra,0x0
    80000760:	52a080e7          	jalr	1322(ra) # 80000c86 <release>
}
    80000764:	bfc9                	j	80000736 <printf+0x1b0>

0000000080000766 <printfinit>:
    ;
}

void
printfinit(void)
{
    80000766:	1101                	add	sp,sp,-32
    80000768:	ec06                	sd	ra,24(sp)
    8000076a:	e822                	sd	s0,16(sp)
    8000076c:	e426                	sd	s1,8(sp)
    8000076e:	1000                	add	s0,sp,32
  initlock(&pr.lock, "pr");
    80000770:	00010497          	auipc	s1,0x10
    80000774:	39848493          	add	s1,s1,920 # 80010b08 <pr>
    80000778:	00008597          	auipc	a1,0x8
    8000077c:	8c058593          	add	a1,a1,-1856 # 80008038 <etext+0x38>
    80000780:	8526                	mv	a0,s1
    80000782:	00000097          	auipc	ra,0x0
    80000786:	3c0080e7          	jalr	960(ra) # 80000b42 <initlock>
  pr.locking = 1;
    8000078a:	4785                	li	a5,1
    8000078c:	cc9c                	sw	a5,24(s1)
}
    8000078e:	60e2                	ld	ra,24(sp)
    80000790:	6442                	ld	s0,16(sp)
    80000792:	64a2                	ld	s1,8(sp)
    80000794:	6105                	add	sp,sp,32
    80000796:	8082                	ret

0000000080000798 <uartinit>:

void uartstart();

void
uartinit(void)
{
    80000798:	1141                	add	sp,sp,-16
    8000079a:	e406                	sd	ra,8(sp)
    8000079c:	e022                	sd	s0,0(sp)
    8000079e:	0800                	add	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    800007a0:	100007b7          	lui	a5,0x10000
    800007a4:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    800007a8:	f8000713          	li	a4,-128
    800007ac:	00e781a3          	sb	a4,3(a5)

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    800007b0:	470d                	li	a4,3
    800007b2:	00e78023          	sb	a4,0(a5)

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    800007b6:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    800007ba:	00e781a3          	sb	a4,3(a5)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    800007be:	469d                	li	a3,7
    800007c0:	00d78123          	sb	a3,2(a5)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    800007c4:	00e780a3          	sb	a4,1(a5)

  initlock(&uart_tx_lock, "uart");
    800007c8:	00008597          	auipc	a1,0x8
    800007cc:	89058593          	add	a1,a1,-1904 # 80008058 <digits+0x18>
    800007d0:	00010517          	auipc	a0,0x10
    800007d4:	35850513          	add	a0,a0,856 # 80010b28 <uart_tx_lock>
    800007d8:	00000097          	auipc	ra,0x0
    800007dc:	36a080e7          	jalr	874(ra) # 80000b42 <initlock>
}
    800007e0:	60a2                	ld	ra,8(sp)
    800007e2:	6402                	ld	s0,0(sp)
    800007e4:	0141                	add	sp,sp,16
    800007e6:	8082                	ret

00000000800007e8 <uartputc_sync>:
// use interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    800007e8:	1101                	add	sp,sp,-32
    800007ea:	ec06                	sd	ra,24(sp)
    800007ec:	e822                	sd	s0,16(sp)
    800007ee:	e426                	sd	s1,8(sp)
    800007f0:	1000                	add	s0,sp,32
    800007f2:	84aa                	mv	s1,a0
  push_off();
    800007f4:	00000097          	auipc	ra,0x0
    800007f8:	392080e7          	jalr	914(ra) # 80000b86 <push_off>

  if(panicked){
    800007fc:	00008797          	auipc	a5,0x8
    80000800:	0e47a783          	lw	a5,228(a5) # 800088e0 <panicked>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    80000804:	10000737          	lui	a4,0x10000
  if(panicked){
    80000808:	c391                	beqz	a5,8000080c <uartputc_sync+0x24>
    for(;;)
    8000080a:	a001                	j	8000080a <uartputc_sync+0x22>
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000080c:	00574783          	lbu	a5,5(a4) # 10000005 <_entry-0x6ffffffb>
    80000810:	0207f793          	and	a5,a5,32
    80000814:	dfe5                	beqz	a5,8000080c <uartputc_sync+0x24>
    ;
  WriteReg(THR, c);
    80000816:	0ff4f513          	zext.b	a0,s1
    8000081a:	100007b7          	lui	a5,0x10000
    8000081e:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  pop_off();
    80000822:	00000097          	auipc	ra,0x0
    80000826:	404080e7          	jalr	1028(ra) # 80000c26 <pop_off>
}
    8000082a:	60e2                	ld	ra,24(sp)
    8000082c:	6442                	ld	s0,16(sp)
    8000082e:	64a2                	ld	s1,8(sp)
    80000830:	6105                	add	sp,sp,32
    80000832:	8082                	ret

0000000080000834 <uartstart>:
// called from both the top- and bottom-half.
void
uartstart()
{
  while(1){
    if(uart_tx_w == uart_tx_r){
    80000834:	00008797          	auipc	a5,0x8
    80000838:	0b47b783          	ld	a5,180(a5) # 800088e8 <uart_tx_r>
    8000083c:	00008717          	auipc	a4,0x8
    80000840:	0b473703          	ld	a4,180(a4) # 800088f0 <uart_tx_w>
    80000844:	06f70a63          	beq	a4,a5,800008b8 <uartstart+0x84>
{
    80000848:	7139                	add	sp,sp,-64
    8000084a:	fc06                	sd	ra,56(sp)
    8000084c:	f822                	sd	s0,48(sp)
    8000084e:	f426                	sd	s1,40(sp)
    80000850:	f04a                	sd	s2,32(sp)
    80000852:	ec4e                	sd	s3,24(sp)
    80000854:	e852                	sd	s4,16(sp)
    80000856:	e456                	sd	s5,8(sp)
    80000858:	0080                	add	s0,sp,64
      // transmit buffer is empty.
      return;
    }
    
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    8000085a:	10000937          	lui	s2,0x10000
      // so we cannot give it another byte.
      // it will interrupt when it's ready for a new byte.
      return;
    }
    
    int c = uart_tx_buf[uart_tx_r % UART_TX_BUF_SIZE];
    8000085e:	00010a17          	auipc	s4,0x10
    80000862:	2caa0a13          	add	s4,s4,714 # 80010b28 <uart_tx_lock>
    uart_tx_r += 1;
    80000866:	00008497          	auipc	s1,0x8
    8000086a:	08248493          	add	s1,s1,130 # 800088e8 <uart_tx_r>
    if(uart_tx_w == uart_tx_r){
    8000086e:	00008997          	auipc	s3,0x8
    80000872:	08298993          	add	s3,s3,130 # 800088f0 <uart_tx_w>
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    80000876:	00594703          	lbu	a4,5(s2) # 10000005 <_entry-0x6ffffffb>
    8000087a:	02077713          	and	a4,a4,32
    8000087e:	c705                	beqz	a4,800008a6 <uartstart+0x72>
    int c = uart_tx_buf[uart_tx_r % UART_TX_BUF_SIZE];
    80000880:	01f7f713          	and	a4,a5,31
    80000884:	9752                	add	a4,a4,s4
    80000886:	01874a83          	lbu	s5,24(a4)
    uart_tx_r += 1;
    8000088a:	0785                	add	a5,a5,1
    8000088c:	e09c                	sd	a5,0(s1)
    
    // maybe uartputc() is waiting for space in the buffer.
    wakeup(&uart_tx_r);
    8000088e:	8526                	mv	a0,s1
    80000890:	00002097          	auipc	ra,0x2
    80000894:	89e080e7          	jalr	-1890(ra) # 8000212e <wakeup>
    
    WriteReg(THR, c);
    80000898:	01590023          	sb	s5,0(s2)
    if(uart_tx_w == uart_tx_r){
    8000089c:	609c                	ld	a5,0(s1)
    8000089e:	0009b703          	ld	a4,0(s3)
    800008a2:	fcf71ae3          	bne	a4,a5,80000876 <uartstart+0x42>
  }
}
    800008a6:	70e2                	ld	ra,56(sp)
    800008a8:	7442                	ld	s0,48(sp)
    800008aa:	74a2                	ld	s1,40(sp)
    800008ac:	7902                	ld	s2,32(sp)
    800008ae:	69e2                	ld	s3,24(sp)
    800008b0:	6a42                	ld	s4,16(sp)
    800008b2:	6aa2                	ld	s5,8(sp)
    800008b4:	6121                	add	sp,sp,64
    800008b6:	8082                	ret
    800008b8:	8082                	ret

00000000800008ba <uartputc>:
{
    800008ba:	7179                	add	sp,sp,-48
    800008bc:	f406                	sd	ra,40(sp)
    800008be:	f022                	sd	s0,32(sp)
    800008c0:	ec26                	sd	s1,24(sp)
    800008c2:	e84a                	sd	s2,16(sp)
    800008c4:	e44e                	sd	s3,8(sp)
    800008c6:	e052                	sd	s4,0(sp)
    800008c8:	1800                	add	s0,sp,48
    800008ca:	8a2a                	mv	s4,a0
  acquire(&uart_tx_lock);
    800008cc:	00010517          	auipc	a0,0x10
    800008d0:	25c50513          	add	a0,a0,604 # 80010b28 <uart_tx_lock>
    800008d4:	00000097          	auipc	ra,0x0
    800008d8:	2fe080e7          	jalr	766(ra) # 80000bd2 <acquire>
  if(panicked){
    800008dc:	00008797          	auipc	a5,0x8
    800008e0:	0047a783          	lw	a5,4(a5) # 800088e0 <panicked>
    800008e4:	e7c9                	bnez	a5,8000096e <uartputc+0xb4>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    800008e6:	00008717          	auipc	a4,0x8
    800008ea:	00a73703          	ld	a4,10(a4) # 800088f0 <uart_tx_w>
    800008ee:	00008797          	auipc	a5,0x8
    800008f2:	ffa7b783          	ld	a5,-6(a5) # 800088e8 <uart_tx_r>
    800008f6:	02078793          	add	a5,a5,32
    sleep(&uart_tx_r, &uart_tx_lock);
    800008fa:	00010997          	auipc	s3,0x10
    800008fe:	22e98993          	add	s3,s3,558 # 80010b28 <uart_tx_lock>
    80000902:	00008497          	auipc	s1,0x8
    80000906:	fe648493          	add	s1,s1,-26 # 800088e8 <uart_tx_r>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    8000090a:	00008917          	auipc	s2,0x8
    8000090e:	fe690913          	add	s2,s2,-26 # 800088f0 <uart_tx_w>
    80000912:	00e79f63          	bne	a5,a4,80000930 <uartputc+0x76>
    sleep(&uart_tx_r, &uart_tx_lock);
    80000916:	85ce                	mv	a1,s3
    80000918:	8526                	mv	a0,s1
    8000091a:	00001097          	auipc	ra,0x1
    8000091e:	7b0080e7          	jalr	1968(ra) # 800020ca <sleep>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    80000922:	00093703          	ld	a4,0(s2)
    80000926:	609c                	ld	a5,0(s1)
    80000928:	02078793          	add	a5,a5,32
    8000092c:	fee785e3          	beq	a5,a4,80000916 <uartputc+0x5c>
  uart_tx_buf[uart_tx_w % UART_TX_BUF_SIZE] = c;
    80000930:	00010497          	auipc	s1,0x10
    80000934:	1f848493          	add	s1,s1,504 # 80010b28 <uart_tx_lock>
    80000938:	01f77793          	and	a5,a4,31
    8000093c:	97a6                	add	a5,a5,s1
    8000093e:	01478c23          	sb	s4,24(a5)
  uart_tx_w += 1;
    80000942:	0705                	add	a4,a4,1
    80000944:	00008797          	auipc	a5,0x8
    80000948:	fae7b623          	sd	a4,-84(a5) # 800088f0 <uart_tx_w>
  uartstart();
    8000094c:	00000097          	auipc	ra,0x0
    80000950:	ee8080e7          	jalr	-280(ra) # 80000834 <uartstart>
  release(&uart_tx_lock);
    80000954:	8526                	mv	a0,s1
    80000956:	00000097          	auipc	ra,0x0
    8000095a:	330080e7          	jalr	816(ra) # 80000c86 <release>
}
    8000095e:	70a2                	ld	ra,40(sp)
    80000960:	7402                	ld	s0,32(sp)
    80000962:	64e2                	ld	s1,24(sp)
    80000964:	6942                	ld	s2,16(sp)
    80000966:	69a2                	ld	s3,8(sp)
    80000968:	6a02                	ld	s4,0(sp)
    8000096a:	6145                	add	sp,sp,48
    8000096c:	8082                	ret
    for(;;)
    8000096e:	a001                	j	8000096e <uartputc+0xb4>

0000000080000970 <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    80000970:	1141                	add	sp,sp,-16
    80000972:	e422                	sd	s0,8(sp)
    80000974:	0800                	add	s0,sp,16
  if(ReadReg(LSR) & 0x01){
    80000976:	100007b7          	lui	a5,0x10000
    8000097a:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    8000097e:	8b85                	and	a5,a5,1
    80000980:	cb81                	beqz	a5,80000990 <uartgetc+0x20>
    // input data is ready.
    return ReadReg(RHR);
    80000982:	100007b7          	lui	a5,0x10000
    80000986:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    8000098a:	6422                	ld	s0,8(sp)
    8000098c:	0141                	add	sp,sp,16
    8000098e:	8082                	ret
    return -1;
    80000990:	557d                	li	a0,-1
    80000992:	bfe5                	j	8000098a <uartgetc+0x1a>

0000000080000994 <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    80000994:	1101                	add	sp,sp,-32
    80000996:	ec06                	sd	ra,24(sp)
    80000998:	e822                	sd	s0,16(sp)
    8000099a:	e426                	sd	s1,8(sp)
    8000099c:	1000                	add	s0,sp,32
  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    8000099e:	54fd                	li	s1,-1
    800009a0:	a029                	j	800009aa <uartintr+0x16>
      break;
    consoleintr(c);
    800009a2:	00000097          	auipc	ra,0x0
    800009a6:	918080e7          	jalr	-1768(ra) # 800002ba <consoleintr>
    int c = uartgetc();
    800009aa:	00000097          	auipc	ra,0x0
    800009ae:	fc6080e7          	jalr	-58(ra) # 80000970 <uartgetc>
    if(c == -1)
    800009b2:	fe9518e3          	bne	a0,s1,800009a2 <uartintr+0xe>
  }

  // send buffered characters.
  acquire(&uart_tx_lock);
    800009b6:	00010497          	auipc	s1,0x10
    800009ba:	17248493          	add	s1,s1,370 # 80010b28 <uart_tx_lock>
    800009be:	8526                	mv	a0,s1
    800009c0:	00000097          	auipc	ra,0x0
    800009c4:	212080e7          	jalr	530(ra) # 80000bd2 <acquire>
  uartstart();
    800009c8:	00000097          	auipc	ra,0x0
    800009cc:	e6c080e7          	jalr	-404(ra) # 80000834 <uartstart>
  release(&uart_tx_lock);
    800009d0:	8526                	mv	a0,s1
    800009d2:	00000097          	auipc	ra,0x0
    800009d6:	2b4080e7          	jalr	692(ra) # 80000c86 <release>
}
    800009da:	60e2                	ld	ra,24(sp)
    800009dc:	6442                	ld	s0,16(sp)
    800009de:	64a2                	ld	s1,8(sp)
    800009e0:	6105                	add	sp,sp,32
    800009e2:	8082                	ret

00000000800009e4 <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    800009e4:	1101                	add	sp,sp,-32
    800009e6:	ec06                	sd	ra,24(sp)
    800009e8:	e822                	sd	s0,16(sp)
    800009ea:	e426                	sd	s1,8(sp)
    800009ec:	e04a                	sd	s2,0(sp)
    800009ee:	1000                	add	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    800009f0:	03451793          	sll	a5,a0,0x34
    800009f4:	ebb9                	bnez	a5,80000a4a <kfree+0x66>
    800009f6:	84aa                	mv	s1,a0
    800009f8:	00022797          	auipc	a5,0x22
    800009fc:	59878793          	add	a5,a5,1432 # 80022f90 <end>
    80000a00:	04f56563          	bltu	a0,a5,80000a4a <kfree+0x66>
    80000a04:	47c5                	li	a5,17
    80000a06:	07ee                	sll	a5,a5,0x1b
    80000a08:	04f57163          	bgeu	a0,a5,80000a4a <kfree+0x66>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a0c:	6605                	lui	a2,0x1
    80000a0e:	4585                	li	a1,1
    80000a10:	00000097          	auipc	ra,0x0
    80000a14:	2be080e7          	jalr	702(ra) # 80000cce <memset>

  r = (struct run*)pa;

  acquire(&kmem.lock);
    80000a18:	00010917          	auipc	s2,0x10
    80000a1c:	14890913          	add	s2,s2,328 # 80010b60 <kmem>
    80000a20:	854a                	mv	a0,s2
    80000a22:	00000097          	auipc	ra,0x0
    80000a26:	1b0080e7          	jalr	432(ra) # 80000bd2 <acquire>
  r->next = kmem.freelist;
    80000a2a:	01893783          	ld	a5,24(s2)
    80000a2e:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000a30:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000a34:	854a                	mv	a0,s2
    80000a36:	00000097          	auipc	ra,0x0
    80000a3a:	250080e7          	jalr	592(ra) # 80000c86 <release>
}
    80000a3e:	60e2                	ld	ra,24(sp)
    80000a40:	6442                	ld	s0,16(sp)
    80000a42:	64a2                	ld	s1,8(sp)
    80000a44:	6902                	ld	s2,0(sp)
    80000a46:	6105                	add	sp,sp,32
    80000a48:	8082                	ret
    panic("kfree");
    80000a4a:	00007517          	auipc	a0,0x7
    80000a4e:	61650513          	add	a0,a0,1558 # 80008060 <digits+0x20>
    80000a52:	00000097          	auipc	ra,0x0
    80000a56:	aea080e7          	jalr	-1302(ra) # 8000053c <panic>

0000000080000a5a <freerange>:
{
    80000a5a:	7179                	add	sp,sp,-48
    80000a5c:	f406                	sd	ra,40(sp)
    80000a5e:	f022                	sd	s0,32(sp)
    80000a60:	ec26                	sd	s1,24(sp)
    80000a62:	e84a                	sd	s2,16(sp)
    80000a64:	e44e                	sd	s3,8(sp)
    80000a66:	e052                	sd	s4,0(sp)
    80000a68:	1800                	add	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000a6a:	6785                	lui	a5,0x1
    80000a6c:	fff78713          	add	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000a70:	00e504b3          	add	s1,a0,a4
    80000a74:	777d                	lui	a4,0xfffff
    80000a76:	8cf9                	and	s1,s1,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000a78:	94be                	add	s1,s1,a5
    80000a7a:	0095ee63          	bltu	a1,s1,80000a96 <freerange+0x3c>
    80000a7e:	892e                	mv	s2,a1
    kfree(p);
    80000a80:	7a7d                	lui	s4,0xfffff
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000a82:	6985                	lui	s3,0x1
    kfree(p);
    80000a84:	01448533          	add	a0,s1,s4
    80000a88:	00000097          	auipc	ra,0x0
    80000a8c:	f5c080e7          	jalr	-164(ra) # 800009e4 <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000a90:	94ce                	add	s1,s1,s3
    80000a92:	fe9979e3          	bgeu	s2,s1,80000a84 <freerange+0x2a>
}
    80000a96:	70a2                	ld	ra,40(sp)
    80000a98:	7402                	ld	s0,32(sp)
    80000a9a:	64e2                	ld	s1,24(sp)
    80000a9c:	6942                	ld	s2,16(sp)
    80000a9e:	69a2                	ld	s3,8(sp)
    80000aa0:	6a02                	ld	s4,0(sp)
    80000aa2:	6145                	add	sp,sp,48
    80000aa4:	8082                	ret

0000000080000aa6 <kinit>:
{
    80000aa6:	1141                	add	sp,sp,-16
    80000aa8:	e406                	sd	ra,8(sp)
    80000aaa:	e022                	sd	s0,0(sp)
    80000aac:	0800                	add	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000aae:	00007597          	auipc	a1,0x7
    80000ab2:	5ba58593          	add	a1,a1,1466 # 80008068 <digits+0x28>
    80000ab6:	00010517          	auipc	a0,0x10
    80000aba:	0aa50513          	add	a0,a0,170 # 80010b60 <kmem>
    80000abe:	00000097          	auipc	ra,0x0
    80000ac2:	084080e7          	jalr	132(ra) # 80000b42 <initlock>
  freerange(end, (void*)PHYSTOP);
    80000ac6:	45c5                	li	a1,17
    80000ac8:	05ee                	sll	a1,a1,0x1b
    80000aca:	00022517          	auipc	a0,0x22
    80000ace:	4c650513          	add	a0,a0,1222 # 80022f90 <end>
    80000ad2:	00000097          	auipc	ra,0x0
    80000ad6:	f88080e7          	jalr	-120(ra) # 80000a5a <freerange>
}
    80000ada:	60a2                	ld	ra,8(sp)
    80000adc:	6402                	ld	s0,0(sp)
    80000ade:	0141                	add	sp,sp,16
    80000ae0:	8082                	ret

0000000080000ae2 <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000ae2:	1101                	add	sp,sp,-32
    80000ae4:	ec06                	sd	ra,24(sp)
    80000ae6:	e822                	sd	s0,16(sp)
    80000ae8:	e426                	sd	s1,8(sp)
    80000aea:	1000                	add	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000aec:	00010497          	auipc	s1,0x10
    80000af0:	07448493          	add	s1,s1,116 # 80010b60 <kmem>
    80000af4:	8526                	mv	a0,s1
    80000af6:	00000097          	auipc	ra,0x0
    80000afa:	0dc080e7          	jalr	220(ra) # 80000bd2 <acquire>
  r = kmem.freelist;
    80000afe:	6c84                	ld	s1,24(s1)
  if(r)
    80000b00:	c885                	beqz	s1,80000b30 <kalloc+0x4e>
    kmem.freelist = r->next;
    80000b02:	609c                	ld	a5,0(s1)
    80000b04:	00010517          	auipc	a0,0x10
    80000b08:	05c50513          	add	a0,a0,92 # 80010b60 <kmem>
    80000b0c:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000b0e:	00000097          	auipc	ra,0x0
    80000b12:	178080e7          	jalr	376(ra) # 80000c86 <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000b16:	6605                	lui	a2,0x1
    80000b18:	4595                	li	a1,5
    80000b1a:	8526                	mv	a0,s1
    80000b1c:	00000097          	auipc	ra,0x0
    80000b20:	1b2080e7          	jalr	434(ra) # 80000cce <memset>
  return (void*)r;
}
    80000b24:	8526                	mv	a0,s1
    80000b26:	60e2                	ld	ra,24(sp)
    80000b28:	6442                	ld	s0,16(sp)
    80000b2a:	64a2                	ld	s1,8(sp)
    80000b2c:	6105                	add	sp,sp,32
    80000b2e:	8082                	ret
  release(&kmem.lock);
    80000b30:	00010517          	auipc	a0,0x10
    80000b34:	03050513          	add	a0,a0,48 # 80010b60 <kmem>
    80000b38:	00000097          	auipc	ra,0x0
    80000b3c:	14e080e7          	jalr	334(ra) # 80000c86 <release>
  if(r)
    80000b40:	b7d5                	j	80000b24 <kalloc+0x42>

0000000080000b42 <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000b42:	1141                	add	sp,sp,-16
    80000b44:	e422                	sd	s0,8(sp)
    80000b46:	0800                	add	s0,sp,16
  lk->name = name;
    80000b48:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000b4a:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000b4e:	00053823          	sd	zero,16(a0)
}
    80000b52:	6422                	ld	s0,8(sp)
    80000b54:	0141                	add	sp,sp,16
    80000b56:	8082                	ret

0000000080000b58 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000b58:	411c                	lw	a5,0(a0)
    80000b5a:	e399                	bnez	a5,80000b60 <holding+0x8>
    80000b5c:	4501                	li	a0,0
  return r;
}
    80000b5e:	8082                	ret
{
    80000b60:	1101                	add	sp,sp,-32
    80000b62:	ec06                	sd	ra,24(sp)
    80000b64:	e822                	sd	s0,16(sp)
    80000b66:	e426                	sd	s1,8(sp)
    80000b68:	1000                	add	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000b6a:	6904                	ld	s1,16(a0)
    80000b6c:	00001097          	auipc	ra,0x1
    80000b70:	e26080e7          	jalr	-474(ra) # 80001992 <mycpu>
    80000b74:	40a48533          	sub	a0,s1,a0
    80000b78:	00153513          	seqz	a0,a0
}
    80000b7c:	60e2                	ld	ra,24(sp)
    80000b7e:	6442                	ld	s0,16(sp)
    80000b80:	64a2                	ld	s1,8(sp)
    80000b82:	6105                	add	sp,sp,32
    80000b84:	8082                	ret

0000000080000b86 <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000b86:	1101                	add	sp,sp,-32
    80000b88:	ec06                	sd	ra,24(sp)
    80000b8a:	e822                	sd	s0,16(sp)
    80000b8c:	e426                	sd	s1,8(sp)
    80000b8e:	1000                	add	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000b90:	100024f3          	csrr	s1,sstatus
    80000b94:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000b98:	9bf5                	and	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000b9a:	10079073          	csrw	sstatus,a5
  int old = intr_get();

  intr_off();
  if(mycpu()->noff == 0)
    80000b9e:	00001097          	auipc	ra,0x1
    80000ba2:	df4080e7          	jalr	-524(ra) # 80001992 <mycpu>
    80000ba6:	5d3c                	lw	a5,120(a0)
    80000ba8:	cf89                	beqz	a5,80000bc2 <push_off+0x3c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000baa:	00001097          	auipc	ra,0x1
    80000bae:	de8080e7          	jalr	-536(ra) # 80001992 <mycpu>
    80000bb2:	5d3c                	lw	a5,120(a0)
    80000bb4:	2785                	addw	a5,a5,1
    80000bb6:	dd3c                	sw	a5,120(a0)
}
    80000bb8:	60e2                	ld	ra,24(sp)
    80000bba:	6442                	ld	s0,16(sp)
    80000bbc:	64a2                	ld	s1,8(sp)
    80000bbe:	6105                	add	sp,sp,32
    80000bc0:	8082                	ret
    mycpu()->intena = old;
    80000bc2:	00001097          	auipc	ra,0x1
    80000bc6:	dd0080e7          	jalr	-560(ra) # 80001992 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000bca:	8085                	srl	s1,s1,0x1
    80000bcc:	8885                	and	s1,s1,1
    80000bce:	dd64                	sw	s1,124(a0)
    80000bd0:	bfe9                	j	80000baa <push_off+0x24>

0000000080000bd2 <acquire>:
{
    80000bd2:	1101                	add	sp,sp,-32
    80000bd4:	ec06                	sd	ra,24(sp)
    80000bd6:	e822                	sd	s0,16(sp)
    80000bd8:	e426                	sd	s1,8(sp)
    80000bda:	1000                	add	s0,sp,32
    80000bdc:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000bde:	00000097          	auipc	ra,0x0
    80000be2:	fa8080e7          	jalr	-88(ra) # 80000b86 <push_off>
  if(holding(lk))
    80000be6:	8526                	mv	a0,s1
    80000be8:	00000097          	auipc	ra,0x0
    80000bec:	f70080e7          	jalr	-144(ra) # 80000b58 <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000bf0:	4705                	li	a4,1
  if(holding(lk))
    80000bf2:	e115                	bnez	a0,80000c16 <acquire+0x44>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000bf4:	87ba                	mv	a5,a4
    80000bf6:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000bfa:	2781                	sext.w	a5,a5
    80000bfc:	ffe5                	bnez	a5,80000bf4 <acquire+0x22>
  __sync_synchronize();
    80000bfe:	0ff0000f          	fence
  lk->cpu = mycpu();
    80000c02:	00001097          	auipc	ra,0x1
    80000c06:	d90080e7          	jalr	-624(ra) # 80001992 <mycpu>
    80000c0a:	e888                	sd	a0,16(s1)
}
    80000c0c:	60e2                	ld	ra,24(sp)
    80000c0e:	6442                	ld	s0,16(sp)
    80000c10:	64a2                	ld	s1,8(sp)
    80000c12:	6105                	add	sp,sp,32
    80000c14:	8082                	ret
    panic("acquire");
    80000c16:	00007517          	auipc	a0,0x7
    80000c1a:	45a50513          	add	a0,a0,1114 # 80008070 <digits+0x30>
    80000c1e:	00000097          	auipc	ra,0x0
    80000c22:	91e080e7          	jalr	-1762(ra) # 8000053c <panic>

0000000080000c26 <pop_off>:

void
pop_off(void)
{
    80000c26:	1141                	add	sp,sp,-16
    80000c28:	e406                	sd	ra,8(sp)
    80000c2a:	e022                	sd	s0,0(sp)
    80000c2c:	0800                	add	s0,sp,16
  struct cpu *c = mycpu();
    80000c2e:	00001097          	auipc	ra,0x1
    80000c32:	d64080e7          	jalr	-668(ra) # 80001992 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c36:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000c3a:	8b89                	and	a5,a5,2
  if(intr_get())
    80000c3c:	e78d                	bnez	a5,80000c66 <pop_off+0x40>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000c3e:	5d3c                	lw	a5,120(a0)
    80000c40:	02f05b63          	blez	a5,80000c76 <pop_off+0x50>
    panic("pop_off");
  c->noff -= 1;
    80000c44:	37fd                	addw	a5,a5,-1
    80000c46:	0007871b          	sext.w	a4,a5
    80000c4a:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000c4c:	eb09                	bnez	a4,80000c5e <pop_off+0x38>
    80000c4e:	5d7c                	lw	a5,124(a0)
    80000c50:	c799                	beqz	a5,80000c5e <pop_off+0x38>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c52:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000c56:	0027e793          	or	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000c5a:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000c5e:	60a2                	ld	ra,8(sp)
    80000c60:	6402                	ld	s0,0(sp)
    80000c62:	0141                	add	sp,sp,16
    80000c64:	8082                	ret
    panic("pop_off - interruptible");
    80000c66:	00007517          	auipc	a0,0x7
    80000c6a:	41250513          	add	a0,a0,1042 # 80008078 <digits+0x38>
    80000c6e:	00000097          	auipc	ra,0x0
    80000c72:	8ce080e7          	jalr	-1842(ra) # 8000053c <panic>
    panic("pop_off");
    80000c76:	00007517          	auipc	a0,0x7
    80000c7a:	41a50513          	add	a0,a0,1050 # 80008090 <digits+0x50>
    80000c7e:	00000097          	auipc	ra,0x0
    80000c82:	8be080e7          	jalr	-1858(ra) # 8000053c <panic>

0000000080000c86 <release>:
{
    80000c86:	1101                	add	sp,sp,-32
    80000c88:	ec06                	sd	ra,24(sp)
    80000c8a:	e822                	sd	s0,16(sp)
    80000c8c:	e426                	sd	s1,8(sp)
    80000c8e:	1000                	add	s0,sp,32
    80000c90:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000c92:	00000097          	auipc	ra,0x0
    80000c96:	ec6080e7          	jalr	-314(ra) # 80000b58 <holding>
    80000c9a:	c115                	beqz	a0,80000cbe <release+0x38>
  lk->cpu = 0;
    80000c9c:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000ca0:	0ff0000f          	fence
  __sync_lock_release(&lk->locked);
    80000ca4:	0f50000f          	fence	iorw,ow
    80000ca8:	0804a02f          	amoswap.w	zero,zero,(s1)
  pop_off();
    80000cac:	00000097          	auipc	ra,0x0
    80000cb0:	f7a080e7          	jalr	-134(ra) # 80000c26 <pop_off>
}
    80000cb4:	60e2                	ld	ra,24(sp)
    80000cb6:	6442                	ld	s0,16(sp)
    80000cb8:	64a2                	ld	s1,8(sp)
    80000cba:	6105                	add	sp,sp,32
    80000cbc:	8082                	ret
    panic("release");
    80000cbe:	00007517          	auipc	a0,0x7
    80000cc2:	3da50513          	add	a0,a0,986 # 80008098 <digits+0x58>
    80000cc6:	00000097          	auipc	ra,0x0
    80000cca:	876080e7          	jalr	-1930(ra) # 8000053c <panic>

0000000080000cce <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000cce:	1141                	add	sp,sp,-16
    80000cd0:	e422                	sd	s0,8(sp)
    80000cd2:	0800                	add	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000cd4:	ca19                	beqz	a2,80000cea <memset+0x1c>
    80000cd6:	87aa                	mv	a5,a0
    80000cd8:	1602                	sll	a2,a2,0x20
    80000cda:	9201                	srl	a2,a2,0x20
    80000cdc:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000ce0:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000ce4:	0785                	add	a5,a5,1
    80000ce6:	fee79de3          	bne	a5,a4,80000ce0 <memset+0x12>
  }
  return dst;
}
    80000cea:	6422                	ld	s0,8(sp)
    80000cec:	0141                	add	sp,sp,16
    80000cee:	8082                	ret

0000000080000cf0 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000cf0:	1141                	add	sp,sp,-16
    80000cf2:	e422                	sd	s0,8(sp)
    80000cf4:	0800                	add	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000cf6:	ca05                	beqz	a2,80000d26 <memcmp+0x36>
    80000cf8:	fff6069b          	addw	a3,a2,-1 # fff <_entry-0x7ffff001>
    80000cfc:	1682                	sll	a3,a3,0x20
    80000cfe:	9281                	srl	a3,a3,0x20
    80000d00:	0685                	add	a3,a3,1
    80000d02:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    80000d04:	00054783          	lbu	a5,0(a0)
    80000d08:	0005c703          	lbu	a4,0(a1)
    80000d0c:	00e79863          	bne	a5,a4,80000d1c <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    80000d10:	0505                	add	a0,a0,1
    80000d12:	0585                	add	a1,a1,1
  while(n-- > 0){
    80000d14:	fed518e3          	bne	a0,a3,80000d04 <memcmp+0x14>
  }

  return 0;
    80000d18:	4501                	li	a0,0
    80000d1a:	a019                	j	80000d20 <memcmp+0x30>
      return *s1 - *s2;
    80000d1c:	40e7853b          	subw	a0,a5,a4
}
    80000d20:	6422                	ld	s0,8(sp)
    80000d22:	0141                	add	sp,sp,16
    80000d24:	8082                	ret
  return 0;
    80000d26:	4501                	li	a0,0
    80000d28:	bfe5                	j	80000d20 <memcmp+0x30>

0000000080000d2a <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000d2a:	1141                	add	sp,sp,-16
    80000d2c:	e422                	sd	s0,8(sp)
    80000d2e:	0800                	add	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    80000d30:	c205                	beqz	a2,80000d50 <memmove+0x26>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    80000d32:	02a5e263          	bltu	a1,a0,80000d56 <memmove+0x2c>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000d36:	1602                	sll	a2,a2,0x20
    80000d38:	9201                	srl	a2,a2,0x20
    80000d3a:	00c587b3          	add	a5,a1,a2
{
    80000d3e:	872a                	mv	a4,a0
      *d++ = *s++;
    80000d40:	0585                	add	a1,a1,1
    80000d42:	0705                	add	a4,a4,1 # fffffffffffff001 <end+0xffffffff7ffdc071>
    80000d44:	fff5c683          	lbu	a3,-1(a1)
    80000d48:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    80000d4c:	fef59ae3          	bne	a1,a5,80000d40 <memmove+0x16>

  return dst;
}
    80000d50:	6422                	ld	s0,8(sp)
    80000d52:	0141                	add	sp,sp,16
    80000d54:	8082                	ret
  if(s < d && s + n > d){
    80000d56:	02061693          	sll	a3,a2,0x20
    80000d5a:	9281                	srl	a3,a3,0x20
    80000d5c:	00d58733          	add	a4,a1,a3
    80000d60:	fce57be3          	bgeu	a0,a4,80000d36 <memmove+0xc>
    d += n;
    80000d64:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    80000d66:	fff6079b          	addw	a5,a2,-1
    80000d6a:	1782                	sll	a5,a5,0x20
    80000d6c:	9381                	srl	a5,a5,0x20
    80000d6e:	fff7c793          	not	a5,a5
    80000d72:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000d74:	177d                	add	a4,a4,-1
    80000d76:	16fd                	add	a3,a3,-1
    80000d78:	00074603          	lbu	a2,0(a4)
    80000d7c:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    80000d80:	fee79ae3          	bne	a5,a4,80000d74 <memmove+0x4a>
    80000d84:	b7f1                	j	80000d50 <memmove+0x26>

0000000080000d86 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000d86:	1141                	add	sp,sp,-16
    80000d88:	e406                	sd	ra,8(sp)
    80000d8a:	e022                	sd	s0,0(sp)
    80000d8c:	0800                	add	s0,sp,16
  return memmove(dst, src, n);
    80000d8e:	00000097          	auipc	ra,0x0
    80000d92:	f9c080e7          	jalr	-100(ra) # 80000d2a <memmove>
}
    80000d96:	60a2                	ld	ra,8(sp)
    80000d98:	6402                	ld	s0,0(sp)
    80000d9a:	0141                	add	sp,sp,16
    80000d9c:	8082                	ret

0000000080000d9e <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000d9e:	1141                	add	sp,sp,-16
    80000da0:	e422                	sd	s0,8(sp)
    80000da2:	0800                	add	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000da4:	ce11                	beqz	a2,80000dc0 <strncmp+0x22>
    80000da6:	00054783          	lbu	a5,0(a0)
    80000daa:	cf89                	beqz	a5,80000dc4 <strncmp+0x26>
    80000dac:	0005c703          	lbu	a4,0(a1)
    80000db0:	00f71a63          	bne	a4,a5,80000dc4 <strncmp+0x26>
    n--, p++, q++;
    80000db4:	367d                	addw	a2,a2,-1
    80000db6:	0505                	add	a0,a0,1
    80000db8:	0585                	add	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000dba:	f675                	bnez	a2,80000da6 <strncmp+0x8>
  if(n == 0)
    return 0;
    80000dbc:	4501                	li	a0,0
    80000dbe:	a809                	j	80000dd0 <strncmp+0x32>
    80000dc0:	4501                	li	a0,0
    80000dc2:	a039                	j	80000dd0 <strncmp+0x32>
  if(n == 0)
    80000dc4:	ca09                	beqz	a2,80000dd6 <strncmp+0x38>
  return (uchar)*p - (uchar)*q;
    80000dc6:	00054503          	lbu	a0,0(a0)
    80000dca:	0005c783          	lbu	a5,0(a1)
    80000dce:	9d1d                	subw	a0,a0,a5
}
    80000dd0:	6422                	ld	s0,8(sp)
    80000dd2:	0141                	add	sp,sp,16
    80000dd4:	8082                	ret
    return 0;
    80000dd6:	4501                	li	a0,0
    80000dd8:	bfe5                	j	80000dd0 <strncmp+0x32>

0000000080000dda <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000dda:	1141                	add	sp,sp,-16
    80000ddc:	e422                	sd	s0,8(sp)
    80000dde:	0800                	add	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000de0:	87aa                	mv	a5,a0
    80000de2:	86b2                	mv	a3,a2
    80000de4:	367d                	addw	a2,a2,-1
    80000de6:	00d05963          	blez	a3,80000df8 <strncpy+0x1e>
    80000dea:	0785                	add	a5,a5,1
    80000dec:	0005c703          	lbu	a4,0(a1)
    80000df0:	fee78fa3          	sb	a4,-1(a5)
    80000df4:	0585                	add	a1,a1,1
    80000df6:	f775                	bnez	a4,80000de2 <strncpy+0x8>
    ;
  while(n-- > 0)
    80000df8:	873e                	mv	a4,a5
    80000dfa:	9fb5                	addw	a5,a5,a3
    80000dfc:	37fd                	addw	a5,a5,-1
    80000dfe:	00c05963          	blez	a2,80000e10 <strncpy+0x36>
    *s++ = 0;
    80000e02:	0705                	add	a4,a4,1
    80000e04:	fe070fa3          	sb	zero,-1(a4)
  while(n-- > 0)
    80000e08:	40e786bb          	subw	a3,a5,a4
    80000e0c:	fed04be3          	bgtz	a3,80000e02 <strncpy+0x28>
  return os;
}
    80000e10:	6422                	ld	s0,8(sp)
    80000e12:	0141                	add	sp,sp,16
    80000e14:	8082                	ret

0000000080000e16 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80000e16:	1141                	add	sp,sp,-16
    80000e18:	e422                	sd	s0,8(sp)
    80000e1a:	0800                	add	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000e1c:	02c05363          	blez	a2,80000e42 <safestrcpy+0x2c>
    80000e20:	fff6069b          	addw	a3,a2,-1
    80000e24:	1682                	sll	a3,a3,0x20
    80000e26:	9281                	srl	a3,a3,0x20
    80000e28:	96ae                	add	a3,a3,a1
    80000e2a:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    80000e2c:	00d58963          	beq	a1,a3,80000e3e <safestrcpy+0x28>
    80000e30:	0585                	add	a1,a1,1
    80000e32:	0785                	add	a5,a5,1
    80000e34:	fff5c703          	lbu	a4,-1(a1)
    80000e38:	fee78fa3          	sb	a4,-1(a5)
    80000e3c:	fb65                	bnez	a4,80000e2c <safestrcpy+0x16>
    ;
  *s = 0;
    80000e3e:	00078023          	sb	zero,0(a5)
  return os;
}
    80000e42:	6422                	ld	s0,8(sp)
    80000e44:	0141                	add	sp,sp,16
    80000e46:	8082                	ret

0000000080000e48 <strlen>:

int
strlen(const char *s)
{
    80000e48:	1141                	add	sp,sp,-16
    80000e4a:	e422                	sd	s0,8(sp)
    80000e4c:	0800                	add	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    80000e4e:	00054783          	lbu	a5,0(a0)
    80000e52:	cf91                	beqz	a5,80000e6e <strlen+0x26>
    80000e54:	0505                	add	a0,a0,1
    80000e56:	87aa                	mv	a5,a0
    80000e58:	86be                	mv	a3,a5
    80000e5a:	0785                	add	a5,a5,1
    80000e5c:	fff7c703          	lbu	a4,-1(a5)
    80000e60:	ff65                	bnez	a4,80000e58 <strlen+0x10>
    80000e62:	40a6853b          	subw	a0,a3,a0
    80000e66:	2505                	addw	a0,a0,1
    ;
  return n;
}
    80000e68:	6422                	ld	s0,8(sp)
    80000e6a:	0141                	add	sp,sp,16
    80000e6c:	8082                	ret
  for(n = 0; s[n]; n++)
    80000e6e:	4501                	li	a0,0
    80000e70:	bfe5                	j	80000e68 <strlen+0x20>

0000000080000e72 <main>:
volatile static int started = 0;
// int counter=0; // PRIET 
// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000e72:	1141                	add	sp,sp,-16
    80000e74:	e406                	sd	ra,8(sp)
    80000e76:	e022                	sd	s0,0(sp)
    80000e78:	0800                	add	s0,sp,16
    // PRIET 
    counter=0;
    80000e7a:	00008797          	auipc	a5,0x8
    80000e7e:	a807ad23          	sw	zero,-1382(a5) # 80008914 <counter>
  if(cpuid() == 0){
    80000e82:	00001097          	auipc	ra,0x1
    80000e86:	b00080e7          	jalr	-1280(ra) # 80001982 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    80000e8a:	00008717          	auipc	a4,0x8
    80000e8e:	a6e70713          	add	a4,a4,-1426 # 800088f8 <started>
  if(cpuid() == 0){
    80000e92:	c139                	beqz	a0,80000ed8 <main+0x66>
    while(started == 0)
    80000e94:	431c                	lw	a5,0(a4)
    80000e96:	2781                	sext.w	a5,a5
    80000e98:	dff5                	beqz	a5,80000e94 <main+0x22>
      ;
    __sync_synchronize();
    80000e9a:	0ff0000f          	fence
    printf("hart %d starting\n", cpuid());
    80000e9e:	00001097          	auipc	ra,0x1
    80000ea2:	ae4080e7          	jalr	-1308(ra) # 80001982 <cpuid>
    80000ea6:	85aa                	mv	a1,a0
    80000ea8:	00007517          	auipc	a0,0x7
    80000eac:	21050513          	add	a0,a0,528 # 800080b8 <digits+0x78>
    80000eb0:	fffff097          	auipc	ra,0xfffff
    80000eb4:	6d6080e7          	jalr	1750(ra) # 80000586 <printf>
    kvminithart();    // turn on paging
    80000eb8:	00000097          	auipc	ra,0x0
    80000ebc:	0d8080e7          	jalr	216(ra) # 80000f90 <kvminithart>
    trapinithart();   // install kernel trap vector
    80000ec0:	00002097          	auipc	ra,0x2
    80000ec4:	a46080e7          	jalr	-1466(ra) # 80002906 <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000ec8:	00005097          	auipc	ra,0x5
    80000ecc:	1a8080e7          	jalr	424(ra) # 80006070 <plicinithart>
  }

  scheduler();        
    80000ed0:	00001097          	auipc	ra,0x1
    80000ed4:	048080e7          	jalr	72(ra) # 80001f18 <scheduler>
    consoleinit();
    80000ed8:	fffff097          	auipc	ra,0xfffff
    80000edc:	574080e7          	jalr	1396(ra) # 8000044c <consoleinit>
    printfinit();
    80000ee0:	00000097          	auipc	ra,0x0
    80000ee4:	886080e7          	jalr	-1914(ra) # 80000766 <printfinit>
    printf("\n");
    80000ee8:	00007517          	auipc	a0,0x7
    80000eec:	1e050513          	add	a0,a0,480 # 800080c8 <digits+0x88>
    80000ef0:	fffff097          	auipc	ra,0xfffff
    80000ef4:	696080e7          	jalr	1686(ra) # 80000586 <printf>
    printf("xv6 kernel is booting\n");
    80000ef8:	00007517          	auipc	a0,0x7
    80000efc:	1a850513          	add	a0,a0,424 # 800080a0 <digits+0x60>
    80000f00:	fffff097          	auipc	ra,0xfffff
    80000f04:	686080e7          	jalr	1670(ra) # 80000586 <printf>
    printf("\n");
    80000f08:	00007517          	auipc	a0,0x7
    80000f0c:	1c050513          	add	a0,a0,448 # 800080c8 <digits+0x88>
    80000f10:	fffff097          	auipc	ra,0xfffff
    80000f14:	676080e7          	jalr	1654(ra) # 80000586 <printf>
    kinit();         // physical page allocator
    80000f18:	00000097          	auipc	ra,0x0
    80000f1c:	b8e080e7          	jalr	-1138(ra) # 80000aa6 <kinit>
    kvminit();       // create kernel page table
    80000f20:	00000097          	auipc	ra,0x0
    80000f24:	326080e7          	jalr	806(ra) # 80001246 <kvminit>
    kvminithart();   // turn on paging
    80000f28:	00000097          	auipc	ra,0x0
    80000f2c:	068080e7          	jalr	104(ra) # 80000f90 <kvminithart>
    procinit();      // process table
    80000f30:	00001097          	auipc	ra,0x1
    80000f34:	99e080e7          	jalr	-1634(ra) # 800018ce <procinit>
    trapinit();      // trap vectors
    80000f38:	00002097          	auipc	ra,0x2
    80000f3c:	9a6080e7          	jalr	-1626(ra) # 800028de <trapinit>
    trapinithart();  // install kernel trap vector
    80000f40:	00002097          	auipc	ra,0x2
    80000f44:	9c6080e7          	jalr	-1594(ra) # 80002906 <trapinithart>
    plicinit();      // set up interrupt controller
    80000f48:	00005097          	auipc	ra,0x5
    80000f4c:	112080e7          	jalr	274(ra) # 8000605a <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000f50:	00005097          	auipc	ra,0x5
    80000f54:	120080e7          	jalr	288(ra) # 80006070 <plicinithart>
    binit();         // buffer cache
    80000f58:	00002097          	auipc	ra,0x2
    80000f5c:	314080e7          	jalr	788(ra) # 8000326c <binit>
    iinit();         // inode table
    80000f60:	00003097          	auipc	ra,0x3
    80000f64:	9b2080e7          	jalr	-1614(ra) # 80003912 <iinit>
    fileinit();      // file table
    80000f68:	00004097          	auipc	ra,0x4
    80000f6c:	928080e7          	jalr	-1752(ra) # 80004890 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000f70:	00005097          	auipc	ra,0x5
    80000f74:	208080e7          	jalr	520(ra) # 80006178 <virtio_disk_init>
    userinit();      // first user process
    80000f78:	00001097          	auipc	ra,0x1
    80000f7c:	d82080e7          	jalr	-638(ra) # 80001cfa <userinit>
    __sync_synchronize();
    80000f80:	0ff0000f          	fence
    started = 1;
    80000f84:	4785                	li	a5,1
    80000f86:	00008717          	auipc	a4,0x8
    80000f8a:	96f72923          	sw	a5,-1678(a4) # 800088f8 <started>
    80000f8e:	b789                	j	80000ed0 <main+0x5e>

0000000080000f90 <kvminithart>:

// Switch h/w page table register to the kernel's page table,
// and enable paging.
void
kvminithart()
{
    80000f90:	1141                	add	sp,sp,-16
    80000f92:	e422                	sd	s0,8(sp)
    80000f94:	0800                	add	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    80000f96:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000f9a:	00008797          	auipc	a5,0x8
    80000f9e:	9667b783          	ld	a5,-1690(a5) # 80008900 <kernel_pagetable>
    80000fa2:	83b1                	srl	a5,a5,0xc
    80000fa4:	577d                	li	a4,-1
    80000fa6:	177e                	sll	a4,a4,0x3f
    80000fa8:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    80000faa:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    80000fae:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000fb2:	6422                	ld	s0,8(sp)
    80000fb4:	0141                	add	sp,sp,16
    80000fb6:	8082                	ret

0000000080000fb8 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000fb8:	7139                	add	sp,sp,-64
    80000fba:	fc06                	sd	ra,56(sp)
    80000fbc:	f822                	sd	s0,48(sp)
    80000fbe:	f426                	sd	s1,40(sp)
    80000fc0:	f04a                	sd	s2,32(sp)
    80000fc2:	ec4e                	sd	s3,24(sp)
    80000fc4:	e852                	sd	s4,16(sp)
    80000fc6:	e456                	sd	s5,8(sp)
    80000fc8:	e05a                	sd	s6,0(sp)
    80000fca:	0080                	add	s0,sp,64
    80000fcc:	84aa                	mv	s1,a0
    80000fce:	89ae                	mv	s3,a1
    80000fd0:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    80000fd2:	57fd                	li	a5,-1
    80000fd4:	83e9                	srl	a5,a5,0x1a
    80000fd6:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    80000fd8:	4b31                	li	s6,12
  if(va >= MAXVA)
    80000fda:	04b7f263          	bgeu	a5,a1,8000101e <walk+0x66>
    panic("walk");
    80000fde:	00007517          	auipc	a0,0x7
    80000fe2:	0f250513          	add	a0,a0,242 # 800080d0 <digits+0x90>
    80000fe6:	fffff097          	auipc	ra,0xfffff
    80000fea:	556080e7          	jalr	1366(ra) # 8000053c <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    80000fee:	060a8663          	beqz	s5,8000105a <walk+0xa2>
    80000ff2:	00000097          	auipc	ra,0x0
    80000ff6:	af0080e7          	jalr	-1296(ra) # 80000ae2 <kalloc>
    80000ffa:	84aa                	mv	s1,a0
    80000ffc:	c529                	beqz	a0,80001046 <walk+0x8e>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80000ffe:	6605                	lui	a2,0x1
    80001000:	4581                	li	a1,0
    80001002:	00000097          	auipc	ra,0x0
    80001006:	ccc080e7          	jalr	-820(ra) # 80000cce <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    8000100a:	00c4d793          	srl	a5,s1,0xc
    8000100e:	07aa                	sll	a5,a5,0xa
    80001010:	0017e793          	or	a5,a5,1
    80001014:	00f93023          	sd	a5,0(s2)
  for(int level = 2; level > 0; level--) {
    80001018:	3a5d                	addw	s4,s4,-9 # ffffffffffffeff7 <end+0xffffffff7ffdc067>
    8000101a:	036a0063          	beq	s4,s6,8000103a <walk+0x82>
    pte_t *pte = &pagetable[PX(level, va)];
    8000101e:	0149d933          	srl	s2,s3,s4
    80001022:	1ff97913          	and	s2,s2,511
    80001026:	090e                	sll	s2,s2,0x3
    80001028:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    8000102a:	00093483          	ld	s1,0(s2)
    8000102e:	0014f793          	and	a5,s1,1
    80001032:	dfd5                	beqz	a5,80000fee <walk+0x36>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80001034:	80a9                	srl	s1,s1,0xa
    80001036:	04b2                	sll	s1,s1,0xc
    80001038:	b7c5                	j	80001018 <walk+0x60>
    }
  }
  return &pagetable[PX(0, va)];
    8000103a:	00c9d513          	srl	a0,s3,0xc
    8000103e:	1ff57513          	and	a0,a0,511
    80001042:	050e                	sll	a0,a0,0x3
    80001044:	9526                	add	a0,a0,s1
}
    80001046:	70e2                	ld	ra,56(sp)
    80001048:	7442                	ld	s0,48(sp)
    8000104a:	74a2                	ld	s1,40(sp)
    8000104c:	7902                	ld	s2,32(sp)
    8000104e:	69e2                	ld	s3,24(sp)
    80001050:	6a42                	ld	s4,16(sp)
    80001052:	6aa2                	ld	s5,8(sp)
    80001054:	6b02                	ld	s6,0(sp)
    80001056:	6121                	add	sp,sp,64
    80001058:	8082                	ret
        return 0;
    8000105a:	4501                	li	a0,0
    8000105c:	b7ed                	j	80001046 <walk+0x8e>

000000008000105e <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    8000105e:	57fd                	li	a5,-1
    80001060:	83e9                	srl	a5,a5,0x1a
    80001062:	00b7f463          	bgeu	a5,a1,8000106a <walkaddr+0xc>
    return 0;
    80001066:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80001068:	8082                	ret
{
    8000106a:	1141                	add	sp,sp,-16
    8000106c:	e406                	sd	ra,8(sp)
    8000106e:	e022                	sd	s0,0(sp)
    80001070:	0800                	add	s0,sp,16
  pte = walk(pagetable, va, 0);
    80001072:	4601                	li	a2,0
    80001074:	00000097          	auipc	ra,0x0
    80001078:	f44080e7          	jalr	-188(ra) # 80000fb8 <walk>
  if(pte == 0)
    8000107c:	c105                	beqz	a0,8000109c <walkaddr+0x3e>
  if((*pte & PTE_V) == 0)
    8000107e:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    80001080:	0117f693          	and	a3,a5,17
    80001084:	4745                	li	a4,17
    return 0;
    80001086:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    80001088:	00e68663          	beq	a3,a4,80001094 <walkaddr+0x36>
}
    8000108c:	60a2                	ld	ra,8(sp)
    8000108e:	6402                	ld	s0,0(sp)
    80001090:	0141                	add	sp,sp,16
    80001092:	8082                	ret
  pa = PTE2PA(*pte);
    80001094:	83a9                	srl	a5,a5,0xa
    80001096:	00c79513          	sll	a0,a5,0xc
  return pa;
    8000109a:	bfcd                	j	8000108c <walkaddr+0x2e>
    return 0;
    8000109c:	4501                	li	a0,0
    8000109e:	b7fd                	j	8000108c <walkaddr+0x2e>

00000000800010a0 <mappages>:
// physical addresses starting at pa. va and size might not
// be page-aligned. Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    800010a0:	715d                	add	sp,sp,-80
    800010a2:	e486                	sd	ra,72(sp)
    800010a4:	e0a2                	sd	s0,64(sp)
    800010a6:	fc26                	sd	s1,56(sp)
    800010a8:	f84a                	sd	s2,48(sp)
    800010aa:	f44e                	sd	s3,40(sp)
    800010ac:	f052                	sd	s4,32(sp)
    800010ae:	ec56                	sd	s5,24(sp)
    800010b0:	e85a                	sd	s6,16(sp)
    800010b2:	e45e                	sd	s7,8(sp)
    800010b4:	0880                	add	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if(size == 0)
    800010b6:	c639                	beqz	a2,80001104 <mappages+0x64>
    800010b8:	8aaa                	mv	s5,a0
    800010ba:	8b3a                	mv	s6,a4
    panic("mappages: size");
  
  a = PGROUNDDOWN(va);
    800010bc:	777d                	lui	a4,0xfffff
    800010be:	00e5f7b3          	and	a5,a1,a4
  last = PGROUNDDOWN(va + size - 1);
    800010c2:	fff58993          	add	s3,a1,-1
    800010c6:	99b2                	add	s3,s3,a2
    800010c8:	00e9f9b3          	and	s3,s3,a4
  a = PGROUNDDOWN(va);
    800010cc:	893e                	mv	s2,a5
    800010ce:	40f68a33          	sub	s4,a3,a5
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    800010d2:	6b85                	lui	s7,0x1
    800010d4:	012a04b3          	add	s1,s4,s2
    if((pte = walk(pagetable, a, 1)) == 0)
    800010d8:	4605                	li	a2,1
    800010da:	85ca                	mv	a1,s2
    800010dc:	8556                	mv	a0,s5
    800010de:	00000097          	auipc	ra,0x0
    800010e2:	eda080e7          	jalr	-294(ra) # 80000fb8 <walk>
    800010e6:	cd1d                	beqz	a0,80001124 <mappages+0x84>
    if(*pte & PTE_V)
    800010e8:	611c                	ld	a5,0(a0)
    800010ea:	8b85                	and	a5,a5,1
    800010ec:	e785                	bnez	a5,80001114 <mappages+0x74>
    *pte = PA2PTE(pa) | perm | PTE_V;
    800010ee:	80b1                	srl	s1,s1,0xc
    800010f0:	04aa                	sll	s1,s1,0xa
    800010f2:	0164e4b3          	or	s1,s1,s6
    800010f6:	0014e493          	or	s1,s1,1
    800010fa:	e104                	sd	s1,0(a0)
    if(a == last)
    800010fc:	05390063          	beq	s2,s3,8000113c <mappages+0x9c>
    a += PGSIZE;
    80001100:	995e                	add	s2,s2,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    80001102:	bfc9                	j	800010d4 <mappages+0x34>
    panic("mappages: size");
    80001104:	00007517          	auipc	a0,0x7
    80001108:	fd450513          	add	a0,a0,-44 # 800080d8 <digits+0x98>
    8000110c:	fffff097          	auipc	ra,0xfffff
    80001110:	430080e7          	jalr	1072(ra) # 8000053c <panic>
      panic("mappages: remap");
    80001114:	00007517          	auipc	a0,0x7
    80001118:	fd450513          	add	a0,a0,-44 # 800080e8 <digits+0xa8>
    8000111c:	fffff097          	auipc	ra,0xfffff
    80001120:	420080e7          	jalr	1056(ra) # 8000053c <panic>
      return -1;
    80001124:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80001126:	60a6                	ld	ra,72(sp)
    80001128:	6406                	ld	s0,64(sp)
    8000112a:	74e2                	ld	s1,56(sp)
    8000112c:	7942                	ld	s2,48(sp)
    8000112e:	79a2                	ld	s3,40(sp)
    80001130:	7a02                	ld	s4,32(sp)
    80001132:	6ae2                	ld	s5,24(sp)
    80001134:	6b42                	ld	s6,16(sp)
    80001136:	6ba2                	ld	s7,8(sp)
    80001138:	6161                	add	sp,sp,80
    8000113a:	8082                	ret
  return 0;
    8000113c:	4501                	li	a0,0
    8000113e:	b7e5                	j	80001126 <mappages+0x86>

0000000080001140 <kvmmap>:
{
    80001140:	1141                	add	sp,sp,-16
    80001142:	e406                	sd	ra,8(sp)
    80001144:	e022                	sd	s0,0(sp)
    80001146:	0800                	add	s0,sp,16
    80001148:	87b6                	mv	a5,a3
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    8000114a:	86b2                	mv	a3,a2
    8000114c:	863e                	mv	a2,a5
    8000114e:	00000097          	auipc	ra,0x0
    80001152:	f52080e7          	jalr	-174(ra) # 800010a0 <mappages>
    80001156:	e509                	bnez	a0,80001160 <kvmmap+0x20>
}
    80001158:	60a2                	ld	ra,8(sp)
    8000115a:	6402                	ld	s0,0(sp)
    8000115c:	0141                	add	sp,sp,16
    8000115e:	8082                	ret
    panic("kvmmap");
    80001160:	00007517          	auipc	a0,0x7
    80001164:	f9850513          	add	a0,a0,-104 # 800080f8 <digits+0xb8>
    80001168:	fffff097          	auipc	ra,0xfffff
    8000116c:	3d4080e7          	jalr	980(ra) # 8000053c <panic>

0000000080001170 <kvmmake>:
{
    80001170:	1101                	add	sp,sp,-32
    80001172:	ec06                	sd	ra,24(sp)
    80001174:	e822                	sd	s0,16(sp)
    80001176:	e426                	sd	s1,8(sp)
    80001178:	e04a                	sd	s2,0(sp)
    8000117a:	1000                	add	s0,sp,32
  kpgtbl = (pagetable_t) kalloc();
    8000117c:	00000097          	auipc	ra,0x0
    80001180:	966080e7          	jalr	-1690(ra) # 80000ae2 <kalloc>
    80001184:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    80001186:	6605                	lui	a2,0x1
    80001188:	4581                	li	a1,0
    8000118a:	00000097          	auipc	ra,0x0
    8000118e:	b44080e7          	jalr	-1212(ra) # 80000cce <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    80001192:	4719                	li	a4,6
    80001194:	6685                	lui	a3,0x1
    80001196:	10000637          	lui	a2,0x10000
    8000119a:	100005b7          	lui	a1,0x10000
    8000119e:	8526                	mv	a0,s1
    800011a0:	00000097          	auipc	ra,0x0
    800011a4:	fa0080e7          	jalr	-96(ra) # 80001140 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    800011a8:	4719                	li	a4,6
    800011aa:	6685                	lui	a3,0x1
    800011ac:	10001637          	lui	a2,0x10001
    800011b0:	100015b7          	lui	a1,0x10001
    800011b4:	8526                	mv	a0,s1
    800011b6:	00000097          	auipc	ra,0x0
    800011ba:	f8a080e7          	jalr	-118(ra) # 80001140 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x400000, PTE_R | PTE_W);
    800011be:	4719                	li	a4,6
    800011c0:	004006b7          	lui	a3,0x400
    800011c4:	0c000637          	lui	a2,0xc000
    800011c8:	0c0005b7          	lui	a1,0xc000
    800011cc:	8526                	mv	a0,s1
    800011ce:	00000097          	auipc	ra,0x0
    800011d2:	f72080e7          	jalr	-142(ra) # 80001140 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    800011d6:	00007917          	auipc	s2,0x7
    800011da:	e2a90913          	add	s2,s2,-470 # 80008000 <etext>
    800011de:	4729                	li	a4,10
    800011e0:	80007697          	auipc	a3,0x80007
    800011e4:	e2068693          	add	a3,a3,-480 # 8000 <_entry-0x7fff8000>
    800011e8:	4605                	li	a2,1
    800011ea:	067e                	sll	a2,a2,0x1f
    800011ec:	85b2                	mv	a1,a2
    800011ee:	8526                	mv	a0,s1
    800011f0:	00000097          	auipc	ra,0x0
    800011f4:	f50080e7          	jalr	-176(ra) # 80001140 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    800011f8:	4719                	li	a4,6
    800011fa:	46c5                	li	a3,17
    800011fc:	06ee                	sll	a3,a3,0x1b
    800011fe:	412686b3          	sub	a3,a3,s2
    80001202:	864a                	mv	a2,s2
    80001204:	85ca                	mv	a1,s2
    80001206:	8526                	mv	a0,s1
    80001208:	00000097          	auipc	ra,0x0
    8000120c:	f38080e7          	jalr	-200(ra) # 80001140 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    80001210:	4729                	li	a4,10
    80001212:	6685                	lui	a3,0x1
    80001214:	00006617          	auipc	a2,0x6
    80001218:	dec60613          	add	a2,a2,-532 # 80007000 <_trampoline>
    8000121c:	040005b7          	lui	a1,0x4000
    80001220:	15fd                	add	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001222:	05b2                	sll	a1,a1,0xc
    80001224:	8526                	mv	a0,s1
    80001226:	00000097          	auipc	ra,0x0
    8000122a:	f1a080e7          	jalr	-230(ra) # 80001140 <kvmmap>
  proc_mapstacks(kpgtbl);
    8000122e:	8526                	mv	a0,s1
    80001230:	00000097          	auipc	ra,0x0
    80001234:	608080e7          	jalr	1544(ra) # 80001838 <proc_mapstacks>
}
    80001238:	8526                	mv	a0,s1
    8000123a:	60e2                	ld	ra,24(sp)
    8000123c:	6442                	ld	s0,16(sp)
    8000123e:	64a2                	ld	s1,8(sp)
    80001240:	6902                	ld	s2,0(sp)
    80001242:	6105                	add	sp,sp,32
    80001244:	8082                	ret

0000000080001246 <kvminit>:
{
    80001246:	1141                	add	sp,sp,-16
    80001248:	e406                	sd	ra,8(sp)
    8000124a:	e022                	sd	s0,0(sp)
    8000124c:	0800                	add	s0,sp,16
  kernel_pagetable = kvmmake();
    8000124e:	00000097          	auipc	ra,0x0
    80001252:	f22080e7          	jalr	-222(ra) # 80001170 <kvmmake>
    80001256:	00007797          	auipc	a5,0x7
    8000125a:	6aa7b523          	sd	a0,1706(a5) # 80008900 <kernel_pagetable>
}
    8000125e:	60a2                	ld	ra,8(sp)
    80001260:	6402                	ld	s0,0(sp)
    80001262:	0141                	add	sp,sp,16
    80001264:	8082                	ret

0000000080001266 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. The mappings must exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    80001266:	715d                	add	sp,sp,-80
    80001268:	e486                	sd	ra,72(sp)
    8000126a:	e0a2                	sd	s0,64(sp)
    8000126c:	fc26                	sd	s1,56(sp)
    8000126e:	f84a                	sd	s2,48(sp)
    80001270:	f44e                	sd	s3,40(sp)
    80001272:	f052                	sd	s4,32(sp)
    80001274:	ec56                	sd	s5,24(sp)
    80001276:	e85a                	sd	s6,16(sp)
    80001278:	e45e                	sd	s7,8(sp)
    8000127a:	0880                	add	s0,sp,80
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    8000127c:	03459793          	sll	a5,a1,0x34
    80001280:	e795                	bnez	a5,800012ac <uvmunmap+0x46>
    80001282:	8a2a                	mv	s4,a0
    80001284:	892e                	mv	s2,a1
    80001286:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001288:	0632                	sll	a2,a2,0xc
    8000128a:	00b609b3          	add	s3,a2,a1
    if((pte = walk(pagetable, a, 0)) == 0)
      panic("uvmunmap: walk");
    if((*pte & PTE_V) == 0)
      panic("uvmunmap: not mapped");
    if(PTE_FLAGS(*pte) == PTE_V)
    8000128e:	4b85                	li	s7,1
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001290:	6b05                	lui	s6,0x1
    80001292:	0735e263          	bltu	a1,s3,800012f6 <uvmunmap+0x90>
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
  }
}
    80001296:	60a6                	ld	ra,72(sp)
    80001298:	6406                	ld	s0,64(sp)
    8000129a:	74e2                	ld	s1,56(sp)
    8000129c:	7942                	ld	s2,48(sp)
    8000129e:	79a2                	ld	s3,40(sp)
    800012a0:	7a02                	ld	s4,32(sp)
    800012a2:	6ae2                	ld	s5,24(sp)
    800012a4:	6b42                	ld	s6,16(sp)
    800012a6:	6ba2                	ld	s7,8(sp)
    800012a8:	6161                	add	sp,sp,80
    800012aa:	8082                	ret
    panic("uvmunmap: not aligned");
    800012ac:	00007517          	auipc	a0,0x7
    800012b0:	e5450513          	add	a0,a0,-428 # 80008100 <digits+0xc0>
    800012b4:	fffff097          	auipc	ra,0xfffff
    800012b8:	288080e7          	jalr	648(ra) # 8000053c <panic>
      panic("uvmunmap: walk");
    800012bc:	00007517          	auipc	a0,0x7
    800012c0:	e5c50513          	add	a0,a0,-420 # 80008118 <digits+0xd8>
    800012c4:	fffff097          	auipc	ra,0xfffff
    800012c8:	278080e7          	jalr	632(ra) # 8000053c <panic>
      panic("uvmunmap: not mapped");
    800012cc:	00007517          	auipc	a0,0x7
    800012d0:	e5c50513          	add	a0,a0,-420 # 80008128 <digits+0xe8>
    800012d4:	fffff097          	auipc	ra,0xfffff
    800012d8:	268080e7          	jalr	616(ra) # 8000053c <panic>
      panic("uvmunmap: not a leaf");
    800012dc:	00007517          	auipc	a0,0x7
    800012e0:	e6450513          	add	a0,a0,-412 # 80008140 <digits+0x100>
    800012e4:	fffff097          	auipc	ra,0xfffff
    800012e8:	258080e7          	jalr	600(ra) # 8000053c <panic>
    *pte = 0;
    800012ec:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800012f0:	995a                	add	s2,s2,s6
    800012f2:	fb3972e3          	bgeu	s2,s3,80001296 <uvmunmap+0x30>
    if((pte = walk(pagetable, a, 0)) == 0)
    800012f6:	4601                	li	a2,0
    800012f8:	85ca                	mv	a1,s2
    800012fa:	8552                	mv	a0,s4
    800012fc:	00000097          	auipc	ra,0x0
    80001300:	cbc080e7          	jalr	-836(ra) # 80000fb8 <walk>
    80001304:	84aa                	mv	s1,a0
    80001306:	d95d                	beqz	a0,800012bc <uvmunmap+0x56>
    if((*pte & PTE_V) == 0)
    80001308:	6108                	ld	a0,0(a0)
    8000130a:	00157793          	and	a5,a0,1
    8000130e:	dfdd                	beqz	a5,800012cc <uvmunmap+0x66>
    if(PTE_FLAGS(*pte) == PTE_V)
    80001310:	3ff57793          	and	a5,a0,1023
    80001314:	fd7784e3          	beq	a5,s7,800012dc <uvmunmap+0x76>
    if(do_free){
    80001318:	fc0a8ae3          	beqz	s5,800012ec <uvmunmap+0x86>
      uint64 pa = PTE2PA(*pte);
    8000131c:	8129                	srl	a0,a0,0xa
      kfree((void*)pa);
    8000131e:	0532                	sll	a0,a0,0xc
    80001320:	fffff097          	auipc	ra,0xfffff
    80001324:	6c4080e7          	jalr	1732(ra) # 800009e4 <kfree>
    80001328:	b7d1                	j	800012ec <uvmunmap+0x86>

000000008000132a <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    8000132a:	1101                	add	sp,sp,-32
    8000132c:	ec06                	sd	ra,24(sp)
    8000132e:	e822                	sd	s0,16(sp)
    80001330:	e426                	sd	s1,8(sp)
    80001332:	1000                	add	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    80001334:	fffff097          	auipc	ra,0xfffff
    80001338:	7ae080e7          	jalr	1966(ra) # 80000ae2 <kalloc>
    8000133c:	84aa                	mv	s1,a0
  if(pagetable == 0)
    8000133e:	c519                	beqz	a0,8000134c <uvmcreate+0x22>
    return 0;
  memset(pagetable, 0, PGSIZE);
    80001340:	6605                	lui	a2,0x1
    80001342:	4581                	li	a1,0
    80001344:	00000097          	auipc	ra,0x0
    80001348:	98a080e7          	jalr	-1654(ra) # 80000cce <memset>
  return pagetable;
}
    8000134c:	8526                	mv	a0,s1
    8000134e:	60e2                	ld	ra,24(sp)
    80001350:	6442                	ld	s0,16(sp)
    80001352:	64a2                	ld	s1,8(sp)
    80001354:	6105                	add	sp,sp,32
    80001356:	8082                	ret

0000000080001358 <uvmfirst>:
// Load the user initcode into address 0 of pagetable,
// for the very first process.
// sz must be less than a page.
void
uvmfirst(pagetable_t pagetable, uchar *src, uint sz)
{
    80001358:	7179                	add	sp,sp,-48
    8000135a:	f406                	sd	ra,40(sp)
    8000135c:	f022                	sd	s0,32(sp)
    8000135e:	ec26                	sd	s1,24(sp)
    80001360:	e84a                	sd	s2,16(sp)
    80001362:	e44e                	sd	s3,8(sp)
    80001364:	e052                	sd	s4,0(sp)
    80001366:	1800                	add	s0,sp,48
  char *mem;

  if(sz >= PGSIZE)
    80001368:	6785                	lui	a5,0x1
    8000136a:	04f67863          	bgeu	a2,a5,800013ba <uvmfirst+0x62>
    8000136e:	8a2a                	mv	s4,a0
    80001370:	89ae                	mv	s3,a1
    80001372:	84b2                	mv	s1,a2
    panic("uvmfirst: more than a page");
  mem = kalloc();
    80001374:	fffff097          	auipc	ra,0xfffff
    80001378:	76e080e7          	jalr	1902(ra) # 80000ae2 <kalloc>
    8000137c:	892a                	mv	s2,a0
  memset(mem, 0, PGSIZE);
    8000137e:	6605                	lui	a2,0x1
    80001380:	4581                	li	a1,0
    80001382:	00000097          	auipc	ra,0x0
    80001386:	94c080e7          	jalr	-1716(ra) # 80000cce <memset>
  mappages(pagetable, 0, PGSIZE, (uint64)mem, PTE_W|PTE_R|PTE_X|PTE_U);
    8000138a:	4779                	li	a4,30
    8000138c:	86ca                	mv	a3,s2
    8000138e:	6605                	lui	a2,0x1
    80001390:	4581                	li	a1,0
    80001392:	8552                	mv	a0,s4
    80001394:	00000097          	auipc	ra,0x0
    80001398:	d0c080e7          	jalr	-756(ra) # 800010a0 <mappages>
  memmove(mem, src, sz);
    8000139c:	8626                	mv	a2,s1
    8000139e:	85ce                	mv	a1,s3
    800013a0:	854a                	mv	a0,s2
    800013a2:	00000097          	auipc	ra,0x0
    800013a6:	988080e7          	jalr	-1656(ra) # 80000d2a <memmove>
}
    800013aa:	70a2                	ld	ra,40(sp)
    800013ac:	7402                	ld	s0,32(sp)
    800013ae:	64e2                	ld	s1,24(sp)
    800013b0:	6942                	ld	s2,16(sp)
    800013b2:	69a2                	ld	s3,8(sp)
    800013b4:	6a02                	ld	s4,0(sp)
    800013b6:	6145                	add	sp,sp,48
    800013b8:	8082                	ret
    panic("uvmfirst: more than a page");
    800013ba:	00007517          	auipc	a0,0x7
    800013be:	d9e50513          	add	a0,a0,-610 # 80008158 <digits+0x118>
    800013c2:	fffff097          	auipc	ra,0xfffff
    800013c6:	17a080e7          	jalr	378(ra) # 8000053c <panic>

00000000800013ca <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    800013ca:	1101                	add	sp,sp,-32
    800013cc:	ec06                	sd	ra,24(sp)
    800013ce:	e822                	sd	s0,16(sp)
    800013d0:	e426                	sd	s1,8(sp)
    800013d2:	1000                	add	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    800013d4:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    800013d6:	00b67d63          	bgeu	a2,a1,800013f0 <uvmdealloc+0x26>
    800013da:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    800013dc:	6785                	lui	a5,0x1
    800013de:	17fd                	add	a5,a5,-1 # fff <_entry-0x7ffff001>
    800013e0:	00f60733          	add	a4,a2,a5
    800013e4:	76fd                	lui	a3,0xfffff
    800013e6:	8f75                	and	a4,a4,a3
    800013e8:	97ae                	add	a5,a5,a1
    800013ea:	8ff5                	and	a5,a5,a3
    800013ec:	00f76863          	bltu	a4,a5,800013fc <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    800013f0:	8526                	mv	a0,s1
    800013f2:	60e2                	ld	ra,24(sp)
    800013f4:	6442                	ld	s0,16(sp)
    800013f6:	64a2                	ld	s1,8(sp)
    800013f8:	6105                	add	sp,sp,32
    800013fa:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    800013fc:	8f99                	sub	a5,a5,a4
    800013fe:	83b1                	srl	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    80001400:	4685                	li	a3,1
    80001402:	0007861b          	sext.w	a2,a5
    80001406:	85ba                	mv	a1,a4
    80001408:	00000097          	auipc	ra,0x0
    8000140c:	e5e080e7          	jalr	-418(ra) # 80001266 <uvmunmap>
    80001410:	b7c5                	j	800013f0 <uvmdealloc+0x26>

0000000080001412 <uvmalloc>:
  if(newsz < oldsz)
    80001412:	0ab66563          	bltu	a2,a1,800014bc <uvmalloc+0xaa>
{
    80001416:	7139                	add	sp,sp,-64
    80001418:	fc06                	sd	ra,56(sp)
    8000141a:	f822                	sd	s0,48(sp)
    8000141c:	f426                	sd	s1,40(sp)
    8000141e:	f04a                	sd	s2,32(sp)
    80001420:	ec4e                	sd	s3,24(sp)
    80001422:	e852                	sd	s4,16(sp)
    80001424:	e456                	sd	s5,8(sp)
    80001426:	e05a                	sd	s6,0(sp)
    80001428:	0080                	add	s0,sp,64
    8000142a:	8aaa                	mv	s5,a0
    8000142c:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    8000142e:	6785                	lui	a5,0x1
    80001430:	17fd                	add	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001432:	95be                	add	a1,a1,a5
    80001434:	77fd                	lui	a5,0xfffff
    80001436:	00f5f9b3          	and	s3,a1,a5
  for(a = oldsz; a < newsz; a += PGSIZE){
    8000143a:	08c9f363          	bgeu	s3,a2,800014c0 <uvmalloc+0xae>
    8000143e:	894e                	mv	s2,s3
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    80001440:	0126eb13          	or	s6,a3,18
    mem = kalloc();
    80001444:	fffff097          	auipc	ra,0xfffff
    80001448:	69e080e7          	jalr	1694(ra) # 80000ae2 <kalloc>
    8000144c:	84aa                	mv	s1,a0
    if(mem == 0){
    8000144e:	c51d                	beqz	a0,8000147c <uvmalloc+0x6a>
    memset(mem, 0, PGSIZE);
    80001450:	6605                	lui	a2,0x1
    80001452:	4581                	li	a1,0
    80001454:	00000097          	auipc	ra,0x0
    80001458:	87a080e7          	jalr	-1926(ra) # 80000cce <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    8000145c:	875a                	mv	a4,s6
    8000145e:	86a6                	mv	a3,s1
    80001460:	6605                	lui	a2,0x1
    80001462:	85ca                	mv	a1,s2
    80001464:	8556                	mv	a0,s5
    80001466:	00000097          	auipc	ra,0x0
    8000146a:	c3a080e7          	jalr	-966(ra) # 800010a0 <mappages>
    8000146e:	e90d                	bnez	a0,800014a0 <uvmalloc+0x8e>
  for(a = oldsz; a < newsz; a += PGSIZE){
    80001470:	6785                	lui	a5,0x1
    80001472:	993e                	add	s2,s2,a5
    80001474:	fd4968e3          	bltu	s2,s4,80001444 <uvmalloc+0x32>
  return newsz;
    80001478:	8552                	mv	a0,s4
    8000147a:	a809                	j	8000148c <uvmalloc+0x7a>
      uvmdealloc(pagetable, a, oldsz);
    8000147c:	864e                	mv	a2,s3
    8000147e:	85ca                	mv	a1,s2
    80001480:	8556                	mv	a0,s5
    80001482:	00000097          	auipc	ra,0x0
    80001486:	f48080e7          	jalr	-184(ra) # 800013ca <uvmdealloc>
      return 0;
    8000148a:	4501                	li	a0,0
}
    8000148c:	70e2                	ld	ra,56(sp)
    8000148e:	7442                	ld	s0,48(sp)
    80001490:	74a2                	ld	s1,40(sp)
    80001492:	7902                	ld	s2,32(sp)
    80001494:	69e2                	ld	s3,24(sp)
    80001496:	6a42                	ld	s4,16(sp)
    80001498:	6aa2                	ld	s5,8(sp)
    8000149a:	6b02                	ld	s6,0(sp)
    8000149c:	6121                	add	sp,sp,64
    8000149e:	8082                	ret
      kfree(mem);
    800014a0:	8526                	mv	a0,s1
    800014a2:	fffff097          	auipc	ra,0xfffff
    800014a6:	542080e7          	jalr	1346(ra) # 800009e4 <kfree>
      uvmdealloc(pagetable, a, oldsz);
    800014aa:	864e                	mv	a2,s3
    800014ac:	85ca                	mv	a1,s2
    800014ae:	8556                	mv	a0,s5
    800014b0:	00000097          	auipc	ra,0x0
    800014b4:	f1a080e7          	jalr	-230(ra) # 800013ca <uvmdealloc>
      return 0;
    800014b8:	4501                	li	a0,0
    800014ba:	bfc9                	j	8000148c <uvmalloc+0x7a>
    return oldsz;
    800014bc:	852e                	mv	a0,a1
}
    800014be:	8082                	ret
  return newsz;
    800014c0:	8532                	mv	a0,a2
    800014c2:	b7e9                	j	8000148c <uvmalloc+0x7a>

00000000800014c4 <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    800014c4:	7179                	add	sp,sp,-48
    800014c6:	f406                	sd	ra,40(sp)
    800014c8:	f022                	sd	s0,32(sp)
    800014ca:	ec26                	sd	s1,24(sp)
    800014cc:	e84a                	sd	s2,16(sp)
    800014ce:	e44e                	sd	s3,8(sp)
    800014d0:	e052                	sd	s4,0(sp)
    800014d2:	1800                	add	s0,sp,48
    800014d4:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    800014d6:	84aa                	mv	s1,a0
    800014d8:	6905                	lui	s2,0x1
    800014da:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800014dc:	4985                	li	s3,1
    800014de:	a829                	j	800014f8 <freewalk+0x34>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    800014e0:	83a9                	srl	a5,a5,0xa
      freewalk((pagetable_t)child);
    800014e2:	00c79513          	sll	a0,a5,0xc
    800014e6:	00000097          	auipc	ra,0x0
    800014ea:	fde080e7          	jalr	-34(ra) # 800014c4 <freewalk>
      pagetable[i] = 0;
    800014ee:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    800014f2:	04a1                	add	s1,s1,8
    800014f4:	03248163          	beq	s1,s2,80001516 <freewalk+0x52>
    pte_t pte = pagetable[i];
    800014f8:	609c                	ld	a5,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800014fa:	00f7f713          	and	a4,a5,15
    800014fe:	ff3701e3          	beq	a4,s3,800014e0 <freewalk+0x1c>
    } else if(pte & PTE_V){
    80001502:	8b85                	and	a5,a5,1
    80001504:	d7fd                	beqz	a5,800014f2 <freewalk+0x2e>
      panic("freewalk: leaf");
    80001506:	00007517          	auipc	a0,0x7
    8000150a:	c7250513          	add	a0,a0,-910 # 80008178 <digits+0x138>
    8000150e:	fffff097          	auipc	ra,0xfffff
    80001512:	02e080e7          	jalr	46(ra) # 8000053c <panic>
    }
  }
  kfree((void*)pagetable);
    80001516:	8552                	mv	a0,s4
    80001518:	fffff097          	auipc	ra,0xfffff
    8000151c:	4cc080e7          	jalr	1228(ra) # 800009e4 <kfree>
}
    80001520:	70a2                	ld	ra,40(sp)
    80001522:	7402                	ld	s0,32(sp)
    80001524:	64e2                	ld	s1,24(sp)
    80001526:	6942                	ld	s2,16(sp)
    80001528:	69a2                	ld	s3,8(sp)
    8000152a:	6a02                	ld	s4,0(sp)
    8000152c:	6145                	add	sp,sp,48
    8000152e:	8082                	ret

0000000080001530 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    80001530:	1101                	add	sp,sp,-32
    80001532:	ec06                	sd	ra,24(sp)
    80001534:	e822                	sd	s0,16(sp)
    80001536:	e426                	sd	s1,8(sp)
    80001538:	1000                	add	s0,sp,32
    8000153a:	84aa                	mv	s1,a0
  if(sz > 0)
    8000153c:	e999                	bnez	a1,80001552 <uvmfree+0x22>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    8000153e:	8526                	mv	a0,s1
    80001540:	00000097          	auipc	ra,0x0
    80001544:	f84080e7          	jalr	-124(ra) # 800014c4 <freewalk>
}
    80001548:	60e2                	ld	ra,24(sp)
    8000154a:	6442                	ld	s0,16(sp)
    8000154c:	64a2                	ld	s1,8(sp)
    8000154e:	6105                	add	sp,sp,32
    80001550:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    80001552:	6785                	lui	a5,0x1
    80001554:	17fd                	add	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001556:	95be                	add	a1,a1,a5
    80001558:	4685                	li	a3,1
    8000155a:	00c5d613          	srl	a2,a1,0xc
    8000155e:	4581                	li	a1,0
    80001560:	00000097          	auipc	ra,0x0
    80001564:	d06080e7          	jalr	-762(ra) # 80001266 <uvmunmap>
    80001568:	bfd9                	j	8000153e <uvmfree+0xe>

000000008000156a <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    8000156a:	c679                	beqz	a2,80001638 <uvmcopy+0xce>
{
    8000156c:	715d                	add	sp,sp,-80
    8000156e:	e486                	sd	ra,72(sp)
    80001570:	e0a2                	sd	s0,64(sp)
    80001572:	fc26                	sd	s1,56(sp)
    80001574:	f84a                	sd	s2,48(sp)
    80001576:	f44e                	sd	s3,40(sp)
    80001578:	f052                	sd	s4,32(sp)
    8000157a:	ec56                	sd	s5,24(sp)
    8000157c:	e85a                	sd	s6,16(sp)
    8000157e:	e45e                	sd	s7,8(sp)
    80001580:	0880                	add	s0,sp,80
    80001582:	8b2a                	mv	s6,a0
    80001584:	8aae                	mv	s5,a1
    80001586:	8a32                	mv	s4,a2
  for(i = 0; i < sz; i += PGSIZE){
    80001588:	4981                	li	s3,0
    if((pte = walk(old, i, 0)) == 0)
    8000158a:	4601                	li	a2,0
    8000158c:	85ce                	mv	a1,s3
    8000158e:	855a                	mv	a0,s6
    80001590:	00000097          	auipc	ra,0x0
    80001594:	a28080e7          	jalr	-1496(ra) # 80000fb8 <walk>
    80001598:	c531                	beqz	a0,800015e4 <uvmcopy+0x7a>
      panic("uvmcopy: pte should exist");
    if((*pte & PTE_V) == 0)
    8000159a:	6118                	ld	a4,0(a0)
    8000159c:	00177793          	and	a5,a4,1
    800015a0:	cbb1                	beqz	a5,800015f4 <uvmcopy+0x8a>
      panic("uvmcopy: page not present");
    pa = PTE2PA(*pte);
    800015a2:	00a75593          	srl	a1,a4,0xa
    800015a6:	00c59b93          	sll	s7,a1,0xc
    flags = PTE_FLAGS(*pte);
    800015aa:	3ff77493          	and	s1,a4,1023
    if((mem = kalloc()) == 0)
    800015ae:	fffff097          	auipc	ra,0xfffff
    800015b2:	534080e7          	jalr	1332(ra) # 80000ae2 <kalloc>
    800015b6:	892a                	mv	s2,a0
    800015b8:	c939                	beqz	a0,8000160e <uvmcopy+0xa4>
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    800015ba:	6605                	lui	a2,0x1
    800015bc:	85de                	mv	a1,s7
    800015be:	fffff097          	auipc	ra,0xfffff
    800015c2:	76c080e7          	jalr	1900(ra) # 80000d2a <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    800015c6:	8726                	mv	a4,s1
    800015c8:	86ca                	mv	a3,s2
    800015ca:	6605                	lui	a2,0x1
    800015cc:	85ce                	mv	a1,s3
    800015ce:	8556                	mv	a0,s5
    800015d0:	00000097          	auipc	ra,0x0
    800015d4:	ad0080e7          	jalr	-1328(ra) # 800010a0 <mappages>
    800015d8:	e515                	bnez	a0,80001604 <uvmcopy+0x9a>
  for(i = 0; i < sz; i += PGSIZE){
    800015da:	6785                	lui	a5,0x1
    800015dc:	99be                	add	s3,s3,a5
    800015de:	fb49e6e3          	bltu	s3,s4,8000158a <uvmcopy+0x20>
    800015e2:	a081                	j	80001622 <uvmcopy+0xb8>
      panic("uvmcopy: pte should exist");
    800015e4:	00007517          	auipc	a0,0x7
    800015e8:	ba450513          	add	a0,a0,-1116 # 80008188 <digits+0x148>
    800015ec:	fffff097          	auipc	ra,0xfffff
    800015f0:	f50080e7          	jalr	-176(ra) # 8000053c <panic>
      panic("uvmcopy: page not present");
    800015f4:	00007517          	auipc	a0,0x7
    800015f8:	bb450513          	add	a0,a0,-1100 # 800081a8 <digits+0x168>
    800015fc:	fffff097          	auipc	ra,0xfffff
    80001600:	f40080e7          	jalr	-192(ra) # 8000053c <panic>
      kfree(mem);
    80001604:	854a                	mv	a0,s2
    80001606:	fffff097          	auipc	ra,0xfffff
    8000160a:	3de080e7          	jalr	990(ra) # 800009e4 <kfree>
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    8000160e:	4685                	li	a3,1
    80001610:	00c9d613          	srl	a2,s3,0xc
    80001614:	4581                	li	a1,0
    80001616:	8556                	mv	a0,s5
    80001618:	00000097          	auipc	ra,0x0
    8000161c:	c4e080e7          	jalr	-946(ra) # 80001266 <uvmunmap>
  return -1;
    80001620:	557d                	li	a0,-1
}
    80001622:	60a6                	ld	ra,72(sp)
    80001624:	6406                	ld	s0,64(sp)
    80001626:	74e2                	ld	s1,56(sp)
    80001628:	7942                	ld	s2,48(sp)
    8000162a:	79a2                	ld	s3,40(sp)
    8000162c:	7a02                	ld	s4,32(sp)
    8000162e:	6ae2                	ld	s5,24(sp)
    80001630:	6b42                	ld	s6,16(sp)
    80001632:	6ba2                	ld	s7,8(sp)
    80001634:	6161                	add	sp,sp,80
    80001636:	8082                	ret
  return 0;
    80001638:	4501                	li	a0,0
}
    8000163a:	8082                	ret

000000008000163c <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    8000163c:	1141                	add	sp,sp,-16
    8000163e:	e406                	sd	ra,8(sp)
    80001640:	e022                	sd	s0,0(sp)
    80001642:	0800                	add	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    80001644:	4601                	li	a2,0
    80001646:	00000097          	auipc	ra,0x0
    8000164a:	972080e7          	jalr	-1678(ra) # 80000fb8 <walk>
  if(pte == 0)
    8000164e:	c901                	beqz	a0,8000165e <uvmclear+0x22>
    panic("uvmclear");
  *pte &= ~PTE_U;
    80001650:	611c                	ld	a5,0(a0)
    80001652:	9bbd                	and	a5,a5,-17
    80001654:	e11c                	sd	a5,0(a0)
}
    80001656:	60a2                	ld	ra,8(sp)
    80001658:	6402                	ld	s0,0(sp)
    8000165a:	0141                	add	sp,sp,16
    8000165c:	8082                	ret
    panic("uvmclear");
    8000165e:	00007517          	auipc	a0,0x7
    80001662:	b6a50513          	add	a0,a0,-1174 # 800081c8 <digits+0x188>
    80001666:	fffff097          	auipc	ra,0xfffff
    8000166a:	ed6080e7          	jalr	-298(ra) # 8000053c <panic>

000000008000166e <copyout>:
int
copyout(pagetable_t pagetable, uint64 dstva, char *src, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    8000166e:	c6bd                	beqz	a3,800016dc <copyout+0x6e>
{
    80001670:	715d                	add	sp,sp,-80
    80001672:	e486                	sd	ra,72(sp)
    80001674:	e0a2                	sd	s0,64(sp)
    80001676:	fc26                	sd	s1,56(sp)
    80001678:	f84a                	sd	s2,48(sp)
    8000167a:	f44e                	sd	s3,40(sp)
    8000167c:	f052                	sd	s4,32(sp)
    8000167e:	ec56                	sd	s5,24(sp)
    80001680:	e85a                	sd	s6,16(sp)
    80001682:	e45e                	sd	s7,8(sp)
    80001684:	e062                	sd	s8,0(sp)
    80001686:	0880                	add	s0,sp,80
    80001688:	8b2a                	mv	s6,a0
    8000168a:	8c2e                	mv	s8,a1
    8000168c:	8a32                	mv	s4,a2
    8000168e:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(dstva);
    80001690:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (dstva - va0);
    80001692:	6a85                	lui	s5,0x1
    80001694:	a015                	j	800016b8 <copyout+0x4a>
    if(n > len)
      n = len;
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80001696:	9562                	add	a0,a0,s8
    80001698:	0004861b          	sext.w	a2,s1
    8000169c:	85d2                	mv	a1,s4
    8000169e:	41250533          	sub	a0,a0,s2
    800016a2:	fffff097          	auipc	ra,0xfffff
    800016a6:	688080e7          	jalr	1672(ra) # 80000d2a <memmove>

    len -= n;
    800016aa:	409989b3          	sub	s3,s3,s1
    src += n;
    800016ae:	9a26                	add	s4,s4,s1
    dstva = va0 + PGSIZE;
    800016b0:	01590c33          	add	s8,s2,s5
  while(len > 0){
    800016b4:	02098263          	beqz	s3,800016d8 <copyout+0x6a>
    va0 = PGROUNDDOWN(dstva);
    800016b8:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    800016bc:	85ca                	mv	a1,s2
    800016be:	855a                	mv	a0,s6
    800016c0:	00000097          	auipc	ra,0x0
    800016c4:	99e080e7          	jalr	-1634(ra) # 8000105e <walkaddr>
    if(pa0 == 0)
    800016c8:	cd01                	beqz	a0,800016e0 <copyout+0x72>
    n = PGSIZE - (dstva - va0);
    800016ca:	418904b3          	sub	s1,s2,s8
    800016ce:	94d6                	add	s1,s1,s5
    800016d0:	fc99f3e3          	bgeu	s3,s1,80001696 <copyout+0x28>
    800016d4:	84ce                	mv	s1,s3
    800016d6:	b7c1                	j	80001696 <copyout+0x28>
  }
  return 0;
    800016d8:	4501                	li	a0,0
    800016da:	a021                	j	800016e2 <copyout+0x74>
    800016dc:	4501                	li	a0,0
}
    800016de:	8082                	ret
      return -1;
    800016e0:	557d                	li	a0,-1
}
    800016e2:	60a6                	ld	ra,72(sp)
    800016e4:	6406                	ld	s0,64(sp)
    800016e6:	74e2                	ld	s1,56(sp)
    800016e8:	7942                	ld	s2,48(sp)
    800016ea:	79a2                	ld	s3,40(sp)
    800016ec:	7a02                	ld	s4,32(sp)
    800016ee:	6ae2                	ld	s5,24(sp)
    800016f0:	6b42                	ld	s6,16(sp)
    800016f2:	6ba2                	ld	s7,8(sp)
    800016f4:	6c02                	ld	s8,0(sp)
    800016f6:	6161                	add	sp,sp,80
    800016f8:	8082                	ret

00000000800016fa <copyin>:
int
copyin(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    800016fa:	caa5                	beqz	a3,8000176a <copyin+0x70>
{
    800016fc:	715d                	add	sp,sp,-80
    800016fe:	e486                	sd	ra,72(sp)
    80001700:	e0a2                	sd	s0,64(sp)
    80001702:	fc26                	sd	s1,56(sp)
    80001704:	f84a                	sd	s2,48(sp)
    80001706:	f44e                	sd	s3,40(sp)
    80001708:	f052                	sd	s4,32(sp)
    8000170a:	ec56                	sd	s5,24(sp)
    8000170c:	e85a                	sd	s6,16(sp)
    8000170e:	e45e                	sd	s7,8(sp)
    80001710:	e062                	sd	s8,0(sp)
    80001712:	0880                	add	s0,sp,80
    80001714:	8b2a                	mv	s6,a0
    80001716:	8a2e                	mv	s4,a1
    80001718:	8c32                	mv	s8,a2
    8000171a:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(srcva);
    8000171c:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    8000171e:	6a85                	lui	s5,0x1
    80001720:	a01d                	j	80001746 <copyin+0x4c>
    if(n > len)
      n = len;
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80001722:	018505b3          	add	a1,a0,s8
    80001726:	0004861b          	sext.w	a2,s1
    8000172a:	412585b3          	sub	a1,a1,s2
    8000172e:	8552                	mv	a0,s4
    80001730:	fffff097          	auipc	ra,0xfffff
    80001734:	5fa080e7          	jalr	1530(ra) # 80000d2a <memmove>

    len -= n;
    80001738:	409989b3          	sub	s3,s3,s1
    dst += n;
    8000173c:	9a26                	add	s4,s4,s1
    srcva = va0 + PGSIZE;
    8000173e:	01590c33          	add	s8,s2,s5
  while(len > 0){
    80001742:	02098263          	beqz	s3,80001766 <copyin+0x6c>
    va0 = PGROUNDDOWN(srcva);
    80001746:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    8000174a:	85ca                	mv	a1,s2
    8000174c:	855a                	mv	a0,s6
    8000174e:	00000097          	auipc	ra,0x0
    80001752:	910080e7          	jalr	-1776(ra) # 8000105e <walkaddr>
    if(pa0 == 0)
    80001756:	cd01                	beqz	a0,8000176e <copyin+0x74>
    n = PGSIZE - (srcva - va0);
    80001758:	418904b3          	sub	s1,s2,s8
    8000175c:	94d6                	add	s1,s1,s5
    8000175e:	fc99f2e3          	bgeu	s3,s1,80001722 <copyin+0x28>
    80001762:	84ce                	mv	s1,s3
    80001764:	bf7d                	j	80001722 <copyin+0x28>
  }
  return 0;
    80001766:	4501                	li	a0,0
    80001768:	a021                	j	80001770 <copyin+0x76>
    8000176a:	4501                	li	a0,0
}
    8000176c:	8082                	ret
      return -1;
    8000176e:	557d                	li	a0,-1
}
    80001770:	60a6                	ld	ra,72(sp)
    80001772:	6406                	ld	s0,64(sp)
    80001774:	74e2                	ld	s1,56(sp)
    80001776:	7942                	ld	s2,48(sp)
    80001778:	79a2                	ld	s3,40(sp)
    8000177a:	7a02                	ld	s4,32(sp)
    8000177c:	6ae2                	ld	s5,24(sp)
    8000177e:	6b42                	ld	s6,16(sp)
    80001780:	6ba2                	ld	s7,8(sp)
    80001782:	6c02                	ld	s8,0(sp)
    80001784:	6161                	add	sp,sp,80
    80001786:	8082                	ret

0000000080001788 <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    80001788:	c2dd                	beqz	a3,8000182e <copyinstr+0xa6>
{
    8000178a:	715d                	add	sp,sp,-80
    8000178c:	e486                	sd	ra,72(sp)
    8000178e:	e0a2                	sd	s0,64(sp)
    80001790:	fc26                	sd	s1,56(sp)
    80001792:	f84a                	sd	s2,48(sp)
    80001794:	f44e                	sd	s3,40(sp)
    80001796:	f052                	sd	s4,32(sp)
    80001798:	ec56                	sd	s5,24(sp)
    8000179a:	e85a                	sd	s6,16(sp)
    8000179c:	e45e                	sd	s7,8(sp)
    8000179e:	0880                	add	s0,sp,80
    800017a0:	8a2a                	mv	s4,a0
    800017a2:	8b2e                	mv	s6,a1
    800017a4:	8bb2                	mv	s7,a2
    800017a6:	84b6                	mv	s1,a3
    va0 = PGROUNDDOWN(srcva);
    800017a8:	7afd                	lui	s5,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    800017aa:	6985                	lui	s3,0x1
    800017ac:	a02d                	j	800017d6 <copyinstr+0x4e>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    800017ae:	00078023          	sb	zero,0(a5) # 1000 <_entry-0x7ffff000>
    800017b2:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    800017b4:	37fd                	addw	a5,a5,-1
    800017b6:	0007851b          	sext.w	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    800017ba:	60a6                	ld	ra,72(sp)
    800017bc:	6406                	ld	s0,64(sp)
    800017be:	74e2                	ld	s1,56(sp)
    800017c0:	7942                	ld	s2,48(sp)
    800017c2:	79a2                	ld	s3,40(sp)
    800017c4:	7a02                	ld	s4,32(sp)
    800017c6:	6ae2                	ld	s5,24(sp)
    800017c8:	6b42                	ld	s6,16(sp)
    800017ca:	6ba2                	ld	s7,8(sp)
    800017cc:	6161                	add	sp,sp,80
    800017ce:	8082                	ret
    srcva = va0 + PGSIZE;
    800017d0:	01390bb3          	add	s7,s2,s3
  while(got_null == 0 && max > 0){
    800017d4:	c8a9                	beqz	s1,80001826 <copyinstr+0x9e>
    va0 = PGROUNDDOWN(srcva);
    800017d6:	015bf933          	and	s2,s7,s5
    pa0 = walkaddr(pagetable, va0);
    800017da:	85ca                	mv	a1,s2
    800017dc:	8552                	mv	a0,s4
    800017de:	00000097          	auipc	ra,0x0
    800017e2:	880080e7          	jalr	-1920(ra) # 8000105e <walkaddr>
    if(pa0 == 0)
    800017e6:	c131                	beqz	a0,8000182a <copyinstr+0xa2>
    n = PGSIZE - (srcva - va0);
    800017e8:	417906b3          	sub	a3,s2,s7
    800017ec:	96ce                	add	a3,a3,s3
    800017ee:	00d4f363          	bgeu	s1,a3,800017f4 <copyinstr+0x6c>
    800017f2:	86a6                	mv	a3,s1
    char *p = (char *) (pa0 + (srcva - va0));
    800017f4:	955e                	add	a0,a0,s7
    800017f6:	41250533          	sub	a0,a0,s2
    while(n > 0){
    800017fa:	daf9                	beqz	a3,800017d0 <copyinstr+0x48>
    800017fc:	87da                	mv	a5,s6
    800017fe:	885a                	mv	a6,s6
      if(*p == '\0'){
    80001800:	41650633          	sub	a2,a0,s6
    while(n > 0){
    80001804:	96da                	add	a3,a3,s6
    80001806:	85be                	mv	a1,a5
      if(*p == '\0'){
    80001808:	00f60733          	add	a4,a2,a5
    8000180c:	00074703          	lbu	a4,0(a4) # fffffffffffff000 <end+0xffffffff7ffdc070>
    80001810:	df59                	beqz	a4,800017ae <copyinstr+0x26>
        *dst = *p;
    80001812:	00e78023          	sb	a4,0(a5)
      dst++;
    80001816:	0785                	add	a5,a5,1
    while(n > 0){
    80001818:	fed797e3          	bne	a5,a3,80001806 <copyinstr+0x7e>
    8000181c:	14fd                	add	s1,s1,-1
    8000181e:	94c2                	add	s1,s1,a6
      --max;
    80001820:	8c8d                	sub	s1,s1,a1
      dst++;
    80001822:	8b3e                	mv	s6,a5
    80001824:	b775                	j	800017d0 <copyinstr+0x48>
    80001826:	4781                	li	a5,0
    80001828:	b771                	j	800017b4 <copyinstr+0x2c>
      return -1;
    8000182a:	557d                	li	a0,-1
    8000182c:	b779                	j	800017ba <copyinstr+0x32>
  int got_null = 0;
    8000182e:	4781                	li	a5,0
  if(got_null){
    80001830:	37fd                	addw	a5,a5,-1
    80001832:	0007851b          	sext.w	a0,a5
}
    80001836:	8082                	ret

0000000080001838 <proc_mapstacks>:

// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void proc_mapstacks(pagetable_t kpgtbl)
{
    80001838:	7139                	add	sp,sp,-64
    8000183a:	fc06                	sd	ra,56(sp)
    8000183c:	f822                	sd	s0,48(sp)
    8000183e:	f426                	sd	s1,40(sp)
    80001840:	f04a                	sd	s2,32(sp)
    80001842:	ec4e                	sd	s3,24(sp)
    80001844:	e852                	sd	s4,16(sp)
    80001846:	e456                	sd	s5,8(sp)
    80001848:	e05a                	sd	s6,0(sp)
    8000184a:	0080                	add	s0,sp,64
    8000184c:	89aa                	mv	s3,a0
    struct proc *p;

    for (p = proc; p < &proc[NPROC]; p++)
    8000184e:	0000f497          	auipc	s1,0xf
    80001852:	76248493          	add	s1,s1,1890 # 80010fb0 <proc>
    {
        char *pa = kalloc();
        if (pa == 0)
            panic("kalloc");
        uint64 va = KSTACK((int)(p - proc));
    80001856:	8b26                	mv	s6,s1
    80001858:	00006a97          	auipc	s5,0x6
    8000185c:	7a8a8a93          	add	s5,s5,1960 # 80008000 <etext>
    80001860:	04000937          	lui	s2,0x4000
    80001864:	197d                	add	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    80001866:	0932                	sll	s2,s2,0xc
    for (p = proc; p < &proc[NPROC]; p++)
    80001868:	00016a17          	auipc	s4,0x16
    8000186c:	348a0a13          	add	s4,s4,840 # 80017bb0 <tickslock>
        char *pa = kalloc();
    80001870:	fffff097          	auipc	ra,0xfffff
    80001874:	272080e7          	jalr	626(ra) # 80000ae2 <kalloc>
    80001878:	862a                	mv	a2,a0
        if (pa == 0)
    8000187a:	c131                	beqz	a0,800018be <proc_mapstacks+0x86>
        uint64 va = KSTACK((int)(p - proc));
    8000187c:	416485b3          	sub	a1,s1,s6
    80001880:	8591                	sra	a1,a1,0x4
    80001882:	000ab783          	ld	a5,0(s5)
    80001886:	02f585b3          	mul	a1,a1,a5
    8000188a:	2585                	addw	a1,a1,1
    8000188c:	00d5959b          	sllw	a1,a1,0xd
        kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001890:	4719                	li	a4,6
    80001892:	6685                	lui	a3,0x1
    80001894:	40b905b3          	sub	a1,s2,a1
    80001898:	854e                	mv	a0,s3
    8000189a:	00000097          	auipc	ra,0x0
    8000189e:	8a6080e7          	jalr	-1882(ra) # 80001140 <kvmmap>
    for (p = proc; p < &proc[NPROC]; p++)
    800018a2:	1b048493          	add	s1,s1,432
    800018a6:	fd4495e3          	bne	s1,s4,80001870 <proc_mapstacks+0x38>
    }
}
    800018aa:	70e2                	ld	ra,56(sp)
    800018ac:	7442                	ld	s0,48(sp)
    800018ae:	74a2                	ld	s1,40(sp)
    800018b0:	7902                	ld	s2,32(sp)
    800018b2:	69e2                	ld	s3,24(sp)
    800018b4:	6a42                	ld	s4,16(sp)
    800018b6:	6aa2                	ld	s5,8(sp)
    800018b8:	6b02                	ld	s6,0(sp)
    800018ba:	6121                	add	sp,sp,64
    800018bc:	8082                	ret
            panic("kalloc");
    800018be:	00007517          	auipc	a0,0x7
    800018c2:	91a50513          	add	a0,a0,-1766 # 800081d8 <digits+0x198>
    800018c6:	fffff097          	auipc	ra,0xfffff
    800018ca:	c76080e7          	jalr	-906(ra) # 8000053c <panic>

00000000800018ce <procinit>:

// initialize the proc table.
void procinit(void)
{
    800018ce:	7139                	add	sp,sp,-64
    800018d0:	fc06                	sd	ra,56(sp)
    800018d2:	f822                	sd	s0,48(sp)
    800018d4:	f426                	sd	s1,40(sp)
    800018d6:	f04a                	sd	s2,32(sp)
    800018d8:	ec4e                	sd	s3,24(sp)
    800018da:	e852                	sd	s4,16(sp)
    800018dc:	e456                	sd	s5,8(sp)
    800018de:	e05a                	sd	s6,0(sp)
    800018e0:	0080                	add	s0,sp,64
    struct proc *p;

    initlock(&pid_lock, "nextpid");
    800018e2:	00007597          	auipc	a1,0x7
    800018e6:	8fe58593          	add	a1,a1,-1794 # 800081e0 <digits+0x1a0>
    800018ea:	0000f517          	auipc	a0,0xf
    800018ee:	29650513          	add	a0,a0,662 # 80010b80 <pid_lock>
    800018f2:	fffff097          	auipc	ra,0xfffff
    800018f6:	250080e7          	jalr	592(ra) # 80000b42 <initlock>
    initlock(&wait_lock, "wait_lock");
    800018fa:	00007597          	auipc	a1,0x7
    800018fe:	8ee58593          	add	a1,a1,-1810 # 800081e8 <digits+0x1a8>
    80001902:	0000f517          	auipc	a0,0xf
    80001906:	29650513          	add	a0,a0,662 # 80010b98 <wait_lock>
    8000190a:	fffff097          	auipc	ra,0xfffff
    8000190e:	238080e7          	jalr	568(ra) # 80000b42 <initlock>
    for (p = proc; p < &proc[NPROC]; p++)
    80001912:	0000f497          	auipc	s1,0xf
    80001916:	69e48493          	add	s1,s1,1694 # 80010fb0 <proc>
    {
        initlock(&p->lock, "proc");
    8000191a:	00007b17          	auipc	s6,0x7
    8000191e:	8deb0b13          	add	s6,s6,-1826 # 800081f8 <digits+0x1b8>
        p->state = UNUSED;
        p->kstack = KSTACK((int)(p - proc));
    80001922:	8aa6                	mv	s5,s1
    80001924:	00006a17          	auipc	s4,0x6
    80001928:	6dca0a13          	add	s4,s4,1756 # 80008000 <etext>
    8000192c:	04000937          	lui	s2,0x4000
    80001930:	197d                	add	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    80001932:	0932                	sll	s2,s2,0xc
    for (p = proc; p < &proc[NPROC]; p++)
    80001934:	00016997          	auipc	s3,0x16
    80001938:	27c98993          	add	s3,s3,636 # 80017bb0 <tickslock>
        initlock(&p->lock, "proc");
    8000193c:	85da                	mv	a1,s6
    8000193e:	8526                	mv	a0,s1
    80001940:	fffff097          	auipc	ra,0xfffff
    80001944:	202080e7          	jalr	514(ra) # 80000b42 <initlock>
        p->state = UNUSED;
    80001948:	0004ac23          	sw	zero,24(s1)
        p->kstack = KSTACK((int)(p - proc));
    8000194c:	415487b3          	sub	a5,s1,s5
    80001950:	8791                	sra	a5,a5,0x4
    80001952:	000a3703          	ld	a4,0(s4)
    80001956:	02e787b3          	mul	a5,a5,a4
    8000195a:	2785                	addw	a5,a5,1
    8000195c:	00d7979b          	sllw	a5,a5,0xd
    80001960:	40f907b3          	sub	a5,s2,a5
    80001964:	e0bc                	sd	a5,64(s1)
    for (p = proc; p < &proc[NPROC]; p++)
    80001966:	1b048493          	add	s1,s1,432
    8000196a:	fd3499e3          	bne	s1,s3,8000193c <procinit+0x6e>
    }
}
    8000196e:	70e2                	ld	ra,56(sp)
    80001970:	7442                	ld	s0,48(sp)
    80001972:	74a2                	ld	s1,40(sp)
    80001974:	7902                	ld	s2,32(sp)
    80001976:	69e2                	ld	s3,24(sp)
    80001978:	6a42                	ld	s4,16(sp)
    8000197a:	6aa2                	ld	s5,8(sp)
    8000197c:	6b02                	ld	s6,0(sp)
    8000197e:	6121                	add	sp,sp,64
    80001980:	8082                	ret

0000000080001982 <cpuid>:

// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int cpuid()
{
    80001982:	1141                	add	sp,sp,-16
    80001984:	e422                	sd	s0,8(sp)
    80001986:	0800                	add	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    80001988:	8512                	mv	a0,tp
    int id = r_tp();
    return id;
}
    8000198a:	2501                	sext.w	a0,a0
    8000198c:	6422                	ld	s0,8(sp)
    8000198e:	0141                	add	sp,sp,16
    80001990:	8082                	ret

0000000080001992 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
    80001992:	1141                	add	sp,sp,-16
    80001994:	e422                	sd	s0,8(sp)
    80001996:	0800                	add	s0,sp,16
    80001998:	8792                	mv	a5,tp
    int id = cpuid();
    struct cpu *c = &cpus[id];
    8000199a:	2781                	sext.w	a5,a5
    8000199c:	079e                	sll	a5,a5,0x7
    return c;
}
    8000199e:	0000f517          	auipc	a0,0xf
    800019a2:	21250513          	add	a0,a0,530 # 80010bb0 <cpus>
    800019a6:	953e                	add	a0,a0,a5
    800019a8:	6422                	ld	s0,8(sp)
    800019aa:	0141                	add	sp,sp,16
    800019ac:	8082                	ret

00000000800019ae <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
    800019ae:	1101                	add	sp,sp,-32
    800019b0:	ec06                	sd	ra,24(sp)
    800019b2:	e822                	sd	s0,16(sp)
    800019b4:	e426                	sd	s1,8(sp)
    800019b6:	1000                	add	s0,sp,32
    push_off();
    800019b8:	fffff097          	auipc	ra,0xfffff
    800019bc:	1ce080e7          	jalr	462(ra) # 80000b86 <push_off>
    800019c0:	8792                	mv	a5,tp
    struct cpu *c = mycpu();
    struct proc *p = c->proc;
    800019c2:	2781                	sext.w	a5,a5
    800019c4:	079e                	sll	a5,a5,0x7
    800019c6:	0000f717          	auipc	a4,0xf
    800019ca:	1ba70713          	add	a4,a4,442 # 80010b80 <pid_lock>
    800019ce:	97ba                	add	a5,a5,a4
    800019d0:	7b84                	ld	s1,48(a5)
    pop_off();
    800019d2:	fffff097          	auipc	ra,0xfffff
    800019d6:	254080e7          	jalr	596(ra) # 80000c26 <pop_off>
    return p;
}
    800019da:	8526                	mv	a0,s1
    800019dc:	60e2                	ld	ra,24(sp)
    800019de:	6442                	ld	s0,16(sp)
    800019e0:	64a2                	ld	s1,8(sp)
    800019e2:	6105                	add	sp,sp,32
    800019e4:	8082                	ret

00000000800019e6 <forkret>:
}

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void forkret(void)
{
    800019e6:	1141                	add	sp,sp,-16
    800019e8:	e406                	sd	ra,8(sp)
    800019ea:	e022                	sd	s0,0(sp)
    800019ec:	0800                	add	s0,sp,16
    static int first = 1;

    // Still holding p->lock from scheduler.
    release(&myproc()->lock);
    800019ee:	00000097          	auipc	ra,0x0
    800019f2:	fc0080e7          	jalr	-64(ra) # 800019ae <myproc>
    800019f6:	fffff097          	auipc	ra,0xfffff
    800019fa:	290080e7          	jalr	656(ra) # 80000c86 <release>

    if (first)
    800019fe:	00007797          	auipc	a5,0x7
    80001a02:	e727a783          	lw	a5,-398(a5) # 80008870 <first.1>
    80001a06:	eb89                	bnez	a5,80001a18 <forkret+0x32>
        // be run from main().
        first = 0;
        fsinit(ROOTDEV);
    }

    usertrapret();
    80001a08:	00001097          	auipc	ra,0x1
    80001a0c:	f16080e7          	jalr	-234(ra) # 8000291e <usertrapret>
}
    80001a10:	60a2                	ld	ra,8(sp)
    80001a12:	6402                	ld	s0,0(sp)
    80001a14:	0141                	add	sp,sp,16
    80001a16:	8082                	ret
        first = 0;
    80001a18:	00007797          	auipc	a5,0x7
    80001a1c:	e407ac23          	sw	zero,-424(a5) # 80008870 <first.1>
        fsinit(ROOTDEV);
    80001a20:	4505                	li	a0,1
    80001a22:	00002097          	auipc	ra,0x2
    80001a26:	e70080e7          	jalr	-400(ra) # 80003892 <fsinit>
    80001a2a:	bff9                	j	80001a08 <forkret+0x22>

0000000080001a2c <allocpid>:
{
    80001a2c:	1101                	add	sp,sp,-32
    80001a2e:	ec06                	sd	ra,24(sp)
    80001a30:	e822                	sd	s0,16(sp)
    80001a32:	e426                	sd	s1,8(sp)
    80001a34:	e04a                	sd	s2,0(sp)
    80001a36:	1000                	add	s0,sp,32
    acquire(&pid_lock);
    80001a38:	0000f917          	auipc	s2,0xf
    80001a3c:	14890913          	add	s2,s2,328 # 80010b80 <pid_lock>
    80001a40:	854a                	mv	a0,s2
    80001a42:	fffff097          	auipc	ra,0xfffff
    80001a46:	190080e7          	jalr	400(ra) # 80000bd2 <acquire>
    pid = nextpid;
    80001a4a:	00007797          	auipc	a5,0x7
    80001a4e:	e2a78793          	add	a5,a5,-470 # 80008874 <nextpid>
    80001a52:	4384                	lw	s1,0(a5)
    nextpid = nextpid + 1;
    80001a54:	0014871b          	addw	a4,s1,1
    80001a58:	c398                	sw	a4,0(a5)
    release(&pid_lock);
    80001a5a:	854a                	mv	a0,s2
    80001a5c:	fffff097          	auipc	ra,0xfffff
    80001a60:	22a080e7          	jalr	554(ra) # 80000c86 <release>
}
    80001a64:	8526                	mv	a0,s1
    80001a66:	60e2                	ld	ra,24(sp)
    80001a68:	6442                	ld	s0,16(sp)
    80001a6a:	64a2                	ld	s1,8(sp)
    80001a6c:	6902                	ld	s2,0(sp)
    80001a6e:	6105                	add	sp,sp,32
    80001a70:	8082                	ret

0000000080001a72 <proc_pagetable>:
{
    80001a72:	1101                	add	sp,sp,-32
    80001a74:	ec06                	sd	ra,24(sp)
    80001a76:	e822                	sd	s0,16(sp)
    80001a78:	e426                	sd	s1,8(sp)
    80001a7a:	e04a                	sd	s2,0(sp)
    80001a7c:	1000                	add	s0,sp,32
    80001a7e:	892a                	mv	s2,a0
    pagetable = uvmcreate();
    80001a80:	00000097          	auipc	ra,0x0
    80001a84:	8aa080e7          	jalr	-1878(ra) # 8000132a <uvmcreate>
    80001a88:	84aa                	mv	s1,a0
    if (pagetable == 0)
    80001a8a:	c121                	beqz	a0,80001aca <proc_pagetable+0x58>
    if (mappages(pagetable, TRAMPOLINE, PGSIZE,
    80001a8c:	4729                	li	a4,10
    80001a8e:	00005697          	auipc	a3,0x5
    80001a92:	57268693          	add	a3,a3,1394 # 80007000 <_trampoline>
    80001a96:	6605                	lui	a2,0x1
    80001a98:	040005b7          	lui	a1,0x4000
    80001a9c:	15fd                	add	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001a9e:	05b2                	sll	a1,a1,0xc
    80001aa0:	fffff097          	auipc	ra,0xfffff
    80001aa4:	600080e7          	jalr	1536(ra) # 800010a0 <mappages>
    80001aa8:	02054863          	bltz	a0,80001ad8 <proc_pagetable+0x66>
    if (mappages(pagetable, TRAPFRAME, PGSIZE,
    80001aac:	4719                	li	a4,6
    80001aae:	05893683          	ld	a3,88(s2)
    80001ab2:	6605                	lui	a2,0x1
    80001ab4:	020005b7          	lui	a1,0x2000
    80001ab8:	15fd                	add	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001aba:	05b6                	sll	a1,a1,0xd
    80001abc:	8526                	mv	a0,s1
    80001abe:	fffff097          	auipc	ra,0xfffff
    80001ac2:	5e2080e7          	jalr	1506(ra) # 800010a0 <mappages>
    80001ac6:	02054163          	bltz	a0,80001ae8 <proc_pagetable+0x76>
}
    80001aca:	8526                	mv	a0,s1
    80001acc:	60e2                	ld	ra,24(sp)
    80001ace:	6442                	ld	s0,16(sp)
    80001ad0:	64a2                	ld	s1,8(sp)
    80001ad2:	6902                	ld	s2,0(sp)
    80001ad4:	6105                	add	sp,sp,32
    80001ad6:	8082                	ret
        uvmfree(pagetable, 0);
    80001ad8:	4581                	li	a1,0
    80001ada:	8526                	mv	a0,s1
    80001adc:	00000097          	auipc	ra,0x0
    80001ae0:	a54080e7          	jalr	-1452(ra) # 80001530 <uvmfree>
        return 0;
    80001ae4:	4481                	li	s1,0
    80001ae6:	b7d5                	j	80001aca <proc_pagetable+0x58>
        uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001ae8:	4681                	li	a3,0
    80001aea:	4605                	li	a2,1
    80001aec:	040005b7          	lui	a1,0x4000
    80001af0:	15fd                	add	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001af2:	05b2                	sll	a1,a1,0xc
    80001af4:	8526                	mv	a0,s1
    80001af6:	fffff097          	auipc	ra,0xfffff
    80001afa:	770080e7          	jalr	1904(ra) # 80001266 <uvmunmap>
        uvmfree(pagetable, 0);
    80001afe:	4581                	li	a1,0
    80001b00:	8526                	mv	a0,s1
    80001b02:	00000097          	auipc	ra,0x0
    80001b06:	a2e080e7          	jalr	-1490(ra) # 80001530 <uvmfree>
        return 0;
    80001b0a:	4481                	li	s1,0
    80001b0c:	bf7d                	j	80001aca <proc_pagetable+0x58>

0000000080001b0e <proc_freepagetable>:
{
    80001b0e:	1101                	add	sp,sp,-32
    80001b10:	ec06                	sd	ra,24(sp)
    80001b12:	e822                	sd	s0,16(sp)
    80001b14:	e426                	sd	s1,8(sp)
    80001b16:	e04a                	sd	s2,0(sp)
    80001b18:	1000                	add	s0,sp,32
    80001b1a:	84aa                	mv	s1,a0
    80001b1c:	892e                	mv	s2,a1
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001b1e:	4681                	li	a3,0
    80001b20:	4605                	li	a2,1
    80001b22:	040005b7          	lui	a1,0x4000
    80001b26:	15fd                	add	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b28:	05b2                	sll	a1,a1,0xc
    80001b2a:	fffff097          	auipc	ra,0xfffff
    80001b2e:	73c080e7          	jalr	1852(ra) # 80001266 <uvmunmap>
    uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001b32:	4681                	li	a3,0
    80001b34:	4605                	li	a2,1
    80001b36:	020005b7          	lui	a1,0x2000
    80001b3a:	15fd                	add	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001b3c:	05b6                	sll	a1,a1,0xd
    80001b3e:	8526                	mv	a0,s1
    80001b40:	fffff097          	auipc	ra,0xfffff
    80001b44:	726080e7          	jalr	1830(ra) # 80001266 <uvmunmap>
    uvmfree(pagetable, sz);
    80001b48:	85ca                	mv	a1,s2
    80001b4a:	8526                	mv	a0,s1
    80001b4c:	00000097          	auipc	ra,0x0
    80001b50:	9e4080e7          	jalr	-1564(ra) # 80001530 <uvmfree>
}
    80001b54:	60e2                	ld	ra,24(sp)
    80001b56:	6442                	ld	s0,16(sp)
    80001b58:	64a2                	ld	s1,8(sp)
    80001b5a:	6902                	ld	s2,0(sp)
    80001b5c:	6105                	add	sp,sp,32
    80001b5e:	8082                	ret

0000000080001b60 <freeproc>:
{
    80001b60:	1101                	add	sp,sp,-32
    80001b62:	ec06                	sd	ra,24(sp)
    80001b64:	e822                	sd	s0,16(sp)
    80001b66:	e426                	sd	s1,8(sp)
    80001b68:	1000                	add	s0,sp,32
    80001b6a:	84aa                	mv	s1,a0
    if (p->trapframe)
    80001b6c:	6d28                	ld	a0,88(a0)
    80001b6e:	c509                	beqz	a0,80001b78 <freeproc+0x18>
        kfree((void *)p->trapframe);
    80001b70:	fffff097          	auipc	ra,0xfffff
    80001b74:	e74080e7          	jalr	-396(ra) # 800009e4 <kfree>
    p->trapframe = 0;
    80001b78:	0404bc23          	sd	zero,88(s1)
    if (p->pagetable)
    80001b7c:	68a8                	ld	a0,80(s1)
    80001b7e:	c511                	beqz	a0,80001b8a <freeproc+0x2a>
        proc_freepagetable(p->pagetable, p->sz);
    80001b80:	64ac                	ld	a1,72(s1)
    80001b82:	00000097          	auipc	ra,0x0
    80001b86:	f8c080e7          	jalr	-116(ra) # 80001b0e <proc_freepagetable>
    p->pagetable = 0;
    80001b8a:	0404b823          	sd	zero,80(s1)
    p->sz = 0;
    80001b8e:	0404b423          	sd	zero,72(s1)
    p->pid = 0;
    80001b92:	0204a823          	sw	zero,48(s1)
    p->parent = 0;
    80001b96:	0204bc23          	sd	zero,56(s1)
    p->name[0] = 0;
    80001b9a:	14048c23          	sb	zero,344(s1)
    p->chan = 0;
    80001b9e:	0204b023          	sd	zero,32(s1)
    p->killed = 0;
    80001ba2:	0204a423          	sw	zero,40(s1)
    p->xstate = 0;
    80001ba6:	0204a623          	sw	zero,44(s1)
    p->state = UNUSED;
    80001baa:	0004ac23          	sw	zero,24(s1)
    if (p->new_tf)
    80001bae:	1884b503          	ld	a0,392(s1)
    80001bb2:	c509                	beqz	a0,80001bbc <freeproc+0x5c>
        kfree((void *)p->new_tf);
    80001bb4:	fffff097          	auipc	ra,0xfffff
    80001bb8:	e30080e7          	jalr	-464(ra) # 800009e4 <kfree>
}
    80001bbc:	60e2                	ld	ra,24(sp)
    80001bbe:	6442                	ld	s0,16(sp)
    80001bc0:	64a2                	ld	s1,8(sp)
    80001bc2:	6105                	add	sp,sp,32
    80001bc4:	8082                	ret

0000000080001bc6 <allocproc>:
{
    80001bc6:	1101                	add	sp,sp,-32
    80001bc8:	ec06                	sd	ra,24(sp)
    80001bca:	e822                	sd	s0,16(sp)
    80001bcc:	e426                	sd	s1,8(sp)
    80001bce:	e04a                	sd	s2,0(sp)
    80001bd0:	1000                	add	s0,sp,32
    for (p = proc; p < &proc[NPROC]; p++)
    80001bd2:	0000f497          	auipc	s1,0xf
    80001bd6:	3de48493          	add	s1,s1,990 # 80010fb0 <proc>
    80001bda:	00016917          	auipc	s2,0x16
    80001bde:	fd690913          	add	s2,s2,-42 # 80017bb0 <tickslock>
        acquire(&p->lock);
    80001be2:	8526                	mv	a0,s1
    80001be4:	fffff097          	auipc	ra,0xfffff
    80001be8:	fee080e7          	jalr	-18(ra) # 80000bd2 <acquire>
        if (p->state == UNUSED)
    80001bec:	4c9c                	lw	a5,24(s1)
    80001bee:	cf81                	beqz	a5,80001c06 <allocproc+0x40>
            release(&p->lock);
    80001bf0:	8526                	mv	a0,s1
    80001bf2:	fffff097          	auipc	ra,0xfffff
    80001bf6:	094080e7          	jalr	148(ra) # 80000c86 <release>
    for (p = proc; p < &proc[NPROC]; p++)
    80001bfa:	1b048493          	add	s1,s1,432
    80001bfe:	ff2492e3          	bne	s1,s2,80001be2 <allocproc+0x1c>
    return 0;
    80001c02:	4481                	li	s1,0
    80001c04:	a06d                	j	80001cae <allocproc+0xe8>
    p->pid = allocpid();
    80001c06:	00000097          	auipc	ra,0x0
    80001c0a:	e26080e7          	jalr	-474(ra) # 80001a2c <allocpid>
    80001c0e:	d888                	sw	a0,48(s1)
    p->readid = 0;
    80001c10:	1a04a623          	sw	zero,428(s1)
    p->state = USED;
    80001c14:	4785                	li	a5,1
    80001c16:	cc9c                	sw	a5,24(s1)
    if ((p->trapframe = (struct trapframe *)kalloc()) == 0)
    80001c18:	fffff097          	auipc	ra,0xfffff
    80001c1c:	eca080e7          	jalr	-310(ra) # 80000ae2 <kalloc>
    80001c20:	892a                	mv	s2,a0
    80001c22:	eca8                	sd	a0,88(s1)
    80001c24:	cd41                	beqz	a0,80001cbc <allocproc+0xf6>
    p->pagetable = proc_pagetable(p);
    80001c26:	8526                	mv	a0,s1
    80001c28:	00000097          	auipc	ra,0x0
    80001c2c:	e4a080e7          	jalr	-438(ra) # 80001a72 <proc_pagetable>
    80001c30:	892a                	mv	s2,a0
    80001c32:	e8a8                	sd	a0,80(s1)
    if (p->pagetable == 0)
    80001c34:	c145                	beqz	a0,80001cd4 <allocproc+0x10e>
    p->entry_time = ticks;
    80001c36:	00007797          	auipc	a5,0x7
    80001c3a:	cda7a783          	lw	a5,-806(a5) # 80008910 <ticks>
    80001c3e:	18f4aa23          	sw	a5,404(s1)
    p->queue_number_current = 0;
    80001c42:	1a04a423          	sw	zero,424(s1)
        p->queue_ticks[i] = 0;
    80001c46:	1804ac23          	sw	zero,408(s1)
    80001c4a:	1804ae23          	sw	zero,412(s1)
    80001c4e:	1a04a023          	sw	zero,416(s1)
    80001c52:	1a04a223          	sw	zero,420(s1)
    memset(&p->context, 0, sizeof(p->context));
    80001c56:	07000613          	li	a2,112
    80001c5a:	4581                	li	a1,0
    80001c5c:	06048513          	add	a0,s1,96
    80001c60:	fffff097          	auipc	ra,0xfffff
    80001c64:	06e080e7          	jalr	110(ra) # 80000cce <memset>
    p->context.ra = (uint64)forkret;
    80001c68:	00000797          	auipc	a5,0x0
    80001c6c:	d7e78793          	add	a5,a5,-642 # 800019e6 <forkret>
    80001c70:	f0bc                	sd	a5,96(s1)
    p->context.sp = p->kstack + PGSIZE;
    80001c72:	60bc                	ld	a5,64(s1)
    80001c74:	6705                	lui	a4,0x1
    80001c76:	97ba                	add	a5,a5,a4
    80001c78:	f4bc                	sd	a5,104(s1)
    p->new_tf = (struct trapframe *)kalloc();
    80001c7a:	fffff097          	auipc	ra,0xfffff
    80001c7e:	e68080e7          	jalr	-408(ra) # 80000ae2 <kalloc>
    80001c82:	892a                	mv	s2,a0
    80001c84:	18a4b423          	sd	a0,392(s1)
    if (p->new_tf)
    80001c88:	c135                	beqz	a0,80001cec <allocproc+0x126>
        p->bool_sigalarm = 0;
    80001c8a:	1604aa23          	sw	zero,372(s1)
        p->interval = 0;
    80001c8e:	1604ac23          	sw	zero,376(s1)
        p->tick_till = 0;
    80001c92:	1804a823          	sw	zero,400(s1)
        p->handler = 0;
    80001c96:	1804b023          	sd	zero,384(s1)
    p->rtime = 0;
    80001c9a:	1604a423          	sw	zero,360(s1)
    p->etime = 0;
    80001c9e:	1604a823          	sw	zero,368(s1)
    p->ctime = ticks;
    80001ca2:	00007797          	auipc	a5,0x7
    80001ca6:	c6e7a783          	lw	a5,-914(a5) # 80008910 <ticks>
    80001caa:	16f4a623          	sw	a5,364(s1)
}
    80001cae:	8526                	mv	a0,s1
    80001cb0:	60e2                	ld	ra,24(sp)
    80001cb2:	6442                	ld	s0,16(sp)
    80001cb4:	64a2                	ld	s1,8(sp)
    80001cb6:	6902                	ld	s2,0(sp)
    80001cb8:	6105                	add	sp,sp,32
    80001cba:	8082                	ret
        freeproc(p);
    80001cbc:	8526                	mv	a0,s1
    80001cbe:	00000097          	auipc	ra,0x0
    80001cc2:	ea2080e7          	jalr	-350(ra) # 80001b60 <freeproc>
        release(&p->lock);
    80001cc6:	8526                	mv	a0,s1
    80001cc8:	fffff097          	auipc	ra,0xfffff
    80001ccc:	fbe080e7          	jalr	-66(ra) # 80000c86 <release>
        return 0;
    80001cd0:	84ca                	mv	s1,s2
    80001cd2:	bff1                	j	80001cae <allocproc+0xe8>
        freeproc(p);
    80001cd4:	8526                	mv	a0,s1
    80001cd6:	00000097          	auipc	ra,0x0
    80001cda:	e8a080e7          	jalr	-374(ra) # 80001b60 <freeproc>
        release(&p->lock);
    80001cde:	8526                	mv	a0,s1
    80001ce0:	fffff097          	auipc	ra,0xfffff
    80001ce4:	fa6080e7          	jalr	-90(ra) # 80000c86 <release>
        return 0;
    80001ce8:	84ca                	mv	s1,s2
    80001cea:	b7d1                	j	80001cae <allocproc+0xe8>
        release(&p->lock);
    80001cec:	8526                	mv	a0,s1
    80001cee:	fffff097          	auipc	ra,0xfffff
    80001cf2:	f98080e7          	jalr	-104(ra) # 80000c86 <release>
        return 0;
    80001cf6:	84ca                	mv	s1,s2
    80001cf8:	bf5d                	j	80001cae <allocproc+0xe8>

0000000080001cfa <userinit>:
{
    80001cfa:	1101                	add	sp,sp,-32
    80001cfc:	ec06                	sd	ra,24(sp)
    80001cfe:	e822                	sd	s0,16(sp)
    80001d00:	e426                	sd	s1,8(sp)
    80001d02:	1000                	add	s0,sp,32
    p = allocproc();
    80001d04:	00000097          	auipc	ra,0x0
    80001d08:	ec2080e7          	jalr	-318(ra) # 80001bc6 <allocproc>
    80001d0c:	84aa                	mv	s1,a0
    initproc = p;
    80001d0e:	00007797          	auipc	a5,0x7
    80001d12:	bea7bd23          	sd	a0,-1030(a5) # 80008908 <initproc>
    uvmfirst(p->pagetable, initcode, sizeof(initcode));
    80001d16:	03400613          	li	a2,52
    80001d1a:	00007597          	auipc	a1,0x7
    80001d1e:	b6658593          	add	a1,a1,-1178 # 80008880 <initcode>
    80001d22:	6928                	ld	a0,80(a0)
    80001d24:	fffff097          	auipc	ra,0xfffff
    80001d28:	634080e7          	jalr	1588(ra) # 80001358 <uvmfirst>
    p->sz = PGSIZE;
    80001d2c:	6785                	lui	a5,0x1
    80001d2e:	e4bc                	sd	a5,72(s1)
    p->trapframe->epc = 0;     // user program counter
    80001d30:	6cb8                	ld	a4,88(s1)
    80001d32:	00073c23          	sd	zero,24(a4) # 1018 <_entry-0x7fffefe8>
    p->trapframe->sp = PGSIZE; // user stack pointer
    80001d36:	6cb8                	ld	a4,88(s1)
    80001d38:	fb1c                	sd	a5,48(a4)
    safestrcpy(p->name, "initcode", sizeof(p->name));
    80001d3a:	4641                	li	a2,16
    80001d3c:	00006597          	auipc	a1,0x6
    80001d40:	4c458593          	add	a1,a1,1220 # 80008200 <digits+0x1c0>
    80001d44:	15848513          	add	a0,s1,344
    80001d48:	fffff097          	auipc	ra,0xfffff
    80001d4c:	0ce080e7          	jalr	206(ra) # 80000e16 <safestrcpy>
    p->cwd = namei("/");
    80001d50:	00006517          	auipc	a0,0x6
    80001d54:	4c050513          	add	a0,a0,1216 # 80008210 <digits+0x1d0>
    80001d58:	00002097          	auipc	ra,0x2
    80001d5c:	558080e7          	jalr	1368(ra) # 800042b0 <namei>
    80001d60:	14a4b823          	sd	a0,336(s1)
    p->state = RUNNABLE;
    80001d64:	478d                	li	a5,3
    80001d66:	cc9c                	sw	a5,24(s1)
    release(&p->lock);
    80001d68:	8526                	mv	a0,s1
    80001d6a:	fffff097          	auipc	ra,0xfffff
    80001d6e:	f1c080e7          	jalr	-228(ra) # 80000c86 <release>
}
    80001d72:	60e2                	ld	ra,24(sp)
    80001d74:	6442                	ld	s0,16(sp)
    80001d76:	64a2                	ld	s1,8(sp)
    80001d78:	6105                	add	sp,sp,32
    80001d7a:	8082                	ret

0000000080001d7c <growproc>:
{
    80001d7c:	1101                	add	sp,sp,-32
    80001d7e:	ec06                	sd	ra,24(sp)
    80001d80:	e822                	sd	s0,16(sp)
    80001d82:	e426                	sd	s1,8(sp)
    80001d84:	e04a                	sd	s2,0(sp)
    80001d86:	1000                	add	s0,sp,32
    80001d88:	892a                	mv	s2,a0
    struct proc *p = myproc();
    80001d8a:	00000097          	auipc	ra,0x0
    80001d8e:	c24080e7          	jalr	-988(ra) # 800019ae <myproc>
    80001d92:	84aa                	mv	s1,a0
    sz = p->sz;
    80001d94:	652c                	ld	a1,72(a0)
    if (n > 0)
    80001d96:	01204c63          	bgtz	s2,80001dae <growproc+0x32>
    else if (n < 0)
    80001d9a:	02094663          	bltz	s2,80001dc6 <growproc+0x4a>
    p->sz = sz;
    80001d9e:	e4ac                	sd	a1,72(s1)
    return 0;
    80001da0:	4501                	li	a0,0
}
    80001da2:	60e2                	ld	ra,24(sp)
    80001da4:	6442                	ld	s0,16(sp)
    80001da6:	64a2                	ld	s1,8(sp)
    80001da8:	6902                	ld	s2,0(sp)
    80001daa:	6105                	add	sp,sp,32
    80001dac:	8082                	ret
        if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0)
    80001dae:	4691                	li	a3,4
    80001db0:	00b90633          	add	a2,s2,a1
    80001db4:	6928                	ld	a0,80(a0)
    80001db6:	fffff097          	auipc	ra,0xfffff
    80001dba:	65c080e7          	jalr	1628(ra) # 80001412 <uvmalloc>
    80001dbe:	85aa                	mv	a1,a0
    80001dc0:	fd79                	bnez	a0,80001d9e <growproc+0x22>
            return -1;
    80001dc2:	557d                	li	a0,-1
    80001dc4:	bff9                	j	80001da2 <growproc+0x26>
        sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001dc6:	00b90633          	add	a2,s2,a1
    80001dca:	6928                	ld	a0,80(a0)
    80001dcc:	fffff097          	auipc	ra,0xfffff
    80001dd0:	5fe080e7          	jalr	1534(ra) # 800013ca <uvmdealloc>
    80001dd4:	85aa                	mv	a1,a0
    80001dd6:	b7e1                	j	80001d9e <growproc+0x22>

0000000080001dd8 <fork>:
{
    80001dd8:	7139                	add	sp,sp,-64
    80001dda:	fc06                	sd	ra,56(sp)
    80001ddc:	f822                	sd	s0,48(sp)
    80001dde:	f426                	sd	s1,40(sp)
    80001de0:	f04a                	sd	s2,32(sp)
    80001de2:	ec4e                	sd	s3,24(sp)
    80001de4:	e852                	sd	s4,16(sp)
    80001de6:	e456                	sd	s5,8(sp)
    80001de8:	0080                	add	s0,sp,64
    struct proc *p = myproc();
    80001dea:	00000097          	auipc	ra,0x0
    80001dee:	bc4080e7          	jalr	-1084(ra) # 800019ae <myproc>
    80001df2:	8aaa                	mv	s5,a0
    if ((np = allocproc()) == 0)
    80001df4:	00000097          	auipc	ra,0x0
    80001df8:	dd2080e7          	jalr	-558(ra) # 80001bc6 <allocproc>
    80001dfc:	10050c63          	beqz	a0,80001f14 <fork+0x13c>
    80001e00:	8a2a                	mv	s4,a0
    if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0)
    80001e02:	048ab603          	ld	a2,72(s5)
    80001e06:	692c                	ld	a1,80(a0)
    80001e08:	050ab503          	ld	a0,80(s5)
    80001e0c:	fffff097          	auipc	ra,0xfffff
    80001e10:	75e080e7          	jalr	1886(ra) # 8000156a <uvmcopy>
    80001e14:	04054863          	bltz	a0,80001e64 <fork+0x8c>
    np->sz = p->sz;
    80001e18:	048ab783          	ld	a5,72(s5)
    80001e1c:	04fa3423          	sd	a5,72(s4)
    *(np->trapframe) = *(p->trapframe);
    80001e20:	058ab683          	ld	a3,88(s5)
    80001e24:	87b6                	mv	a5,a3
    80001e26:	058a3703          	ld	a4,88(s4)
    80001e2a:	12068693          	add	a3,a3,288
    80001e2e:	0007b803          	ld	a6,0(a5) # 1000 <_entry-0x7ffff000>
    80001e32:	6788                	ld	a0,8(a5)
    80001e34:	6b8c                	ld	a1,16(a5)
    80001e36:	6f90                	ld	a2,24(a5)
    80001e38:	01073023          	sd	a6,0(a4)
    80001e3c:	e708                	sd	a0,8(a4)
    80001e3e:	eb0c                	sd	a1,16(a4)
    80001e40:	ef10                	sd	a2,24(a4)
    80001e42:	02078793          	add	a5,a5,32
    80001e46:	02070713          	add	a4,a4,32
    80001e4a:	fed792e3          	bne	a5,a3,80001e2e <fork+0x56>
    np->trapframe->a0 = 0;
    80001e4e:	058a3783          	ld	a5,88(s4)
    80001e52:	0607b823          	sd	zero,112(a5)
    for (i = 0; i < NOFILE; i++)
    80001e56:	0d0a8493          	add	s1,s5,208
    80001e5a:	0d0a0913          	add	s2,s4,208
    80001e5e:	150a8993          	add	s3,s5,336
    80001e62:	a00d                	j	80001e84 <fork+0xac>
        freeproc(np);
    80001e64:	8552                	mv	a0,s4
    80001e66:	00000097          	auipc	ra,0x0
    80001e6a:	cfa080e7          	jalr	-774(ra) # 80001b60 <freeproc>
        release(&np->lock);
    80001e6e:	8552                	mv	a0,s4
    80001e70:	fffff097          	auipc	ra,0xfffff
    80001e74:	e16080e7          	jalr	-490(ra) # 80000c86 <release>
        return -1;
    80001e78:	597d                	li	s2,-1
    80001e7a:	a059                	j	80001f00 <fork+0x128>
    for (i = 0; i < NOFILE; i++)
    80001e7c:	04a1                	add	s1,s1,8
    80001e7e:	0921                	add	s2,s2,8
    80001e80:	01348b63          	beq	s1,s3,80001e96 <fork+0xbe>
        if (p->ofile[i])
    80001e84:	6088                	ld	a0,0(s1)
    80001e86:	d97d                	beqz	a0,80001e7c <fork+0xa4>
            np->ofile[i] = filedup(p->ofile[i]);
    80001e88:	00003097          	auipc	ra,0x3
    80001e8c:	a9a080e7          	jalr	-1382(ra) # 80004922 <filedup>
    80001e90:	00a93023          	sd	a0,0(s2)
    80001e94:	b7e5                	j	80001e7c <fork+0xa4>
    np->cwd = idup(p->cwd);
    80001e96:	150ab503          	ld	a0,336(s5)
    80001e9a:	00002097          	auipc	ra,0x2
    80001e9e:	c32080e7          	jalr	-974(ra) # 80003acc <idup>
    80001ea2:	14aa3823          	sd	a0,336(s4)
    safestrcpy(np->name, p->name, sizeof(p->name));
    80001ea6:	4641                	li	a2,16
    80001ea8:	158a8593          	add	a1,s5,344
    80001eac:	158a0513          	add	a0,s4,344
    80001eb0:	fffff097          	auipc	ra,0xfffff
    80001eb4:	f66080e7          	jalr	-154(ra) # 80000e16 <safestrcpy>
    pid = np->pid;
    80001eb8:	030a2903          	lw	s2,48(s4)
    release(&np->lock);
    80001ebc:	8552                	mv	a0,s4
    80001ebe:	fffff097          	auipc	ra,0xfffff
    80001ec2:	dc8080e7          	jalr	-568(ra) # 80000c86 <release>
    acquire(&wait_lock);
    80001ec6:	0000f497          	auipc	s1,0xf
    80001eca:	cd248493          	add	s1,s1,-814 # 80010b98 <wait_lock>
    80001ece:	8526                	mv	a0,s1
    80001ed0:	fffff097          	auipc	ra,0xfffff
    80001ed4:	d02080e7          	jalr	-766(ra) # 80000bd2 <acquire>
    np->parent = p;
    80001ed8:	035a3c23          	sd	s5,56(s4)
    release(&wait_lock);
    80001edc:	8526                	mv	a0,s1
    80001ede:	fffff097          	auipc	ra,0xfffff
    80001ee2:	da8080e7          	jalr	-600(ra) # 80000c86 <release>
    acquire(&np->lock);
    80001ee6:	8552                	mv	a0,s4
    80001ee8:	fffff097          	auipc	ra,0xfffff
    80001eec:	cea080e7          	jalr	-790(ra) # 80000bd2 <acquire>
    np->state = RUNNABLE;
    80001ef0:	478d                	li	a5,3
    80001ef2:	00fa2c23          	sw	a5,24(s4)
    release(&np->lock);
    80001ef6:	8552                	mv	a0,s4
    80001ef8:	fffff097          	auipc	ra,0xfffff
    80001efc:	d8e080e7          	jalr	-626(ra) # 80000c86 <release>
}
    80001f00:	854a                	mv	a0,s2
    80001f02:	70e2                	ld	ra,56(sp)
    80001f04:	7442                	ld	s0,48(sp)
    80001f06:	74a2                	ld	s1,40(sp)
    80001f08:	7902                	ld	s2,32(sp)
    80001f0a:	69e2                	ld	s3,24(sp)
    80001f0c:	6a42                	ld	s4,16(sp)
    80001f0e:	6aa2                	ld	s5,8(sp)
    80001f10:	6121                	add	sp,sp,64
    80001f12:	8082                	ret
        return -1;
    80001f14:	597d                	li	s2,-1
    80001f16:	b7ed                	j	80001f00 <fork+0x128>

0000000080001f18 <scheduler>:
{
    80001f18:	7139                	add	sp,sp,-64
    80001f1a:	fc06                	sd	ra,56(sp)
    80001f1c:	f822                	sd	s0,48(sp)
    80001f1e:	f426                	sd	s1,40(sp)
    80001f20:	f04a                	sd	s2,32(sp)
    80001f22:	ec4e                	sd	s3,24(sp)
    80001f24:	e852                	sd	s4,16(sp)
    80001f26:	e456                	sd	s5,8(sp)
    80001f28:	e05a                	sd	s6,0(sp)
    80001f2a:	0080                	add	s0,sp,64
    80001f2c:	8792                	mv	a5,tp
    int id = r_tp();
    80001f2e:	2781                	sext.w	a5,a5
    c->proc = 0;
    80001f30:	00779a93          	sll	s5,a5,0x7
    80001f34:	0000f717          	auipc	a4,0xf
    80001f38:	c4c70713          	add	a4,a4,-948 # 80010b80 <pid_lock>
    80001f3c:	9756                	add	a4,a4,s5
    80001f3e:	02073823          	sd	zero,48(a4)
                swtch(&c->context, &p->context);
    80001f42:	0000f717          	auipc	a4,0xf
    80001f46:	c7670713          	add	a4,a4,-906 # 80010bb8 <cpus+0x8>
    80001f4a:	9aba                	add	s5,s5,a4
            if (p->state == RUNNABLE)
    80001f4c:	498d                	li	s3,3
                p->state = RUNNING;
    80001f4e:	4b11                	li	s6,4
                c->proc = p;
    80001f50:	079e                	sll	a5,a5,0x7
    80001f52:	0000fa17          	auipc	s4,0xf
    80001f56:	c2ea0a13          	add	s4,s4,-978 # 80010b80 <pid_lock>
    80001f5a:	9a3e                	add	s4,s4,a5
        for (p = proc; p < &proc[NPROC]; p++)
    80001f5c:	00016917          	auipc	s2,0x16
    80001f60:	c5490913          	add	s2,s2,-940 # 80017bb0 <tickslock>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001f64:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001f68:	0027e793          	or	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001f6c:	10079073          	csrw	sstatus,a5
    80001f70:	0000f497          	auipc	s1,0xf
    80001f74:	04048493          	add	s1,s1,64 # 80010fb0 <proc>
    80001f78:	a811                	j	80001f8c <scheduler+0x74>
            release(&p->lock);
    80001f7a:	8526                	mv	a0,s1
    80001f7c:	fffff097          	auipc	ra,0xfffff
    80001f80:	d0a080e7          	jalr	-758(ra) # 80000c86 <release>
        for (p = proc; p < &proc[NPROC]; p++)
    80001f84:	1b048493          	add	s1,s1,432
    80001f88:	fd248ee3          	beq	s1,s2,80001f64 <scheduler+0x4c>
            acquire(&p->lock);
    80001f8c:	8526                	mv	a0,s1
    80001f8e:	fffff097          	auipc	ra,0xfffff
    80001f92:	c44080e7          	jalr	-956(ra) # 80000bd2 <acquire>
            if (p->state == RUNNABLE)
    80001f96:	4c9c                	lw	a5,24(s1)
    80001f98:	ff3791e3          	bne	a5,s3,80001f7a <scheduler+0x62>
                p->state = RUNNING;
    80001f9c:	0164ac23          	sw	s6,24(s1)
                c->proc = p;
    80001fa0:	029a3823          	sd	s1,48(s4)
                swtch(&c->context, &p->context);
    80001fa4:	06048593          	add	a1,s1,96
    80001fa8:	8556                	mv	a0,s5
    80001faa:	00001097          	auipc	ra,0x1
    80001fae:	8ca080e7          	jalr	-1846(ra) # 80002874 <swtch>
                c->proc = 0;
    80001fb2:	020a3823          	sd	zero,48(s4)
    80001fb6:	b7d1                	j	80001f7a <scheduler+0x62>

0000000080001fb8 <sched>:
{
    80001fb8:	7179                	add	sp,sp,-48
    80001fba:	f406                	sd	ra,40(sp)
    80001fbc:	f022                	sd	s0,32(sp)
    80001fbe:	ec26                	sd	s1,24(sp)
    80001fc0:	e84a                	sd	s2,16(sp)
    80001fc2:	e44e                	sd	s3,8(sp)
    80001fc4:	1800                	add	s0,sp,48
    struct proc *p = myproc();
    80001fc6:	00000097          	auipc	ra,0x0
    80001fca:	9e8080e7          	jalr	-1560(ra) # 800019ae <myproc>
    80001fce:	84aa                	mv	s1,a0
    if (!holding(&p->lock))
    80001fd0:	fffff097          	auipc	ra,0xfffff
    80001fd4:	b88080e7          	jalr	-1144(ra) # 80000b58 <holding>
    80001fd8:	c93d                	beqz	a0,8000204e <sched+0x96>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001fda:	8792                	mv	a5,tp
    if (mycpu()->noff != 1)
    80001fdc:	2781                	sext.w	a5,a5
    80001fde:	079e                	sll	a5,a5,0x7
    80001fe0:	0000f717          	auipc	a4,0xf
    80001fe4:	ba070713          	add	a4,a4,-1120 # 80010b80 <pid_lock>
    80001fe8:	97ba                	add	a5,a5,a4
    80001fea:	0a87a703          	lw	a4,168(a5)
    80001fee:	4785                	li	a5,1
    80001ff0:	06f71763          	bne	a4,a5,8000205e <sched+0xa6>
    if (p->state == RUNNING)
    80001ff4:	4c98                	lw	a4,24(s1)
    80001ff6:	4791                	li	a5,4
    80001ff8:	06f70b63          	beq	a4,a5,8000206e <sched+0xb6>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001ffc:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002000:	8b89                	and	a5,a5,2
    if (intr_get())
    80002002:	efb5                	bnez	a5,8000207e <sched+0xc6>
  asm volatile("mv %0, tp" : "=r" (x) );
    80002004:	8792                	mv	a5,tp
    intena = mycpu()->intena;
    80002006:	0000f917          	auipc	s2,0xf
    8000200a:	b7a90913          	add	s2,s2,-1158 # 80010b80 <pid_lock>
    8000200e:	2781                	sext.w	a5,a5
    80002010:	079e                	sll	a5,a5,0x7
    80002012:	97ca                	add	a5,a5,s2
    80002014:	0ac7a983          	lw	s3,172(a5)
    80002018:	8792                	mv	a5,tp
    swtch(&p->context, &mycpu()->context);
    8000201a:	2781                	sext.w	a5,a5
    8000201c:	079e                	sll	a5,a5,0x7
    8000201e:	0000f597          	auipc	a1,0xf
    80002022:	b9a58593          	add	a1,a1,-1126 # 80010bb8 <cpus+0x8>
    80002026:	95be                	add	a1,a1,a5
    80002028:	06048513          	add	a0,s1,96
    8000202c:	00001097          	auipc	ra,0x1
    80002030:	848080e7          	jalr	-1976(ra) # 80002874 <swtch>
    80002034:	8792                	mv	a5,tp
    mycpu()->intena = intena;
    80002036:	2781                	sext.w	a5,a5
    80002038:	079e                	sll	a5,a5,0x7
    8000203a:	993e                	add	s2,s2,a5
    8000203c:	0b392623          	sw	s3,172(s2)
}
    80002040:	70a2                	ld	ra,40(sp)
    80002042:	7402                	ld	s0,32(sp)
    80002044:	64e2                	ld	s1,24(sp)
    80002046:	6942                	ld	s2,16(sp)
    80002048:	69a2                	ld	s3,8(sp)
    8000204a:	6145                	add	sp,sp,48
    8000204c:	8082                	ret
        panic("sched p->lock");
    8000204e:	00006517          	auipc	a0,0x6
    80002052:	1ca50513          	add	a0,a0,458 # 80008218 <digits+0x1d8>
    80002056:	ffffe097          	auipc	ra,0xffffe
    8000205a:	4e6080e7          	jalr	1254(ra) # 8000053c <panic>
        panic("sched locks");
    8000205e:	00006517          	auipc	a0,0x6
    80002062:	1ca50513          	add	a0,a0,458 # 80008228 <digits+0x1e8>
    80002066:	ffffe097          	auipc	ra,0xffffe
    8000206a:	4d6080e7          	jalr	1238(ra) # 8000053c <panic>
        panic("sched running");
    8000206e:	00006517          	auipc	a0,0x6
    80002072:	1ca50513          	add	a0,a0,458 # 80008238 <digits+0x1f8>
    80002076:	ffffe097          	auipc	ra,0xffffe
    8000207a:	4c6080e7          	jalr	1222(ra) # 8000053c <panic>
        panic("sched interruptible");
    8000207e:	00006517          	auipc	a0,0x6
    80002082:	1ca50513          	add	a0,a0,458 # 80008248 <digits+0x208>
    80002086:	ffffe097          	auipc	ra,0xffffe
    8000208a:	4b6080e7          	jalr	1206(ra) # 8000053c <panic>

000000008000208e <yield>:
{
    8000208e:	1101                	add	sp,sp,-32
    80002090:	ec06                	sd	ra,24(sp)
    80002092:	e822                	sd	s0,16(sp)
    80002094:	e426                	sd	s1,8(sp)
    80002096:	1000                	add	s0,sp,32
    struct proc *p = myproc();
    80002098:	00000097          	auipc	ra,0x0
    8000209c:	916080e7          	jalr	-1770(ra) # 800019ae <myproc>
    800020a0:	84aa                	mv	s1,a0
    acquire(&p->lock);
    800020a2:	fffff097          	auipc	ra,0xfffff
    800020a6:	b30080e7          	jalr	-1232(ra) # 80000bd2 <acquire>
    p->state = RUNNABLE;
    800020aa:	478d                	li	a5,3
    800020ac:	cc9c                	sw	a5,24(s1)
    sched();
    800020ae:	00000097          	auipc	ra,0x0
    800020b2:	f0a080e7          	jalr	-246(ra) # 80001fb8 <sched>
    release(&p->lock);
    800020b6:	8526                	mv	a0,s1
    800020b8:	fffff097          	auipc	ra,0xfffff
    800020bc:	bce080e7          	jalr	-1074(ra) # 80000c86 <release>
}
    800020c0:	60e2                	ld	ra,24(sp)
    800020c2:	6442                	ld	s0,16(sp)
    800020c4:	64a2                	ld	s1,8(sp)
    800020c6:	6105                	add	sp,sp,32
    800020c8:	8082                	ret

00000000800020ca <sleep>:

// Atomically release lock and sleep on chan.
// Reacquires lock when awakened.
void sleep(void *chan, struct spinlock *lk)
{
    800020ca:	7179                	add	sp,sp,-48
    800020cc:	f406                	sd	ra,40(sp)
    800020ce:	f022                	sd	s0,32(sp)
    800020d0:	ec26                	sd	s1,24(sp)
    800020d2:	e84a                	sd	s2,16(sp)
    800020d4:	e44e                	sd	s3,8(sp)
    800020d6:	1800                	add	s0,sp,48
    800020d8:	89aa                	mv	s3,a0
    800020da:	892e                	mv	s2,a1
    struct proc *p = myproc();
    800020dc:	00000097          	auipc	ra,0x0
    800020e0:	8d2080e7          	jalr	-1838(ra) # 800019ae <myproc>
    800020e4:	84aa                	mv	s1,a0
    // Once we hold p->lock, we can be
    // guaranteed that we won't miss any wakeup
    // (wakeup locks p->lock),
    // so it's okay to release lk.

    acquire(&p->lock); // DOC: sleeplock1
    800020e6:	fffff097          	auipc	ra,0xfffff
    800020ea:	aec080e7          	jalr	-1300(ra) # 80000bd2 <acquire>
    release(lk);
    800020ee:	854a                	mv	a0,s2
    800020f0:	fffff097          	auipc	ra,0xfffff
    800020f4:	b96080e7          	jalr	-1130(ra) # 80000c86 <release>

    // Go to sleep.
    p->chan = chan;
    800020f8:	0334b023          	sd	s3,32(s1)
    p->state = SLEEPING;
    800020fc:	4789                	li	a5,2
    800020fe:	cc9c                	sw	a5,24(s1)

    sched();
    80002100:	00000097          	auipc	ra,0x0
    80002104:	eb8080e7          	jalr	-328(ra) # 80001fb8 <sched>

    // Tidy up.
    p->chan = 0;
    80002108:	0204b023          	sd	zero,32(s1)

    // Reacquire original lock.
    release(&p->lock);
    8000210c:	8526                	mv	a0,s1
    8000210e:	fffff097          	auipc	ra,0xfffff
    80002112:	b78080e7          	jalr	-1160(ra) # 80000c86 <release>
    acquire(lk);
    80002116:	854a                	mv	a0,s2
    80002118:	fffff097          	auipc	ra,0xfffff
    8000211c:	aba080e7          	jalr	-1350(ra) # 80000bd2 <acquire>
}
    80002120:	70a2                	ld	ra,40(sp)
    80002122:	7402                	ld	s0,32(sp)
    80002124:	64e2                	ld	s1,24(sp)
    80002126:	6942                	ld	s2,16(sp)
    80002128:	69a2                	ld	s3,8(sp)
    8000212a:	6145                	add	sp,sp,48
    8000212c:	8082                	ret

000000008000212e <wakeup>:

// Wake up all processes sleeping on chan.
// Must be called without any p->lock.
void wakeup(void *chan)
{
    8000212e:	7139                	add	sp,sp,-64
    80002130:	fc06                	sd	ra,56(sp)
    80002132:	f822                	sd	s0,48(sp)
    80002134:	f426                	sd	s1,40(sp)
    80002136:	f04a                	sd	s2,32(sp)
    80002138:	ec4e                	sd	s3,24(sp)
    8000213a:	e852                	sd	s4,16(sp)
    8000213c:	e456                	sd	s5,8(sp)
    8000213e:	0080                	add	s0,sp,64
    80002140:	8a2a                	mv	s4,a0
    struct proc *p;

    for (p = proc; p < &proc[NPROC]; p++)
    80002142:	0000f497          	auipc	s1,0xf
    80002146:	e6e48493          	add	s1,s1,-402 # 80010fb0 <proc>
    {
        if (p != myproc())
        {
            acquire(&p->lock);
            if (p->state == SLEEPING && p->chan == chan)
    8000214a:	4989                	li	s3,2
            {
                p->state = RUNNABLE;
    8000214c:	4a8d                	li	s5,3
    for (p = proc; p < &proc[NPROC]; p++)
    8000214e:	00016917          	auipc	s2,0x16
    80002152:	a6290913          	add	s2,s2,-1438 # 80017bb0 <tickslock>
    80002156:	a811                	j	8000216a <wakeup+0x3c>
            }
            release(&p->lock);
    80002158:	8526                	mv	a0,s1
    8000215a:	fffff097          	auipc	ra,0xfffff
    8000215e:	b2c080e7          	jalr	-1236(ra) # 80000c86 <release>
    for (p = proc; p < &proc[NPROC]; p++)
    80002162:	1b048493          	add	s1,s1,432
    80002166:	03248663          	beq	s1,s2,80002192 <wakeup+0x64>
        if (p != myproc())
    8000216a:	00000097          	auipc	ra,0x0
    8000216e:	844080e7          	jalr	-1980(ra) # 800019ae <myproc>
    80002172:	fea488e3          	beq	s1,a0,80002162 <wakeup+0x34>
            acquire(&p->lock);
    80002176:	8526                	mv	a0,s1
    80002178:	fffff097          	auipc	ra,0xfffff
    8000217c:	a5a080e7          	jalr	-1446(ra) # 80000bd2 <acquire>
            if (p->state == SLEEPING && p->chan == chan)
    80002180:	4c9c                	lw	a5,24(s1)
    80002182:	fd379be3          	bne	a5,s3,80002158 <wakeup+0x2a>
    80002186:	709c                	ld	a5,32(s1)
    80002188:	fd4798e3          	bne	a5,s4,80002158 <wakeup+0x2a>
                p->state = RUNNABLE;
    8000218c:	0154ac23          	sw	s5,24(s1)
    80002190:	b7e1                	j	80002158 <wakeup+0x2a>
        }
    }
}
    80002192:	70e2                	ld	ra,56(sp)
    80002194:	7442                	ld	s0,48(sp)
    80002196:	74a2                	ld	s1,40(sp)
    80002198:	7902                	ld	s2,32(sp)
    8000219a:	69e2                	ld	s3,24(sp)
    8000219c:	6a42                	ld	s4,16(sp)
    8000219e:	6aa2                	ld	s5,8(sp)
    800021a0:	6121                	add	sp,sp,64
    800021a2:	8082                	ret

00000000800021a4 <reparent>:
{
    800021a4:	7179                	add	sp,sp,-48
    800021a6:	f406                	sd	ra,40(sp)
    800021a8:	f022                	sd	s0,32(sp)
    800021aa:	ec26                	sd	s1,24(sp)
    800021ac:	e84a                	sd	s2,16(sp)
    800021ae:	e44e                	sd	s3,8(sp)
    800021b0:	e052                	sd	s4,0(sp)
    800021b2:	1800                	add	s0,sp,48
    800021b4:	892a                	mv	s2,a0
    for (pp = proc; pp < &proc[NPROC]; pp++)
    800021b6:	0000f497          	auipc	s1,0xf
    800021ba:	dfa48493          	add	s1,s1,-518 # 80010fb0 <proc>
            pp->parent = initproc;
    800021be:	00006a17          	auipc	s4,0x6
    800021c2:	74aa0a13          	add	s4,s4,1866 # 80008908 <initproc>
    for (pp = proc; pp < &proc[NPROC]; pp++)
    800021c6:	00016997          	auipc	s3,0x16
    800021ca:	9ea98993          	add	s3,s3,-1558 # 80017bb0 <tickslock>
    800021ce:	a029                	j	800021d8 <reparent+0x34>
    800021d0:	1b048493          	add	s1,s1,432
    800021d4:	01348d63          	beq	s1,s3,800021ee <reparent+0x4a>
        if (pp->parent == p)
    800021d8:	7c9c                	ld	a5,56(s1)
    800021da:	ff279be3          	bne	a5,s2,800021d0 <reparent+0x2c>
            pp->parent = initproc;
    800021de:	000a3503          	ld	a0,0(s4)
    800021e2:	fc88                	sd	a0,56(s1)
            wakeup(initproc);
    800021e4:	00000097          	auipc	ra,0x0
    800021e8:	f4a080e7          	jalr	-182(ra) # 8000212e <wakeup>
    800021ec:	b7d5                	j	800021d0 <reparent+0x2c>
}
    800021ee:	70a2                	ld	ra,40(sp)
    800021f0:	7402                	ld	s0,32(sp)
    800021f2:	64e2                	ld	s1,24(sp)
    800021f4:	6942                	ld	s2,16(sp)
    800021f6:	69a2                	ld	s3,8(sp)
    800021f8:	6a02                	ld	s4,0(sp)
    800021fa:	6145                	add	sp,sp,48
    800021fc:	8082                	ret

00000000800021fe <exit>:
{
    800021fe:	7179                	add	sp,sp,-48
    80002200:	f406                	sd	ra,40(sp)
    80002202:	f022                	sd	s0,32(sp)
    80002204:	ec26                	sd	s1,24(sp)
    80002206:	e84a                	sd	s2,16(sp)
    80002208:	e44e                	sd	s3,8(sp)
    8000220a:	e052                	sd	s4,0(sp)
    8000220c:	1800                	add	s0,sp,48
    8000220e:	8a2a                	mv	s4,a0
    struct proc *p = myproc();
    80002210:	fffff097          	auipc	ra,0xfffff
    80002214:	79e080e7          	jalr	1950(ra) # 800019ae <myproc>
    80002218:	89aa                	mv	s3,a0
    if (p == initproc)
    8000221a:	00006797          	auipc	a5,0x6
    8000221e:	6ee7b783          	ld	a5,1774(a5) # 80008908 <initproc>
    80002222:	0d050493          	add	s1,a0,208
    80002226:	15050913          	add	s2,a0,336
    8000222a:	02a79363          	bne	a5,a0,80002250 <exit+0x52>
        panic("init exiting");
    8000222e:	00006517          	auipc	a0,0x6
    80002232:	03250513          	add	a0,a0,50 # 80008260 <digits+0x220>
    80002236:	ffffe097          	auipc	ra,0xffffe
    8000223a:	306080e7          	jalr	774(ra) # 8000053c <panic>
            fileclose(f);
    8000223e:	00002097          	auipc	ra,0x2
    80002242:	736080e7          	jalr	1846(ra) # 80004974 <fileclose>
            p->ofile[fd] = 0;
    80002246:	0004b023          	sd	zero,0(s1)
    for (int fd = 0; fd < NOFILE; fd++)
    8000224a:	04a1                	add	s1,s1,8
    8000224c:	01248563          	beq	s1,s2,80002256 <exit+0x58>
        if (p->ofile[fd])
    80002250:	6088                	ld	a0,0(s1)
    80002252:	f575                	bnez	a0,8000223e <exit+0x40>
    80002254:	bfdd                	j	8000224a <exit+0x4c>
    begin_op();
    80002256:	00002097          	auipc	ra,0x2
    8000225a:	25a080e7          	jalr	602(ra) # 800044b0 <begin_op>
    iput(p->cwd);
    8000225e:	1509b503          	ld	a0,336(s3)
    80002262:	00002097          	auipc	ra,0x2
    80002266:	a62080e7          	jalr	-1438(ra) # 80003cc4 <iput>
    end_op();
    8000226a:	00002097          	auipc	ra,0x2
    8000226e:	2c0080e7          	jalr	704(ra) # 8000452a <end_op>
    p->cwd = 0;
    80002272:	1409b823          	sd	zero,336(s3)
    acquire(&wait_lock);
    80002276:	0000f497          	auipc	s1,0xf
    8000227a:	92248493          	add	s1,s1,-1758 # 80010b98 <wait_lock>
    8000227e:	8526                	mv	a0,s1
    80002280:	fffff097          	auipc	ra,0xfffff
    80002284:	952080e7          	jalr	-1710(ra) # 80000bd2 <acquire>
    reparent(p);
    80002288:	854e                	mv	a0,s3
    8000228a:	00000097          	auipc	ra,0x0
    8000228e:	f1a080e7          	jalr	-230(ra) # 800021a4 <reparent>
    wakeup(p->parent);
    80002292:	0389b503          	ld	a0,56(s3)
    80002296:	00000097          	auipc	ra,0x0
    8000229a:	e98080e7          	jalr	-360(ra) # 8000212e <wakeup>
    acquire(&p->lock);
    8000229e:	854e                	mv	a0,s3
    800022a0:	fffff097          	auipc	ra,0xfffff
    800022a4:	932080e7          	jalr	-1742(ra) # 80000bd2 <acquire>
    p->xstate = status;
    800022a8:	0349a623          	sw	s4,44(s3)
    p->state = ZOMBIE;
    800022ac:	4795                	li	a5,5
    800022ae:	00f9ac23          	sw	a5,24(s3)
    p->etime = ticks;
    800022b2:	00006797          	auipc	a5,0x6
    800022b6:	65e7a783          	lw	a5,1630(a5) # 80008910 <ticks>
    800022ba:	16f9a823          	sw	a5,368(s3)
    release(&wait_lock);
    800022be:	8526                	mv	a0,s1
    800022c0:	fffff097          	auipc	ra,0xfffff
    800022c4:	9c6080e7          	jalr	-1594(ra) # 80000c86 <release>
    sched();
    800022c8:	00000097          	auipc	ra,0x0
    800022cc:	cf0080e7          	jalr	-784(ra) # 80001fb8 <sched>
    panic("zombie exit");
    800022d0:	00006517          	auipc	a0,0x6
    800022d4:	fa050513          	add	a0,a0,-96 # 80008270 <digits+0x230>
    800022d8:	ffffe097          	auipc	ra,0xffffe
    800022dc:	264080e7          	jalr	612(ra) # 8000053c <panic>

00000000800022e0 <kill>:

// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int kill(int pid)
{
    800022e0:	7179                	add	sp,sp,-48
    800022e2:	f406                	sd	ra,40(sp)
    800022e4:	f022                	sd	s0,32(sp)
    800022e6:	ec26                	sd	s1,24(sp)
    800022e8:	e84a                	sd	s2,16(sp)
    800022ea:	e44e                	sd	s3,8(sp)
    800022ec:	1800                	add	s0,sp,48
    800022ee:	892a                	mv	s2,a0
    struct proc *p;

    for (p = proc; p < &proc[NPROC]; p++)
    800022f0:	0000f497          	auipc	s1,0xf
    800022f4:	cc048493          	add	s1,s1,-832 # 80010fb0 <proc>
    800022f8:	00016997          	auipc	s3,0x16
    800022fc:	8b898993          	add	s3,s3,-1864 # 80017bb0 <tickslock>
    {
        acquire(&p->lock);
    80002300:	8526                	mv	a0,s1
    80002302:	fffff097          	auipc	ra,0xfffff
    80002306:	8d0080e7          	jalr	-1840(ra) # 80000bd2 <acquire>
        if (p->pid == pid)
    8000230a:	589c                	lw	a5,48(s1)
    8000230c:	01278d63          	beq	a5,s2,80002326 <kill+0x46>
                p->state = RUNNABLE;
            }
            release(&p->lock);
            return 0;
        }
        release(&p->lock);
    80002310:	8526                	mv	a0,s1
    80002312:	fffff097          	auipc	ra,0xfffff
    80002316:	974080e7          	jalr	-1676(ra) # 80000c86 <release>
    for (p = proc; p < &proc[NPROC]; p++)
    8000231a:	1b048493          	add	s1,s1,432
    8000231e:	ff3491e3          	bne	s1,s3,80002300 <kill+0x20>
    }
    return -1;
    80002322:	557d                	li	a0,-1
    80002324:	a829                	j	8000233e <kill+0x5e>
            p->killed = 1;
    80002326:	4785                	li	a5,1
    80002328:	d49c                	sw	a5,40(s1)
            if (p->state == SLEEPING)
    8000232a:	4c98                	lw	a4,24(s1)
    8000232c:	4789                	li	a5,2
    8000232e:	00f70f63          	beq	a4,a5,8000234c <kill+0x6c>
            release(&p->lock);
    80002332:	8526                	mv	a0,s1
    80002334:	fffff097          	auipc	ra,0xfffff
    80002338:	952080e7          	jalr	-1710(ra) # 80000c86 <release>
            return 0;
    8000233c:	4501                	li	a0,0
}
    8000233e:	70a2                	ld	ra,40(sp)
    80002340:	7402                	ld	s0,32(sp)
    80002342:	64e2                	ld	s1,24(sp)
    80002344:	6942                	ld	s2,16(sp)
    80002346:	69a2                	ld	s3,8(sp)
    80002348:	6145                	add	sp,sp,48
    8000234a:	8082                	ret
                p->state = RUNNABLE;
    8000234c:	478d                	li	a5,3
    8000234e:	cc9c                	sw	a5,24(s1)
    80002350:	b7cd                	j	80002332 <kill+0x52>

0000000080002352 <setkilled>:

void setkilled(struct proc *p)
{
    80002352:	1101                	add	sp,sp,-32
    80002354:	ec06                	sd	ra,24(sp)
    80002356:	e822                	sd	s0,16(sp)
    80002358:	e426                	sd	s1,8(sp)
    8000235a:	1000                	add	s0,sp,32
    8000235c:	84aa                	mv	s1,a0
    acquire(&p->lock);
    8000235e:	fffff097          	auipc	ra,0xfffff
    80002362:	874080e7          	jalr	-1932(ra) # 80000bd2 <acquire>
    p->killed = 1;
    80002366:	4785                	li	a5,1
    80002368:	d49c                	sw	a5,40(s1)
    release(&p->lock);
    8000236a:	8526                	mv	a0,s1
    8000236c:	fffff097          	auipc	ra,0xfffff
    80002370:	91a080e7          	jalr	-1766(ra) # 80000c86 <release>
}
    80002374:	60e2                	ld	ra,24(sp)
    80002376:	6442                	ld	s0,16(sp)
    80002378:	64a2                	ld	s1,8(sp)
    8000237a:	6105                	add	sp,sp,32
    8000237c:	8082                	ret

000000008000237e <killed>:

int killed(struct proc *p)
{
    8000237e:	1101                	add	sp,sp,-32
    80002380:	ec06                	sd	ra,24(sp)
    80002382:	e822                	sd	s0,16(sp)
    80002384:	e426                	sd	s1,8(sp)
    80002386:	e04a                	sd	s2,0(sp)
    80002388:	1000                	add	s0,sp,32
    8000238a:	84aa                	mv	s1,a0
    int k;

    acquire(&p->lock);
    8000238c:	fffff097          	auipc	ra,0xfffff
    80002390:	846080e7          	jalr	-1978(ra) # 80000bd2 <acquire>
    k = p->killed;
    80002394:	0284a903          	lw	s2,40(s1)
    release(&p->lock);
    80002398:	8526                	mv	a0,s1
    8000239a:	fffff097          	auipc	ra,0xfffff
    8000239e:	8ec080e7          	jalr	-1812(ra) # 80000c86 <release>
    return k;
}
    800023a2:	854a                	mv	a0,s2
    800023a4:	60e2                	ld	ra,24(sp)
    800023a6:	6442                	ld	s0,16(sp)
    800023a8:	64a2                	ld	s1,8(sp)
    800023aa:	6902                	ld	s2,0(sp)
    800023ac:	6105                	add	sp,sp,32
    800023ae:	8082                	ret

00000000800023b0 <wait>:
{
    800023b0:	715d                	add	sp,sp,-80
    800023b2:	e486                	sd	ra,72(sp)
    800023b4:	e0a2                	sd	s0,64(sp)
    800023b6:	fc26                	sd	s1,56(sp)
    800023b8:	f84a                	sd	s2,48(sp)
    800023ba:	f44e                	sd	s3,40(sp)
    800023bc:	f052                	sd	s4,32(sp)
    800023be:	ec56                	sd	s5,24(sp)
    800023c0:	e85a                	sd	s6,16(sp)
    800023c2:	e45e                	sd	s7,8(sp)
    800023c4:	e062                	sd	s8,0(sp)
    800023c6:	0880                	add	s0,sp,80
    800023c8:	8b2a                	mv	s6,a0
    struct proc *p = myproc();
    800023ca:	fffff097          	auipc	ra,0xfffff
    800023ce:	5e4080e7          	jalr	1508(ra) # 800019ae <myproc>
    800023d2:	892a                	mv	s2,a0
    acquire(&wait_lock);
    800023d4:	0000e517          	auipc	a0,0xe
    800023d8:	7c450513          	add	a0,a0,1988 # 80010b98 <wait_lock>
    800023dc:	ffffe097          	auipc	ra,0xffffe
    800023e0:	7f6080e7          	jalr	2038(ra) # 80000bd2 <acquire>
        havekids = 0;
    800023e4:	4b81                	li	s7,0
                if (pp->state == ZOMBIE)
    800023e6:	4a15                	li	s4,5
                havekids = 1;
    800023e8:	4a85                	li	s5,1
        for (pp = proc; pp < &proc[NPROC]; pp++)
    800023ea:	00015997          	auipc	s3,0x15
    800023ee:	7c698993          	add	s3,s3,1990 # 80017bb0 <tickslock>
        sleep(p, &wait_lock); // DOC: wait-sleep
    800023f2:	0000ec17          	auipc	s8,0xe
    800023f6:	7a6c0c13          	add	s8,s8,1958 # 80010b98 <wait_lock>
    800023fa:	a0d1                	j	800024be <wait+0x10e>
                    pid = pp->pid;
    800023fc:	0304a983          	lw	s3,48(s1)
                    if (addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    80002400:	000b0e63          	beqz	s6,8000241c <wait+0x6c>
    80002404:	4691                	li	a3,4
    80002406:	02c48613          	add	a2,s1,44
    8000240a:	85da                	mv	a1,s6
    8000240c:	05093503          	ld	a0,80(s2)
    80002410:	fffff097          	auipc	ra,0xfffff
    80002414:	25e080e7          	jalr	606(ra) # 8000166e <copyout>
    80002418:	04054163          	bltz	a0,8000245a <wait+0xaa>
                    freeproc(pp);
    8000241c:	8526                	mv	a0,s1
    8000241e:	fffff097          	auipc	ra,0xfffff
    80002422:	742080e7          	jalr	1858(ra) # 80001b60 <freeproc>
                    release(&pp->lock);
    80002426:	8526                	mv	a0,s1
    80002428:	fffff097          	auipc	ra,0xfffff
    8000242c:	85e080e7          	jalr	-1954(ra) # 80000c86 <release>
                    release(&wait_lock);
    80002430:	0000e517          	auipc	a0,0xe
    80002434:	76850513          	add	a0,a0,1896 # 80010b98 <wait_lock>
    80002438:	fffff097          	auipc	ra,0xfffff
    8000243c:	84e080e7          	jalr	-1970(ra) # 80000c86 <release>
}
    80002440:	854e                	mv	a0,s3
    80002442:	60a6                	ld	ra,72(sp)
    80002444:	6406                	ld	s0,64(sp)
    80002446:	74e2                	ld	s1,56(sp)
    80002448:	7942                	ld	s2,48(sp)
    8000244a:	79a2                	ld	s3,40(sp)
    8000244c:	7a02                	ld	s4,32(sp)
    8000244e:	6ae2                	ld	s5,24(sp)
    80002450:	6b42                	ld	s6,16(sp)
    80002452:	6ba2                	ld	s7,8(sp)
    80002454:	6c02                	ld	s8,0(sp)
    80002456:	6161                	add	sp,sp,80
    80002458:	8082                	ret
                        release(&pp->lock);
    8000245a:	8526                	mv	a0,s1
    8000245c:	fffff097          	auipc	ra,0xfffff
    80002460:	82a080e7          	jalr	-2006(ra) # 80000c86 <release>
                        release(&wait_lock);
    80002464:	0000e517          	auipc	a0,0xe
    80002468:	73450513          	add	a0,a0,1844 # 80010b98 <wait_lock>
    8000246c:	fffff097          	auipc	ra,0xfffff
    80002470:	81a080e7          	jalr	-2022(ra) # 80000c86 <release>
                        return -1;
    80002474:	59fd                	li	s3,-1
    80002476:	b7e9                	j	80002440 <wait+0x90>
        for (pp = proc; pp < &proc[NPROC]; pp++)
    80002478:	1b048493          	add	s1,s1,432
    8000247c:	03348463          	beq	s1,s3,800024a4 <wait+0xf4>
            if (pp->parent == p)
    80002480:	7c9c                	ld	a5,56(s1)
    80002482:	ff279be3          	bne	a5,s2,80002478 <wait+0xc8>
                acquire(&pp->lock);
    80002486:	8526                	mv	a0,s1
    80002488:	ffffe097          	auipc	ra,0xffffe
    8000248c:	74a080e7          	jalr	1866(ra) # 80000bd2 <acquire>
                if (pp->state == ZOMBIE)
    80002490:	4c9c                	lw	a5,24(s1)
    80002492:	f74785e3          	beq	a5,s4,800023fc <wait+0x4c>
                release(&pp->lock);
    80002496:	8526                	mv	a0,s1
    80002498:	ffffe097          	auipc	ra,0xffffe
    8000249c:	7ee080e7          	jalr	2030(ra) # 80000c86 <release>
                havekids = 1;
    800024a0:	8756                	mv	a4,s5
    800024a2:	bfd9                	j	80002478 <wait+0xc8>
        if (!havekids || killed(p))
    800024a4:	c31d                	beqz	a4,800024ca <wait+0x11a>
    800024a6:	854a                	mv	a0,s2
    800024a8:	00000097          	auipc	ra,0x0
    800024ac:	ed6080e7          	jalr	-298(ra) # 8000237e <killed>
    800024b0:	ed09                	bnez	a0,800024ca <wait+0x11a>
        sleep(p, &wait_lock); // DOC: wait-sleep
    800024b2:	85e2                	mv	a1,s8
    800024b4:	854a                	mv	a0,s2
    800024b6:	00000097          	auipc	ra,0x0
    800024ba:	c14080e7          	jalr	-1004(ra) # 800020ca <sleep>
        havekids = 0;
    800024be:	875e                	mv	a4,s7
        for (pp = proc; pp < &proc[NPROC]; pp++)
    800024c0:	0000f497          	auipc	s1,0xf
    800024c4:	af048493          	add	s1,s1,-1296 # 80010fb0 <proc>
    800024c8:	bf65                	j	80002480 <wait+0xd0>
            release(&wait_lock);
    800024ca:	0000e517          	auipc	a0,0xe
    800024ce:	6ce50513          	add	a0,a0,1742 # 80010b98 <wait_lock>
    800024d2:	ffffe097          	auipc	ra,0xffffe
    800024d6:	7b4080e7          	jalr	1972(ra) # 80000c86 <release>
            return -1;
    800024da:	59fd                	li	s3,-1
    800024dc:	b795                	j	80002440 <wait+0x90>

00000000800024de <either_copyout>:

// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    800024de:	7179                	add	sp,sp,-48
    800024e0:	f406                	sd	ra,40(sp)
    800024e2:	f022                	sd	s0,32(sp)
    800024e4:	ec26                	sd	s1,24(sp)
    800024e6:	e84a                	sd	s2,16(sp)
    800024e8:	e44e                	sd	s3,8(sp)
    800024ea:	e052                	sd	s4,0(sp)
    800024ec:	1800                	add	s0,sp,48
    800024ee:	84aa                	mv	s1,a0
    800024f0:	892e                	mv	s2,a1
    800024f2:	89b2                	mv	s3,a2
    800024f4:	8a36                	mv	s4,a3
    struct proc *p = myproc();
    800024f6:	fffff097          	auipc	ra,0xfffff
    800024fa:	4b8080e7          	jalr	1208(ra) # 800019ae <myproc>
    if (user_dst)
    800024fe:	c08d                	beqz	s1,80002520 <either_copyout+0x42>
    {
        return copyout(p->pagetable, dst, src, len);
    80002500:	86d2                	mv	a3,s4
    80002502:	864e                	mv	a2,s3
    80002504:	85ca                	mv	a1,s2
    80002506:	6928                	ld	a0,80(a0)
    80002508:	fffff097          	auipc	ra,0xfffff
    8000250c:	166080e7          	jalr	358(ra) # 8000166e <copyout>
    else
    {
        memmove((char *)dst, src, len);
        return 0;
    }
}
    80002510:	70a2                	ld	ra,40(sp)
    80002512:	7402                	ld	s0,32(sp)
    80002514:	64e2                	ld	s1,24(sp)
    80002516:	6942                	ld	s2,16(sp)
    80002518:	69a2                	ld	s3,8(sp)
    8000251a:	6a02                	ld	s4,0(sp)
    8000251c:	6145                	add	sp,sp,48
    8000251e:	8082                	ret
        memmove((char *)dst, src, len);
    80002520:	000a061b          	sext.w	a2,s4
    80002524:	85ce                	mv	a1,s3
    80002526:	854a                	mv	a0,s2
    80002528:	fffff097          	auipc	ra,0xfffff
    8000252c:	802080e7          	jalr	-2046(ra) # 80000d2a <memmove>
        return 0;
    80002530:	8526                	mv	a0,s1
    80002532:	bff9                	j	80002510 <either_copyout+0x32>

0000000080002534 <either_copyin>:

// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    80002534:	7179                	add	sp,sp,-48
    80002536:	f406                	sd	ra,40(sp)
    80002538:	f022                	sd	s0,32(sp)
    8000253a:	ec26                	sd	s1,24(sp)
    8000253c:	e84a                	sd	s2,16(sp)
    8000253e:	e44e                	sd	s3,8(sp)
    80002540:	e052                	sd	s4,0(sp)
    80002542:	1800                	add	s0,sp,48
    80002544:	892a                	mv	s2,a0
    80002546:	84ae                	mv	s1,a1
    80002548:	89b2                	mv	s3,a2
    8000254a:	8a36                	mv	s4,a3
    struct proc *p = myproc();
    8000254c:	fffff097          	auipc	ra,0xfffff
    80002550:	462080e7          	jalr	1122(ra) # 800019ae <myproc>
    if (user_src)
    80002554:	c08d                	beqz	s1,80002576 <either_copyin+0x42>
    {
        return copyin(p->pagetable, dst, src, len);
    80002556:	86d2                	mv	a3,s4
    80002558:	864e                	mv	a2,s3
    8000255a:	85ca                	mv	a1,s2
    8000255c:	6928                	ld	a0,80(a0)
    8000255e:	fffff097          	auipc	ra,0xfffff
    80002562:	19c080e7          	jalr	412(ra) # 800016fa <copyin>
    else
    {
        memmove(dst, (char *)src, len);
        return 0;
    }
}
    80002566:	70a2                	ld	ra,40(sp)
    80002568:	7402                	ld	s0,32(sp)
    8000256a:	64e2                	ld	s1,24(sp)
    8000256c:	6942                	ld	s2,16(sp)
    8000256e:	69a2                	ld	s3,8(sp)
    80002570:	6a02                	ld	s4,0(sp)
    80002572:	6145                	add	sp,sp,48
    80002574:	8082                	ret
        memmove(dst, (char *)src, len);
    80002576:	000a061b          	sext.w	a2,s4
    8000257a:	85ce                	mv	a1,s3
    8000257c:	854a                	mv	a0,s2
    8000257e:	ffffe097          	auipc	ra,0xffffe
    80002582:	7ac080e7          	jalr	1964(ra) # 80000d2a <memmove>
        return 0;
    80002586:	8526                	mv	a0,s1
    80002588:	bff9                	j	80002566 <either_copyin+0x32>

000000008000258a <procdump>:

// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void procdump(void)
{
    8000258a:	715d                	add	sp,sp,-80
    8000258c:	e486                	sd	ra,72(sp)
    8000258e:	e0a2                	sd	s0,64(sp)
    80002590:	fc26                	sd	s1,56(sp)
    80002592:	f84a                	sd	s2,48(sp)
    80002594:	f44e                	sd	s3,40(sp)
    80002596:	f052                	sd	s4,32(sp)
    80002598:	ec56                	sd	s5,24(sp)
    8000259a:	e85a                	sd	s6,16(sp)
    8000259c:	e45e                	sd	s7,8(sp)
    8000259e:	e062                	sd	s8,0(sp)
    800025a0:	0880                	add	s0,sp,80
        [RUNNING] "run   ",
        [ZOMBIE] "zombie"};
    struct proc *p;
    char *state;

    printf("\n");
    800025a2:	00006517          	auipc	a0,0x6
    800025a6:	b2650513          	add	a0,a0,-1242 # 800080c8 <digits+0x88>
    800025aa:	ffffe097          	auipc	ra,0xffffe
    800025ae:	fdc080e7          	jalr	-36(ra) # 80000586 <printf>
    for (p = proc; p < &proc[NPROC]; p++)
    800025b2:	0000f497          	auipc	s1,0xf
    800025b6:	b5648493          	add	s1,s1,-1194 # 80011108 <proc+0x158>
    800025ba:	00015917          	auipc	s2,0x15
    800025be:	74e90913          	add	s2,s2,1870 # 80017d08 <bcache+0x140>
    {
        if (p->state == UNUSED)
            continue;
        if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800025c2:	4b95                	li	s7,5
            state = states[p->state];
        else
            state = "???";
    800025c4:	00006997          	auipc	s3,0x6
    800025c8:	cbc98993          	add	s3,s3,-836 # 80008280 <digits+0x240>
        printf("%d %d %s %s %d", ticks, p->pid, state, p->name, p->queue_number_current, p->entry_time);
    800025cc:	00006b17          	auipc	s6,0x6
    800025d0:	344b0b13          	add	s6,s6,836 # 80008910 <ticks>
    800025d4:	00006a97          	auipc	s5,0x6
    800025d8:	cb4a8a93          	add	s5,s5,-844 # 80008288 <digits+0x248>
        printf("\n");
    800025dc:	00006a17          	auipc	s4,0x6
    800025e0:	aeca0a13          	add	s4,s4,-1300 # 800080c8 <digits+0x88>
        if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800025e4:	00006c17          	auipc	s8,0x6
    800025e8:	cf4c0c13          	add	s8,s8,-780 # 800082d8 <states.0>
    800025ec:	a035                	j	80002618 <procdump+0x8e>
        printf("%d %d %s %s %d", ticks, p->pid, state, p->name, p->queue_number_current, p->entry_time);
    800025ee:	03c72803          	lw	a6,60(a4)
    800025f2:	4b3c                	lw	a5,80(a4)
    800025f4:	ed872603          	lw	a2,-296(a4)
    800025f8:	000b2583          	lw	a1,0(s6)
    800025fc:	8556                	mv	a0,s5
    800025fe:	ffffe097          	auipc	ra,0xffffe
    80002602:	f88080e7          	jalr	-120(ra) # 80000586 <printf>
        printf("\n");
    80002606:	8552                	mv	a0,s4
    80002608:	ffffe097          	auipc	ra,0xffffe
    8000260c:	f7e080e7          	jalr	-130(ra) # 80000586 <printf>
    for (p = proc; p < &proc[NPROC]; p++)
    80002610:	1b048493          	add	s1,s1,432
    80002614:	03248263          	beq	s1,s2,80002638 <procdump+0xae>
        if (p->state == UNUSED)
    80002618:	8726                	mv	a4,s1
    8000261a:	ec04a783          	lw	a5,-320(s1)
    8000261e:	dbed                	beqz	a5,80002610 <procdump+0x86>
            state = "???";
    80002620:	86ce                	mv	a3,s3
        if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002622:	fcfbe6e3          	bltu	s7,a5,800025ee <procdump+0x64>
    80002626:	02079693          	sll	a3,a5,0x20
    8000262a:	01d6d793          	srl	a5,a3,0x1d
    8000262e:	97e2                	add	a5,a5,s8
    80002630:	6394                	ld	a3,0(a5)
    80002632:	fed5                	bnez	a3,800025ee <procdump+0x64>
            state = "???";
    80002634:	86ce                	mv	a3,s3
    80002636:	bf65                	j	800025ee <procdump+0x64>
    }
}
    80002638:	60a6                	ld	ra,72(sp)
    8000263a:	6406                	ld	s0,64(sp)
    8000263c:	74e2                	ld	s1,56(sp)
    8000263e:	7942                	ld	s2,48(sp)
    80002640:	79a2                	ld	s3,40(sp)
    80002642:	7a02                	ld	s4,32(sp)
    80002644:	6ae2                	ld	s5,24(sp)
    80002646:	6b42                	ld	s6,16(sp)
    80002648:	6ba2                	ld	s7,8(sp)
    8000264a:	6c02                	ld	s8,0(sp)
    8000264c:	6161                	add	sp,sp,80
    8000264e:	8082                	ret

0000000080002650 <printtemp>:

void printtemp()
{
    80002650:	7139                	add	sp,sp,-64
    80002652:	fc06                	sd	ra,56(sp)
    80002654:	f822                	sd	s0,48(sp)
    80002656:	f426                	sd	s1,40(sp)
    80002658:	f04a                	sd	s2,32(sp)
    8000265a:	ec4e                	sd	s3,24(sp)
    8000265c:	e852                	sd	s4,16(sp)
    8000265e:	e456                	sd	s5,8(sp)
    80002660:	0080                	add	s0,sp,64
    struct proc *p;
    for (p = proc; p < &proc[NPROC]; p++)
    80002662:	0000f497          	auipc	s1,0xf
    80002666:	94e48493          	add	s1,s1,-1714 # 80010fb0 <proc>
    {
        if (p->state == UNUSED)
            continue;

        printf("%d %d %d", ticks, p->pid, p->queue_number_current);
    8000266a:	00006a97          	auipc	s5,0x6
    8000266e:	2a6a8a93          	add	s5,s5,678 # 80008910 <ticks>
    80002672:	00006a17          	auipc	s4,0x6
    80002676:	c26a0a13          	add	s4,s4,-986 # 80008298 <digits+0x258>
        printf("\n");
    8000267a:	00006997          	auipc	s3,0x6
    8000267e:	a4e98993          	add	s3,s3,-1458 # 800080c8 <digits+0x88>
    for (p = proc; p < &proc[NPROC]; p++)
    80002682:	00015917          	auipc	s2,0x15
    80002686:	52e90913          	add	s2,s2,1326 # 80017bb0 <tickslock>
    8000268a:	a029                	j	80002694 <printtemp+0x44>
    8000268c:	1b048493          	add	s1,s1,432
    80002690:	03248463          	beq	s1,s2,800026b8 <printtemp+0x68>
        if (p->state == UNUSED)
    80002694:	4c9c                	lw	a5,24(s1)
    80002696:	dbfd                	beqz	a5,8000268c <printtemp+0x3c>
        printf("%d %d %d", ticks, p->pid, p->queue_number_current);
    80002698:	1a84a683          	lw	a3,424(s1)
    8000269c:	5890                	lw	a2,48(s1)
    8000269e:	000aa583          	lw	a1,0(s5)
    800026a2:	8552                	mv	a0,s4
    800026a4:	ffffe097          	auipc	ra,0xffffe
    800026a8:	ee2080e7          	jalr	-286(ra) # 80000586 <printf>
        printf("\n");
    800026ac:	854e                	mv	a0,s3
    800026ae:	ffffe097          	auipc	ra,0xffffe
    800026b2:	ed8080e7          	jalr	-296(ra) # 80000586 <printf>
    800026b6:	bfd9                	j	8000268c <printtemp+0x3c>
    }
}
    800026b8:	70e2                	ld	ra,56(sp)
    800026ba:	7442                	ld	s0,48(sp)
    800026bc:	74a2                	ld	s1,40(sp)
    800026be:	7902                	ld	s2,32(sp)
    800026c0:	69e2                	ld	s3,24(sp)
    800026c2:	6a42                	ld	s4,16(sp)
    800026c4:	6aa2                	ld	s5,8(sp)
    800026c6:	6121                	add	sp,sp,64
    800026c8:	8082                	ret

00000000800026ca <waitx>:

// waitx
int waitx(uint64 addr, uint *wtime, uint *rtime)
{
    800026ca:	711d                	add	sp,sp,-96
    800026cc:	ec86                	sd	ra,88(sp)
    800026ce:	e8a2                	sd	s0,80(sp)
    800026d0:	e4a6                	sd	s1,72(sp)
    800026d2:	e0ca                	sd	s2,64(sp)
    800026d4:	fc4e                	sd	s3,56(sp)
    800026d6:	f852                	sd	s4,48(sp)
    800026d8:	f456                	sd	s5,40(sp)
    800026da:	f05a                	sd	s6,32(sp)
    800026dc:	ec5e                	sd	s7,24(sp)
    800026de:	e862                	sd	s8,16(sp)
    800026e0:	e466                	sd	s9,8(sp)
    800026e2:	e06a                	sd	s10,0(sp)
    800026e4:	1080                	add	s0,sp,96
    800026e6:	8b2a                	mv	s6,a0
    800026e8:	8bae                	mv	s7,a1
    800026ea:	8c32                	mv	s8,a2
    struct proc *np;
    int havekids, pid;
    struct proc *p = myproc();
    800026ec:	fffff097          	auipc	ra,0xfffff
    800026f0:	2c2080e7          	jalr	706(ra) # 800019ae <myproc>
    800026f4:	892a                	mv	s2,a0

    acquire(&wait_lock);
    800026f6:	0000e517          	auipc	a0,0xe
    800026fa:	4a250513          	add	a0,a0,1186 # 80010b98 <wait_lock>
    800026fe:	ffffe097          	auipc	ra,0xffffe
    80002702:	4d4080e7          	jalr	1236(ra) # 80000bd2 <acquire>

    for (;;)
    {
        // Scan through table looking for exited children.
        havekids = 0;
    80002706:	4c81                	li	s9,0
            {
                // make sure the child isn't still in exit() or swtch().
                acquire(&np->lock);

                havekids = 1;
                if (np->state == ZOMBIE)
    80002708:	4a15                	li	s4,5
                havekids = 1;
    8000270a:	4a85                	li	s5,1
        for (np = proc; np < &proc[NPROC]; np++)
    8000270c:	00015997          	auipc	s3,0x15
    80002710:	4a498993          	add	s3,s3,1188 # 80017bb0 <tickslock>
            release(&wait_lock);
            return -1;
        }

        // Wait for a child to exit.
        sleep(p, &wait_lock); // DOC: wait-sleep
    80002714:	0000ed17          	auipc	s10,0xe
    80002718:	484d0d13          	add	s10,s10,1156 # 80010b98 <wait_lock>
    8000271c:	a8e9                	j	800027f6 <waitx+0x12c>
                    pid = np->pid;
    8000271e:	0304a983          	lw	s3,48(s1)
                    *rtime = np->rtime;
    80002722:	1684a783          	lw	a5,360(s1)
    80002726:	00fc2023          	sw	a5,0(s8)
                    *wtime = np->etime - np->ctime - np->rtime;
    8000272a:	16c4a703          	lw	a4,364(s1)
    8000272e:	9f3d                	addw	a4,a4,a5
    80002730:	1704a783          	lw	a5,368(s1)
    80002734:	9f99                	subw	a5,a5,a4
    80002736:	00fba023          	sw	a5,0(s7) # fffffffffffff000 <end+0xffffffff7ffdc070>
                    if (addr != 0 && copyout(p->pagetable, addr, (char *)&np->xstate,
    8000273a:	000b0e63          	beqz	s6,80002756 <waitx+0x8c>
    8000273e:	4691                	li	a3,4
    80002740:	02c48613          	add	a2,s1,44
    80002744:	85da                	mv	a1,s6
    80002746:	05093503          	ld	a0,80(s2)
    8000274a:	fffff097          	auipc	ra,0xfffff
    8000274e:	f24080e7          	jalr	-220(ra) # 8000166e <copyout>
    80002752:	04054363          	bltz	a0,80002798 <waitx+0xce>
                    freeproc(np);
    80002756:	8526                	mv	a0,s1
    80002758:	fffff097          	auipc	ra,0xfffff
    8000275c:	408080e7          	jalr	1032(ra) # 80001b60 <freeproc>
                    release(&np->lock);
    80002760:	8526                	mv	a0,s1
    80002762:	ffffe097          	auipc	ra,0xffffe
    80002766:	524080e7          	jalr	1316(ra) # 80000c86 <release>
                    release(&wait_lock);
    8000276a:	0000e517          	auipc	a0,0xe
    8000276e:	42e50513          	add	a0,a0,1070 # 80010b98 <wait_lock>
    80002772:	ffffe097          	auipc	ra,0xffffe
    80002776:	514080e7          	jalr	1300(ra) # 80000c86 <release>
    }
}
    8000277a:	854e                	mv	a0,s3
    8000277c:	60e6                	ld	ra,88(sp)
    8000277e:	6446                	ld	s0,80(sp)
    80002780:	64a6                	ld	s1,72(sp)
    80002782:	6906                	ld	s2,64(sp)
    80002784:	79e2                	ld	s3,56(sp)
    80002786:	7a42                	ld	s4,48(sp)
    80002788:	7aa2                	ld	s5,40(sp)
    8000278a:	7b02                	ld	s6,32(sp)
    8000278c:	6be2                	ld	s7,24(sp)
    8000278e:	6c42                	ld	s8,16(sp)
    80002790:	6ca2                	ld	s9,8(sp)
    80002792:	6d02                	ld	s10,0(sp)
    80002794:	6125                	add	sp,sp,96
    80002796:	8082                	ret
                        release(&np->lock);
    80002798:	8526                	mv	a0,s1
    8000279a:	ffffe097          	auipc	ra,0xffffe
    8000279e:	4ec080e7          	jalr	1260(ra) # 80000c86 <release>
                        release(&wait_lock);
    800027a2:	0000e517          	auipc	a0,0xe
    800027a6:	3f650513          	add	a0,a0,1014 # 80010b98 <wait_lock>
    800027aa:	ffffe097          	auipc	ra,0xffffe
    800027ae:	4dc080e7          	jalr	1244(ra) # 80000c86 <release>
                        return -1;
    800027b2:	59fd                	li	s3,-1
    800027b4:	b7d9                	j	8000277a <waitx+0xb0>
        for (np = proc; np < &proc[NPROC]; np++)
    800027b6:	1b048493          	add	s1,s1,432
    800027ba:	03348463          	beq	s1,s3,800027e2 <waitx+0x118>
            if (np->parent == p)
    800027be:	7c9c                	ld	a5,56(s1)
    800027c0:	ff279be3          	bne	a5,s2,800027b6 <waitx+0xec>
                acquire(&np->lock);
    800027c4:	8526                	mv	a0,s1
    800027c6:	ffffe097          	auipc	ra,0xffffe
    800027ca:	40c080e7          	jalr	1036(ra) # 80000bd2 <acquire>
                if (np->state == ZOMBIE)
    800027ce:	4c9c                	lw	a5,24(s1)
    800027d0:	f54787e3          	beq	a5,s4,8000271e <waitx+0x54>
                release(&np->lock);
    800027d4:	8526                	mv	a0,s1
    800027d6:	ffffe097          	auipc	ra,0xffffe
    800027da:	4b0080e7          	jalr	1200(ra) # 80000c86 <release>
                havekids = 1;
    800027de:	8756                	mv	a4,s5
    800027e0:	bfd9                	j	800027b6 <waitx+0xec>
        if (!havekids || p->killed)
    800027e2:	c305                	beqz	a4,80002802 <waitx+0x138>
    800027e4:	02892783          	lw	a5,40(s2)
    800027e8:	ef89                	bnez	a5,80002802 <waitx+0x138>
        sleep(p, &wait_lock); // DOC: wait-sleep
    800027ea:	85ea                	mv	a1,s10
    800027ec:	854a                	mv	a0,s2
    800027ee:	00000097          	auipc	ra,0x0
    800027f2:	8dc080e7          	jalr	-1828(ra) # 800020ca <sleep>
        havekids = 0;
    800027f6:	8766                	mv	a4,s9
        for (np = proc; np < &proc[NPROC]; np++)
    800027f8:	0000e497          	auipc	s1,0xe
    800027fc:	7b848493          	add	s1,s1,1976 # 80010fb0 <proc>
    80002800:	bf7d                	j	800027be <waitx+0xf4>
            release(&wait_lock);
    80002802:	0000e517          	auipc	a0,0xe
    80002806:	39650513          	add	a0,a0,918 # 80010b98 <wait_lock>
    8000280a:	ffffe097          	auipc	ra,0xffffe
    8000280e:	47c080e7          	jalr	1148(ra) # 80000c86 <release>
            return -1;
    80002812:	59fd                	li	s3,-1
    80002814:	b79d                	j	8000277a <waitx+0xb0>

0000000080002816 <update_time>:

void update_time()
{
    80002816:	7179                	add	sp,sp,-48
    80002818:	f406                	sd	ra,40(sp)
    8000281a:	f022                	sd	s0,32(sp)
    8000281c:	ec26                	sd	s1,24(sp)
    8000281e:	e84a                	sd	s2,16(sp)
    80002820:	e44e                	sd	s3,8(sp)
    80002822:	1800                	add	s0,sp,48
    struct proc *p;
    for (p = proc; p < &proc[NPROC]; p++)
    80002824:	0000e497          	auipc	s1,0xe
    80002828:	78c48493          	add	s1,s1,1932 # 80010fb0 <proc>
    {
        acquire(&p->lock);
        if (p->state == RUNNING)
    8000282c:	4991                	li	s3,4
    for (p = proc; p < &proc[NPROC]; p++)
    8000282e:	00015917          	auipc	s2,0x15
    80002832:	38290913          	add	s2,s2,898 # 80017bb0 <tickslock>
    80002836:	a811                	j	8000284a <update_time+0x34>
        {
            p->rtime++;
        }
        release(&p->lock);
    80002838:	8526                	mv	a0,s1
    8000283a:	ffffe097          	auipc	ra,0xffffe
    8000283e:	44c080e7          	jalr	1100(ra) # 80000c86 <release>
    for (p = proc; p < &proc[NPROC]; p++)
    80002842:	1b048493          	add	s1,s1,432
    80002846:	03248063          	beq	s1,s2,80002866 <update_time+0x50>
        acquire(&p->lock);
    8000284a:	8526                	mv	a0,s1
    8000284c:	ffffe097          	auipc	ra,0xffffe
    80002850:	386080e7          	jalr	902(ra) # 80000bd2 <acquire>
        if (p->state == RUNNING)
    80002854:	4c9c                	lw	a5,24(s1)
    80002856:	ff3791e3          	bne	a5,s3,80002838 <update_time+0x22>
            p->rtime++;
    8000285a:	1684a783          	lw	a5,360(s1)
    8000285e:	2785                	addw	a5,a5,1
    80002860:	16f4a423          	sw	a5,360(s1)
    80002864:	bfd1                	j	80002838 <update_time+0x22>
    }
    80002866:	70a2                	ld	ra,40(sp)
    80002868:	7402                	ld	s0,32(sp)
    8000286a:	64e2                	ld	s1,24(sp)
    8000286c:	6942                	ld	s2,16(sp)
    8000286e:	69a2                	ld	s3,8(sp)
    80002870:	6145                	add	sp,sp,48
    80002872:	8082                	ret

0000000080002874 <swtch>:
    80002874:	00153023          	sd	ra,0(a0)
    80002878:	00253423          	sd	sp,8(a0)
    8000287c:	e900                	sd	s0,16(a0)
    8000287e:	ed04                	sd	s1,24(a0)
    80002880:	03253023          	sd	s2,32(a0)
    80002884:	03353423          	sd	s3,40(a0)
    80002888:	03453823          	sd	s4,48(a0)
    8000288c:	03553c23          	sd	s5,56(a0)
    80002890:	05653023          	sd	s6,64(a0)
    80002894:	05753423          	sd	s7,72(a0)
    80002898:	05853823          	sd	s8,80(a0)
    8000289c:	05953c23          	sd	s9,88(a0)
    800028a0:	07a53023          	sd	s10,96(a0)
    800028a4:	07b53423          	sd	s11,104(a0)
    800028a8:	0005b083          	ld	ra,0(a1)
    800028ac:	0085b103          	ld	sp,8(a1)
    800028b0:	6980                	ld	s0,16(a1)
    800028b2:	6d84                	ld	s1,24(a1)
    800028b4:	0205b903          	ld	s2,32(a1)
    800028b8:	0285b983          	ld	s3,40(a1)
    800028bc:	0305ba03          	ld	s4,48(a1)
    800028c0:	0385ba83          	ld	s5,56(a1)
    800028c4:	0405bb03          	ld	s6,64(a1)
    800028c8:	0485bb83          	ld	s7,72(a1)
    800028cc:	0505bc03          	ld	s8,80(a1)
    800028d0:	0585bc83          	ld	s9,88(a1)
    800028d4:	0605bd03          	ld	s10,96(a1)
    800028d8:	0685bd83          	ld	s11,104(a1)
    800028dc:	8082                	ret

00000000800028de <trapinit>:
void kernelvec();

extern int devintr();

void trapinit(void)
{
    800028de:	1141                	add	sp,sp,-16
    800028e0:	e406                	sd	ra,8(sp)
    800028e2:	e022                	sd	s0,0(sp)
    800028e4:	0800                	add	s0,sp,16
    initlock(&tickslock, "time");
    800028e6:	00006597          	auipc	a1,0x6
    800028ea:	a2258593          	add	a1,a1,-1502 # 80008308 <states.0+0x30>
    800028ee:	00015517          	auipc	a0,0x15
    800028f2:	2c250513          	add	a0,a0,706 # 80017bb0 <tickslock>
    800028f6:	ffffe097          	auipc	ra,0xffffe
    800028fa:	24c080e7          	jalr	588(ra) # 80000b42 <initlock>
}
    800028fe:	60a2                	ld	ra,8(sp)
    80002900:	6402                	ld	s0,0(sp)
    80002902:	0141                	add	sp,sp,16
    80002904:	8082                	ret

0000000080002906 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void trapinithart(void)
{
    80002906:	1141                	add	sp,sp,-16
    80002908:	e422                	sd	s0,8(sp)
    8000290a:	0800                	add	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    8000290c:	00003797          	auipc	a5,0x3
    80002910:	69478793          	add	a5,a5,1684 # 80005fa0 <kernelvec>
    80002914:	10579073          	csrw	stvec,a5
    w_stvec((uint64)kernelvec);
}
    80002918:	6422                	ld	s0,8(sp)
    8000291a:	0141                	add	sp,sp,16
    8000291c:	8082                	ret

000000008000291e <usertrapret>:

//
// return to user space
//
void usertrapret(void)
{
    8000291e:	1141                	add	sp,sp,-16
    80002920:	e406                	sd	ra,8(sp)
    80002922:	e022                	sd	s0,0(sp)
    80002924:	0800                	add	s0,sp,16
    struct proc *p = myproc();
    80002926:	fffff097          	auipc	ra,0xfffff
    8000292a:	088080e7          	jalr	136(ra) # 800019ae <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000292e:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80002932:	9bf5                	and	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002934:	10079073          	csrw	sstatus,a5
    // kerneltrap() to usertrap(), so turn off interrupts until
    // we're back in user space, where usertrap() is correct.
    intr_off();

    // send syscalls, interrupts, and exceptions to uservec in trampoline.S
    uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80002938:	00004697          	auipc	a3,0x4
    8000293c:	6c868693          	add	a3,a3,1736 # 80007000 <_trampoline>
    80002940:	00004717          	auipc	a4,0x4
    80002944:	6c070713          	add	a4,a4,1728 # 80007000 <_trampoline>
    80002948:	8f15                	sub	a4,a4,a3
    8000294a:	040007b7          	lui	a5,0x4000
    8000294e:	17fd                	add	a5,a5,-1 # 3ffffff <_entry-0x7c000001>
    80002950:	07b2                	sll	a5,a5,0xc
    80002952:	973e                	add	a4,a4,a5
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002954:	10571073          	csrw	stvec,a4
    w_stvec(trampoline_uservec);

    // set up trapframe values that uservec will need when
    // the process next traps into the kernel.
    p->trapframe->kernel_satp = r_satp();         // kernel page table
    80002958:	6d38                	ld	a4,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    8000295a:	18002673          	csrr	a2,satp
    8000295e:	e310                	sd	a2,0(a4)
    p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80002960:	6d30                	ld	a2,88(a0)
    80002962:	6138                	ld	a4,64(a0)
    80002964:	6585                	lui	a1,0x1
    80002966:	972e                	add	a4,a4,a1
    80002968:	e618                	sd	a4,8(a2)
    p->trapframe->kernel_trap = (uint64)usertrap;
    8000296a:	6d38                	ld	a4,88(a0)
    8000296c:	00000617          	auipc	a2,0x0
    80002970:	14260613          	add	a2,a2,322 # 80002aae <usertrap>
    80002974:	eb10                	sd	a2,16(a4)
    p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    80002976:	6d38                	ld	a4,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    80002978:	8612                	mv	a2,tp
    8000297a:	f310                	sd	a2,32(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000297c:	10002773          	csrr	a4,sstatus
    // set up the registers that trampoline.S's sret will use
    // to get to user space.

    // set S Previous Privilege mode to User.
    unsigned long x = r_sstatus();
    x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80002980:	eff77713          	and	a4,a4,-257
    x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002984:	02076713          	or	a4,a4,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002988:	10071073          	csrw	sstatus,a4
    w_sstatus(x);

    // set S Exception Program Counter to the saved user pc.
    w_sepc(p->trapframe->epc);
    8000298c:	6d38                	ld	a4,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    8000298e:	6f18                	ld	a4,24(a4)
    80002990:	14171073          	csrw	sepc,a4

    // tell trampoline.S the user page table to switch to.
    uint64 satp = MAKE_SATP(p->pagetable);
    80002994:	6928                	ld	a0,80(a0)
    80002996:	8131                	srl	a0,a0,0xc

    // jump to userret in trampoline.S at the top of memory, which
    // switches to the user page table, restores user registers,
    // and switches to user mode with sret.
    uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80002998:	00004717          	auipc	a4,0x4
    8000299c:	70470713          	add	a4,a4,1796 # 8000709c <userret>
    800029a0:	8f15                	sub	a4,a4,a3
    800029a2:	97ba                	add	a5,a5,a4
    ((void (*)(uint64))trampoline_userret)(satp);
    800029a4:	577d                	li	a4,-1
    800029a6:	177e                	sll	a4,a4,0x3f
    800029a8:	8d59                	or	a0,a0,a4
    800029aa:	9782                	jalr	a5
}
    800029ac:	60a2                	ld	ra,8(sp)
    800029ae:	6402                	ld	s0,0(sp)
    800029b0:	0141                	add	sp,sp,16
    800029b2:	8082                	ret

00000000800029b4 <clockintr>:
    w_sepc(sepc);
    w_sstatus(sstatus);
}

void clockintr()
{
    800029b4:	1101                	add	sp,sp,-32
    800029b6:	ec06                	sd	ra,24(sp)
    800029b8:	e822                	sd	s0,16(sp)
    800029ba:	e426                	sd	s1,8(sp)
    800029bc:	e04a                	sd	s2,0(sp)
    800029be:	1000                	add	s0,sp,32
    acquire(&tickslock);
    800029c0:	00015917          	auipc	s2,0x15
    800029c4:	1f090913          	add	s2,s2,496 # 80017bb0 <tickslock>
    800029c8:	854a                	mv	a0,s2
    800029ca:	ffffe097          	auipc	ra,0xffffe
    800029ce:	208080e7          	jalr	520(ra) # 80000bd2 <acquire>
    ticks++;
    800029d2:	00006497          	auipc	s1,0x6
    800029d6:	f3e48493          	add	s1,s1,-194 # 80008910 <ticks>
    800029da:	409c                	lw	a5,0(s1)
    800029dc:	2785                	addw	a5,a5,1
    800029de:	c09c                	sw	a5,0(s1)
    update_time();
    800029e0:	00000097          	auipc	ra,0x0
    800029e4:	e36080e7          	jalr	-458(ra) # 80002816 <update_time>
    //   // {
    //   //   p->wtime++;
    //   // }
    //   release(&p->lock);
    // }
    wakeup(&ticks);
    800029e8:	8526                	mv	a0,s1
    800029ea:	fffff097          	auipc	ra,0xfffff
    800029ee:	744080e7          	jalr	1860(ra) # 8000212e <wakeup>
    release(&tickslock);
    800029f2:	854a                	mv	a0,s2
    800029f4:	ffffe097          	auipc	ra,0xffffe
    800029f8:	292080e7          	jalr	658(ra) # 80000c86 <release>
}
    800029fc:	60e2                	ld	ra,24(sp)
    800029fe:	6442                	ld	s0,16(sp)
    80002a00:	64a2                	ld	s1,8(sp)
    80002a02:	6902                	ld	s2,0(sp)
    80002a04:	6105                	add	sp,sp,32
    80002a06:	8082                	ret

0000000080002a08 <devintr>:
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002a08:	142027f3          	csrr	a5,scause

        return 2;
    }
    else
    {
        return 0;
    80002a0c:	4501                	li	a0,0
    if ((scause & 0x8000000000000000L) &&
    80002a0e:	0807df63          	bgez	a5,80002aac <devintr+0xa4>
{
    80002a12:	1101                	add	sp,sp,-32
    80002a14:	ec06                	sd	ra,24(sp)
    80002a16:	e822                	sd	s0,16(sp)
    80002a18:	e426                	sd	s1,8(sp)
    80002a1a:	1000                	add	s0,sp,32
        (scause & 0xff) == 9)
    80002a1c:	0ff7f713          	zext.b	a4,a5
    if ((scause & 0x8000000000000000L) &&
    80002a20:	46a5                	li	a3,9
    80002a22:	00d70d63          	beq	a4,a3,80002a3c <devintr+0x34>
    else if (scause == 0x8000000000000001L)
    80002a26:	577d                	li	a4,-1
    80002a28:	177e                	sll	a4,a4,0x3f
    80002a2a:	0705                	add	a4,a4,1
        return 0;
    80002a2c:	4501                	li	a0,0
    else if (scause == 0x8000000000000001L)
    80002a2e:	04e78e63          	beq	a5,a4,80002a8a <devintr+0x82>
    }
}
    80002a32:	60e2                	ld	ra,24(sp)
    80002a34:	6442                	ld	s0,16(sp)
    80002a36:	64a2                	ld	s1,8(sp)
    80002a38:	6105                	add	sp,sp,32
    80002a3a:	8082                	ret
        int irq = plic_claim();
    80002a3c:	00003097          	auipc	ra,0x3
    80002a40:	66c080e7          	jalr	1644(ra) # 800060a8 <plic_claim>
    80002a44:	84aa                	mv	s1,a0
        if (irq == UART0_IRQ)
    80002a46:	47a9                	li	a5,10
    80002a48:	02f50763          	beq	a0,a5,80002a76 <devintr+0x6e>
        else if (irq == VIRTIO0_IRQ)
    80002a4c:	4785                	li	a5,1
    80002a4e:	02f50963          	beq	a0,a5,80002a80 <devintr+0x78>
        return 1;
    80002a52:	4505                	li	a0,1
        else if (irq)
    80002a54:	dcf9                	beqz	s1,80002a32 <devintr+0x2a>
            printf("unexpected interrupt irq=%d\n", irq);
    80002a56:	85a6                	mv	a1,s1
    80002a58:	00006517          	auipc	a0,0x6
    80002a5c:	8b850513          	add	a0,a0,-1864 # 80008310 <states.0+0x38>
    80002a60:	ffffe097          	auipc	ra,0xffffe
    80002a64:	b26080e7          	jalr	-1242(ra) # 80000586 <printf>
            plic_complete(irq);
    80002a68:	8526                	mv	a0,s1
    80002a6a:	00003097          	auipc	ra,0x3
    80002a6e:	662080e7          	jalr	1634(ra) # 800060cc <plic_complete>
        return 1;
    80002a72:	4505                	li	a0,1
    80002a74:	bf7d                	j	80002a32 <devintr+0x2a>
            uartintr();
    80002a76:	ffffe097          	auipc	ra,0xffffe
    80002a7a:	f1e080e7          	jalr	-226(ra) # 80000994 <uartintr>
        if (irq)
    80002a7e:	b7ed                	j	80002a68 <devintr+0x60>
            virtio_disk_intr();
    80002a80:	00004097          	auipc	ra,0x4
    80002a84:	b12080e7          	jalr	-1262(ra) # 80006592 <virtio_disk_intr>
        if (irq)
    80002a88:	b7c5                	j	80002a68 <devintr+0x60>
        if (cpuid() == 0)
    80002a8a:	fffff097          	auipc	ra,0xfffff
    80002a8e:	ef8080e7          	jalr	-264(ra) # 80001982 <cpuid>
    80002a92:	c901                	beqz	a0,80002aa2 <devintr+0x9a>
  asm volatile("csrr %0, sip" : "=r" (x) );
    80002a94:	144027f3          	csrr	a5,sip
        w_sip(r_sip() & ~2);
    80002a98:	9bf5                	and	a5,a5,-3
  asm volatile("csrw sip, %0" : : "r" (x));
    80002a9a:	14479073          	csrw	sip,a5
        return 2;
    80002a9e:	4509                	li	a0,2
    80002aa0:	bf49                	j	80002a32 <devintr+0x2a>
            clockintr();
    80002aa2:	00000097          	auipc	ra,0x0
    80002aa6:	f12080e7          	jalr	-238(ra) # 800029b4 <clockintr>
    80002aaa:	b7ed                	j	80002a94 <devintr+0x8c>
}
    80002aac:	8082                	ret

0000000080002aae <usertrap>:
{
    80002aae:	1101                	add	sp,sp,-32
    80002ab0:	ec06                	sd	ra,24(sp)
    80002ab2:	e822                	sd	s0,16(sp)
    80002ab4:	e426                	sd	s1,8(sp)
    80002ab6:	e04a                	sd	s2,0(sp)
    80002ab8:	1000                	add	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002aba:	100027f3          	csrr	a5,sstatus
    if ((r_sstatus() & SSTATUS_SPP) != 0)
    80002abe:	1007f793          	and	a5,a5,256
    80002ac2:	e3b1                	bnez	a5,80002b06 <usertrap+0x58>
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002ac4:	00003797          	auipc	a5,0x3
    80002ac8:	4dc78793          	add	a5,a5,1244 # 80005fa0 <kernelvec>
    80002acc:	10579073          	csrw	stvec,a5
    struct proc *p = myproc();
    80002ad0:	fffff097          	auipc	ra,0xfffff
    80002ad4:	ede080e7          	jalr	-290(ra) # 800019ae <myproc>
    80002ad8:	84aa                	mv	s1,a0
    p->trapframe->epc = r_sepc();
    80002ada:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002adc:	14102773          	csrr	a4,sepc
    80002ae0:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002ae2:	14202773          	csrr	a4,scause
    if (r_scause() == 8)
    80002ae6:	47a1                	li	a5,8
    80002ae8:	02f70763          	beq	a4,a5,80002b16 <usertrap+0x68>
    else if ((which_dev = devintr()) != 0)
    80002aec:	00000097          	auipc	ra,0x0
    80002af0:	f1c080e7          	jalr	-228(ra) # 80002a08 <devintr>
    80002af4:	892a                	mv	s2,a0
    80002af6:	c92d                	beqz	a0,80002b68 <usertrap+0xba>
    if (killed(p))
    80002af8:	8526                	mv	a0,s1
    80002afa:	00000097          	auipc	ra,0x0
    80002afe:	884080e7          	jalr	-1916(ra) # 8000237e <killed>
    80002b02:	c555                	beqz	a0,80002bae <usertrap+0x100>
    80002b04:	a045                	j	80002ba4 <usertrap+0xf6>
        panic("usertrap: not from user mode");
    80002b06:	00006517          	auipc	a0,0x6
    80002b0a:	82a50513          	add	a0,a0,-2006 # 80008330 <states.0+0x58>
    80002b0e:	ffffe097          	auipc	ra,0xffffe
    80002b12:	a2e080e7          	jalr	-1490(ra) # 8000053c <panic>
        if (killed(p))
    80002b16:	00000097          	auipc	ra,0x0
    80002b1a:	868080e7          	jalr	-1944(ra) # 8000237e <killed>
    80002b1e:	ed1d                	bnez	a0,80002b5c <usertrap+0xae>
        p->trapframe->epc += 4;
    80002b20:	6cb8                	ld	a4,88(s1)
    80002b22:	6f1c                	ld	a5,24(a4)
    80002b24:	0791                	add	a5,a5,4
    80002b26:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002b28:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80002b2c:	0027e793          	or	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002b30:	10079073          	csrw	sstatus,a5
        syscall();
    80002b34:	00000097          	auipc	ra,0x0
    80002b38:	330080e7          	jalr	816(ra) # 80002e64 <syscall>
    if (killed(p))
    80002b3c:	8526                	mv	a0,s1
    80002b3e:	00000097          	auipc	ra,0x0
    80002b42:	840080e7          	jalr	-1984(ra) # 8000237e <killed>
    80002b46:	ed31                	bnez	a0,80002ba2 <usertrap+0xf4>
    usertrapret();
    80002b48:	00000097          	auipc	ra,0x0
    80002b4c:	dd6080e7          	jalr	-554(ra) # 8000291e <usertrapret>
}
    80002b50:	60e2                	ld	ra,24(sp)
    80002b52:	6442                	ld	s0,16(sp)
    80002b54:	64a2                	ld	s1,8(sp)
    80002b56:	6902                	ld	s2,0(sp)
    80002b58:	6105                	add	sp,sp,32
    80002b5a:	8082                	ret
            exit(-1);
    80002b5c:	557d                	li	a0,-1
    80002b5e:	fffff097          	auipc	ra,0xfffff
    80002b62:	6a0080e7          	jalr	1696(ra) # 800021fe <exit>
    80002b66:	bf6d                	j	80002b20 <usertrap+0x72>
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002b68:	142025f3          	csrr	a1,scause
        printf("usertrap(): unexpected scause %p pid=%d\n", r_scause(), p->pid);
    80002b6c:	5890                	lw	a2,48(s1)
    80002b6e:	00005517          	auipc	a0,0x5
    80002b72:	7e250513          	add	a0,a0,2018 # 80008350 <states.0+0x78>
    80002b76:	ffffe097          	auipc	ra,0xffffe
    80002b7a:	a10080e7          	jalr	-1520(ra) # 80000586 <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002b7e:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002b82:	14302673          	csrr	a2,stval
        printf("            sepc=%p stval=%p\n", r_sepc(), r_stval());
    80002b86:	00005517          	auipc	a0,0x5
    80002b8a:	7fa50513          	add	a0,a0,2042 # 80008380 <states.0+0xa8>
    80002b8e:	ffffe097          	auipc	ra,0xffffe
    80002b92:	9f8080e7          	jalr	-1544(ra) # 80000586 <printf>
        setkilled(p);
    80002b96:	8526                	mv	a0,s1
    80002b98:	fffff097          	auipc	ra,0xfffff
    80002b9c:	7ba080e7          	jalr	1978(ra) # 80002352 <setkilled>
    80002ba0:	bf71                	j	80002b3c <usertrap+0x8e>
    if (killed(p))
    80002ba2:	4901                	li	s2,0
        exit(-1);
    80002ba4:	557d                	li	a0,-1
    80002ba6:	fffff097          	auipc	ra,0xfffff
    80002baa:	658080e7          	jalr	1624(ra) # 800021fe <exit>
    if (which_dev == 2)
    80002bae:	4789                	li	a5,2
    80002bb0:	f8f91ce3          	bne	s2,a5,80002b48 <usertrap+0x9a>
        p->tick_till++;
    80002bb4:	1904a783          	lw	a5,400(s1)
    80002bb8:	2785                	addw	a5,a5,1
    80002bba:	0007871b          	sext.w	a4,a5
    80002bbe:	18f4a823          	sw	a5,400(s1)
        if (!p->bool_sigalarm && p->interval && p->tick_till >= p->interval)
    80002bc2:	1744a783          	lw	a5,372(s1)
    80002bc6:	e7a9                	bnez	a5,80002c10 <usertrap+0x162>
    80002bc8:	1784a783          	lw	a5,376(s1)
    80002bcc:	c3b1                	beqz	a5,80002c10 <usertrap+0x162>
    80002bce:	04f74163          	blt	a4,a5,80002c10 <usertrap+0x162>
        p->bool_sigalarm = 1;
    80002bd2:	4785                	li	a5,1
    80002bd4:	16f4aa23          	sw	a5,372(s1)
        p->tick_till = 0;
    80002bd8:	1804a823          	sw	zero,400(s1)
        *(p->new_tf) = *(p->trapframe);
    80002bdc:	6cb4                	ld	a3,88(s1)
    80002bde:	87b6                	mv	a5,a3
    80002be0:	1884b703          	ld	a4,392(s1)
    80002be4:	12068693          	add	a3,a3,288
    80002be8:	0007b803          	ld	a6,0(a5)
    80002bec:	6788                	ld	a0,8(a5)
    80002bee:	6b8c                	ld	a1,16(a5)
    80002bf0:	6f90                	ld	a2,24(a5)
    80002bf2:	01073023          	sd	a6,0(a4)
    80002bf6:	e708                	sd	a0,8(a4)
    80002bf8:	eb0c                	sd	a1,16(a4)
    80002bfa:	ef10                	sd	a2,24(a4)
    80002bfc:	02078793          	add	a5,a5,32
    80002c00:	02070713          	add	a4,a4,32
    80002c04:	fed792e3          	bne	a5,a3,80002be8 <usertrap+0x13a>
        p->trapframe->epc = p->handler;
    80002c08:	6cbc                	ld	a5,88(s1)
    80002c0a:	1804b703          	ld	a4,384(s1)
    80002c0e:	ef98                	sd	a4,24(a5)
            yield();
    80002c10:	fffff097          	auipc	ra,0xfffff
    80002c14:	47e080e7          	jalr	1150(ra) # 8000208e <yield>
    80002c18:	bf05                	j	80002b48 <usertrap+0x9a>

0000000080002c1a <kerneltrap>:
{
    80002c1a:	7179                	add	sp,sp,-48
    80002c1c:	f406                	sd	ra,40(sp)
    80002c1e:	f022                	sd	s0,32(sp)
    80002c20:	ec26                	sd	s1,24(sp)
    80002c22:	e84a                	sd	s2,16(sp)
    80002c24:	e44e                	sd	s3,8(sp)
    80002c26:	1800                	add	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002c28:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002c2c:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002c30:	142029f3          	csrr	s3,scause
    if ((sstatus & SSTATUS_SPP) == 0)
    80002c34:	1004f793          	and	a5,s1,256
    80002c38:	cb85                	beqz	a5,80002c68 <kerneltrap+0x4e>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002c3a:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002c3e:	8b89                	and	a5,a5,2
    if (intr_get() != 0)
    80002c40:	ef85                	bnez	a5,80002c78 <kerneltrap+0x5e>
    if ((which_dev = devintr()) == 0)
    80002c42:	00000097          	auipc	ra,0x0
    80002c46:	dc6080e7          	jalr	-570(ra) # 80002a08 <devintr>
    80002c4a:	cd1d                	beqz	a0,80002c88 <kerneltrap+0x6e>
    if (which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    80002c4c:	4789                	li	a5,2
    80002c4e:	06f50a63          	beq	a0,a5,80002cc2 <kerneltrap+0xa8>
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002c52:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002c56:	10049073          	csrw	sstatus,s1
}
    80002c5a:	70a2                	ld	ra,40(sp)
    80002c5c:	7402                	ld	s0,32(sp)
    80002c5e:	64e2                	ld	s1,24(sp)
    80002c60:	6942                	ld	s2,16(sp)
    80002c62:	69a2                	ld	s3,8(sp)
    80002c64:	6145                	add	sp,sp,48
    80002c66:	8082                	ret
        panic("kerneltrap: not from supervisor mode");
    80002c68:	00005517          	auipc	a0,0x5
    80002c6c:	73850513          	add	a0,a0,1848 # 800083a0 <states.0+0xc8>
    80002c70:	ffffe097          	auipc	ra,0xffffe
    80002c74:	8cc080e7          	jalr	-1844(ra) # 8000053c <panic>
        panic("kerneltrap: interrupts enabled");
    80002c78:	00005517          	auipc	a0,0x5
    80002c7c:	75050513          	add	a0,a0,1872 # 800083c8 <states.0+0xf0>
    80002c80:	ffffe097          	auipc	ra,0xffffe
    80002c84:	8bc080e7          	jalr	-1860(ra) # 8000053c <panic>
        printf("scause %p\n", scause);
    80002c88:	85ce                	mv	a1,s3
    80002c8a:	00005517          	auipc	a0,0x5
    80002c8e:	75e50513          	add	a0,a0,1886 # 800083e8 <states.0+0x110>
    80002c92:	ffffe097          	auipc	ra,0xffffe
    80002c96:	8f4080e7          	jalr	-1804(ra) # 80000586 <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002c9a:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002c9e:	14302673          	csrr	a2,stval
        printf("sepc=%p stval=%p\n", r_sepc(), r_stval());
    80002ca2:	00005517          	auipc	a0,0x5
    80002ca6:	75650513          	add	a0,a0,1878 # 800083f8 <states.0+0x120>
    80002caa:	ffffe097          	auipc	ra,0xffffe
    80002cae:	8dc080e7          	jalr	-1828(ra) # 80000586 <printf>
        panic("kerneltrap");
    80002cb2:	00005517          	auipc	a0,0x5
    80002cb6:	75e50513          	add	a0,a0,1886 # 80008410 <states.0+0x138>
    80002cba:	ffffe097          	auipc	ra,0xffffe
    80002cbe:	882080e7          	jalr	-1918(ra) # 8000053c <panic>
    if (which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    80002cc2:	fffff097          	auipc	ra,0xfffff
    80002cc6:	cec080e7          	jalr	-788(ra) # 800019ae <myproc>
    80002cca:	d541                	beqz	a0,80002c52 <kerneltrap+0x38>
    80002ccc:	fffff097          	auipc	ra,0xfffff
    80002cd0:	ce2080e7          	jalr	-798(ra) # 800019ae <myproc>
    80002cd4:	4d18                	lw	a4,24(a0)
    80002cd6:	4791                	li	a5,4
    80002cd8:	f6f71de3          	bne	a4,a5,80002c52 <kerneltrap+0x38>
            yield();
    80002cdc:	fffff097          	auipc	ra,0xfffff
    80002ce0:	3b2080e7          	jalr	946(ra) # 8000208e <yield>
    80002ce4:	b7bd                	j	80002c52 <kerneltrap+0x38>

0000000080002ce6 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002ce6:	1101                	add	sp,sp,-32
    80002ce8:	ec06                	sd	ra,24(sp)
    80002cea:	e822                	sd	s0,16(sp)
    80002cec:	e426                	sd	s1,8(sp)
    80002cee:	1000                	add	s0,sp,32
    80002cf0:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002cf2:	fffff097          	auipc	ra,0xfffff
    80002cf6:	cbc080e7          	jalr	-836(ra) # 800019ae <myproc>
  switch (n) {
    80002cfa:	4795                	li	a5,5
    80002cfc:	0497e163          	bltu	a5,s1,80002d3e <argraw+0x58>
    80002d00:	048a                	sll	s1,s1,0x2
    80002d02:	00005717          	auipc	a4,0x5
    80002d06:	74670713          	add	a4,a4,1862 # 80008448 <states.0+0x170>
    80002d0a:	94ba                	add	s1,s1,a4
    80002d0c:	409c                	lw	a5,0(s1)
    80002d0e:	97ba                	add	a5,a5,a4
    80002d10:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002d12:	6d3c                	ld	a5,88(a0)
    80002d14:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002d16:	60e2                	ld	ra,24(sp)
    80002d18:	6442                	ld	s0,16(sp)
    80002d1a:	64a2                	ld	s1,8(sp)
    80002d1c:	6105                	add	sp,sp,32
    80002d1e:	8082                	ret
    return p->trapframe->a1;
    80002d20:	6d3c                	ld	a5,88(a0)
    80002d22:	7fa8                	ld	a0,120(a5)
    80002d24:	bfcd                	j	80002d16 <argraw+0x30>
    return p->trapframe->a2;
    80002d26:	6d3c                	ld	a5,88(a0)
    80002d28:	63c8                	ld	a0,128(a5)
    80002d2a:	b7f5                	j	80002d16 <argraw+0x30>
    return p->trapframe->a3;
    80002d2c:	6d3c                	ld	a5,88(a0)
    80002d2e:	67c8                	ld	a0,136(a5)
    80002d30:	b7dd                	j	80002d16 <argraw+0x30>
    return p->trapframe->a4;
    80002d32:	6d3c                	ld	a5,88(a0)
    80002d34:	6bc8                	ld	a0,144(a5)
    80002d36:	b7c5                	j	80002d16 <argraw+0x30>
    return p->trapframe->a5;
    80002d38:	6d3c                	ld	a5,88(a0)
    80002d3a:	6fc8                	ld	a0,152(a5)
    80002d3c:	bfe9                	j	80002d16 <argraw+0x30>
  panic("argraw");
    80002d3e:	00005517          	auipc	a0,0x5
    80002d42:	6e250513          	add	a0,a0,1762 # 80008420 <states.0+0x148>
    80002d46:	ffffd097          	auipc	ra,0xffffd
    80002d4a:	7f6080e7          	jalr	2038(ra) # 8000053c <panic>

0000000080002d4e <fetchaddr>:
{
    80002d4e:	1101                	add	sp,sp,-32
    80002d50:	ec06                	sd	ra,24(sp)
    80002d52:	e822                	sd	s0,16(sp)
    80002d54:	e426                	sd	s1,8(sp)
    80002d56:	e04a                	sd	s2,0(sp)
    80002d58:	1000                	add	s0,sp,32
    80002d5a:	84aa                	mv	s1,a0
    80002d5c:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002d5e:	fffff097          	auipc	ra,0xfffff
    80002d62:	c50080e7          	jalr	-944(ra) # 800019ae <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002d66:	653c                	ld	a5,72(a0)
    80002d68:	02f4f863          	bgeu	s1,a5,80002d98 <fetchaddr+0x4a>
    80002d6c:	00848713          	add	a4,s1,8
    80002d70:	02e7e663          	bltu	a5,a4,80002d9c <fetchaddr+0x4e>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    80002d74:	46a1                	li	a3,8
    80002d76:	8626                	mv	a2,s1
    80002d78:	85ca                	mv	a1,s2
    80002d7a:	6928                	ld	a0,80(a0)
    80002d7c:	fffff097          	auipc	ra,0xfffff
    80002d80:	97e080e7          	jalr	-1666(ra) # 800016fa <copyin>
    80002d84:	00a03533          	snez	a0,a0
    80002d88:	40a00533          	neg	a0,a0
}
    80002d8c:	60e2                	ld	ra,24(sp)
    80002d8e:	6442                	ld	s0,16(sp)
    80002d90:	64a2                	ld	s1,8(sp)
    80002d92:	6902                	ld	s2,0(sp)
    80002d94:	6105                	add	sp,sp,32
    80002d96:	8082                	ret
    return -1;
    80002d98:	557d                	li	a0,-1
    80002d9a:	bfcd                	j	80002d8c <fetchaddr+0x3e>
    80002d9c:	557d                	li	a0,-1
    80002d9e:	b7fd                	j	80002d8c <fetchaddr+0x3e>

0000000080002da0 <fetchstr>:
{
    80002da0:	7179                	add	sp,sp,-48
    80002da2:	f406                	sd	ra,40(sp)
    80002da4:	f022                	sd	s0,32(sp)
    80002da6:	ec26                	sd	s1,24(sp)
    80002da8:	e84a                	sd	s2,16(sp)
    80002daa:	e44e                	sd	s3,8(sp)
    80002dac:	1800                	add	s0,sp,48
    80002dae:	892a                	mv	s2,a0
    80002db0:	84ae                	mv	s1,a1
    80002db2:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    80002db4:	fffff097          	auipc	ra,0xfffff
    80002db8:	bfa080e7          	jalr	-1030(ra) # 800019ae <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    80002dbc:	86ce                	mv	a3,s3
    80002dbe:	864a                	mv	a2,s2
    80002dc0:	85a6                	mv	a1,s1
    80002dc2:	6928                	ld	a0,80(a0)
    80002dc4:	fffff097          	auipc	ra,0xfffff
    80002dc8:	9c4080e7          	jalr	-1596(ra) # 80001788 <copyinstr>
    80002dcc:	00054e63          	bltz	a0,80002de8 <fetchstr+0x48>
  return strlen(buf);
    80002dd0:	8526                	mv	a0,s1
    80002dd2:	ffffe097          	auipc	ra,0xffffe
    80002dd6:	076080e7          	jalr	118(ra) # 80000e48 <strlen>
}
    80002dda:	70a2                	ld	ra,40(sp)
    80002ddc:	7402                	ld	s0,32(sp)
    80002dde:	64e2                	ld	s1,24(sp)
    80002de0:	6942                	ld	s2,16(sp)
    80002de2:	69a2                	ld	s3,8(sp)
    80002de4:	6145                	add	sp,sp,48
    80002de6:	8082                	ret
    return -1;
    80002de8:	557d                	li	a0,-1
    80002dea:	bfc5                	j	80002dda <fetchstr+0x3a>

0000000080002dec <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002dec:	1101                	add	sp,sp,-32
    80002dee:	ec06                	sd	ra,24(sp)
    80002df0:	e822                	sd	s0,16(sp)
    80002df2:	e426                	sd	s1,8(sp)
    80002df4:	1000                	add	s0,sp,32
    80002df6:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002df8:	00000097          	auipc	ra,0x0
    80002dfc:	eee080e7          	jalr	-274(ra) # 80002ce6 <argraw>
    80002e00:	c088                	sw	a0,0(s1)
}
    80002e02:	60e2                	ld	ra,24(sp)
    80002e04:	6442                	ld	s0,16(sp)
    80002e06:	64a2                	ld	s1,8(sp)
    80002e08:	6105                	add	sp,sp,32
    80002e0a:	8082                	ret

0000000080002e0c <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002e0c:	1101                	add	sp,sp,-32
    80002e0e:	ec06                	sd	ra,24(sp)
    80002e10:	e822                	sd	s0,16(sp)
    80002e12:	e426                	sd	s1,8(sp)
    80002e14:	1000                	add	s0,sp,32
    80002e16:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002e18:	00000097          	auipc	ra,0x0
    80002e1c:	ece080e7          	jalr	-306(ra) # 80002ce6 <argraw>
    80002e20:	e088                	sd	a0,0(s1)
}
    80002e22:	60e2                	ld	ra,24(sp)
    80002e24:	6442                	ld	s0,16(sp)
    80002e26:	64a2                	ld	s1,8(sp)
    80002e28:	6105                	add	sp,sp,32
    80002e2a:	8082                	ret

0000000080002e2c <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002e2c:	7179                	add	sp,sp,-48
    80002e2e:	f406                	sd	ra,40(sp)
    80002e30:	f022                	sd	s0,32(sp)
    80002e32:	ec26                	sd	s1,24(sp)
    80002e34:	e84a                	sd	s2,16(sp)
    80002e36:	1800                	add	s0,sp,48
    80002e38:	84ae                	mv	s1,a1
    80002e3a:	8932                	mv	s2,a2
  uint64 addr;
  argaddr(n, &addr);
    80002e3c:	fd840593          	add	a1,s0,-40
    80002e40:	00000097          	auipc	ra,0x0
    80002e44:	fcc080e7          	jalr	-52(ra) # 80002e0c <argaddr>
  return fetchstr(addr, buf, max);
    80002e48:	864a                	mv	a2,s2
    80002e4a:	85a6                	mv	a1,s1
    80002e4c:	fd843503          	ld	a0,-40(s0)
    80002e50:	00000097          	auipc	ra,0x0
    80002e54:	f50080e7          	jalr	-176(ra) # 80002da0 <fetchstr>
}
    80002e58:	70a2                	ld	ra,40(sp)
    80002e5a:	7402                	ld	s0,32(sp)
    80002e5c:	64e2                	ld	s1,24(sp)
    80002e5e:	6942                	ld	s2,16(sp)
    80002e60:	6145                	add	sp,sp,48
    80002e62:	8082                	ret

0000000080002e64 <syscall>:
[SYS_sigreturn] sys_sigreturn,
};

void
syscall(void)
{
    80002e64:	1101                	add	sp,sp,-32
    80002e66:	ec06                	sd	ra,24(sp)
    80002e68:	e822                	sd	s0,16(sp)
    80002e6a:	e426                	sd	s1,8(sp)
    80002e6c:	e04a                	sd	s2,0(sp)
    80002e6e:	1000                	add	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002e70:	fffff097          	auipc	ra,0xfffff
    80002e74:	b3e080e7          	jalr	-1218(ra) # 800019ae <myproc>
    80002e78:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002e7a:	05853903          	ld	s2,88(a0)
    80002e7e:	0a893783          	ld	a5,168(s2)
    80002e82:	0007869b          	sext.w	a3,a5
  // PRIET 
  if(num==SYS_read)
    80002e86:	4715                	li	a4,5
    80002e88:	02e68363          	beq	a3,a4,80002eae <syscall+0x4a>
  }
//   if(num==SYS_getreadcount)
//   {
//     p->readid=counter;
//   }
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002e8c:	37fd                	addw	a5,a5,-1
    80002e8e:	4761                	li	a4,24
    80002e90:	02f76e63          	bltu	a4,a5,80002ecc <syscall+0x68>
    80002e94:	00369713          	sll	a4,a3,0x3
    80002e98:	00005797          	auipc	a5,0x5
    80002e9c:	5c878793          	add	a5,a5,1480 # 80008460 <syscalls>
    80002ea0:	97ba                	add	a5,a5,a4
    80002ea2:	6398                	ld	a4,0(a5)
    80002ea4:	c705                	beqz	a4,80002ecc <syscall+0x68>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002ea6:	9702                	jalr	a4
    80002ea8:	06a93823          	sd	a0,112(s2)
    80002eac:	a835                	j	80002ee8 <syscall+0x84>
    counter++;
    80002eae:	00006617          	auipc	a2,0x6
    80002eb2:	a6660613          	add	a2,a2,-1434 # 80008914 <counter>
    80002eb6:	4218                	lw	a4,0(a2)
    80002eb8:	2705                	addw	a4,a4,1
    80002eba:	c218                	sw	a4,0(a2)
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002ebc:	37fd                	addw	a5,a5,-1
    80002ebe:	4661                	li	a2,24
    80002ec0:	00002717          	auipc	a4,0x2
    80002ec4:	74670713          	add	a4,a4,1862 # 80005606 <sys_read>
    80002ec8:	fcf67fe3          	bgeu	a2,a5,80002ea6 <syscall+0x42>
  } else {
    printf("%d %s: unknown sys call %d\n",
    80002ecc:	15848613          	add	a2,s1,344
    80002ed0:	588c                	lw	a1,48(s1)
    80002ed2:	00005517          	auipc	a0,0x5
    80002ed6:	55650513          	add	a0,a0,1366 # 80008428 <states.0+0x150>
    80002eda:	ffffd097          	auipc	ra,0xffffd
    80002ede:	6ac080e7          	jalr	1708(ra) # 80000586 <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80002ee2:	6cbc                	ld	a5,88(s1)
    80002ee4:	577d                	li	a4,-1
    80002ee6:	fbb8                	sd	a4,112(a5)
  }
}
    80002ee8:	60e2                	ld	ra,24(sp)
    80002eea:	6442                	ld	s0,16(sp)
    80002eec:	64a2                	ld	s1,8(sp)
    80002eee:	6902                	ld	s2,0(sp)
    80002ef0:	6105                	add	sp,sp,32
    80002ef2:	8082                	ret

0000000080002ef4 <sys_getreadcount>:
#include "proc.h"

// PRIET
uint64
sys_getreadcount(void)
{
    80002ef4:	1141                	add	sp,sp,-16
    80002ef6:	e422                	sd	s0,8(sp)
    80002ef8:	0800                	add	s0,sp,16
  return counter;
}
    80002efa:	00006517          	auipc	a0,0x6
    80002efe:	a1a52503          	lw	a0,-1510(a0) # 80008914 <counter>
    80002f02:	6422                	ld	s0,8(sp)
    80002f04:	0141                	add	sp,sp,16
    80002f06:	8082                	ret

0000000080002f08 <sys_sigalarm>:
uint64 sys_sigalarm(void)
{
    80002f08:	1101                	add	sp,sp,-32
    80002f0a:	ec06                	sd	ra,24(sp)
    80002f0c:	e822                	sd	s0,16(sp)
    80002f0e:	1000                	add	s0,sp,32
  uint64 handler;
  argaddr(1, &handler);
    80002f10:	fe840593          	add	a1,s0,-24
    80002f14:	4505                	li	a0,1
    80002f16:	00000097          	auipc	ra,0x0
    80002f1a:	ef6080e7          	jalr	-266(ra) # 80002e0c <argaddr>
  if (handler < 0)
    return -1;
  int ticks;
  argint(0, &ticks);
    80002f1e:	fe440593          	add	a1,s0,-28
    80002f22:	4501                	li	a0,0
    80002f24:	00000097          	auipc	ra,0x0
    80002f28:	ec8080e7          	jalr	-312(ra) # 80002dec <argint>
  if (ticks < 0)
    80002f2c:	fe442783          	lw	a5,-28(s0)
    return -1;
    80002f30:	557d                	li	a0,-1
  if (ticks < 0)
    80002f32:	0207cf63          	bltz	a5,80002f70 <sys_sigalarm+0x68>
  myproc()->interval = ticks;
    80002f36:	fffff097          	auipc	ra,0xfffff
    80002f3a:	a78080e7          	jalr	-1416(ra) # 800019ae <myproc>
    80002f3e:	fe442783          	lw	a5,-28(s0)
    80002f42:	16f52c23          	sw	a5,376(a0)
  myproc()->tick_till = 0;
    80002f46:	fffff097          	auipc	ra,0xfffff
    80002f4a:	a68080e7          	jalr	-1432(ra) # 800019ae <myproc>
    80002f4e:	18052823          	sw	zero,400(a0)
  myproc()->bool_sigalarm = 0;
    80002f52:	fffff097          	auipc	ra,0xfffff
    80002f56:	a5c080e7          	jalr	-1444(ra) # 800019ae <myproc>
    80002f5a:	16052a23          	sw	zero,372(a0)
  myproc()->handler = handler;
    80002f5e:	fffff097          	auipc	ra,0xfffff
    80002f62:	a50080e7          	jalr	-1456(ra) # 800019ae <myproc>
    80002f66:	fe843783          	ld	a5,-24(s0)
    80002f6a:	18f53023          	sd	a5,384(a0)
  return 0;
    80002f6e:	4501                	li	a0,0
}
    80002f70:	60e2                	ld	ra,24(sp)
    80002f72:	6442                	ld	s0,16(sp)
    80002f74:	6105                	add	sp,sp,32
    80002f76:	8082                	ret

0000000080002f78 <sys_sigreturn>:
uint64 sys_sigreturn(void)
{
    80002f78:	1141                	add	sp,sp,-16
    80002f7a:	e406                	sd	ra,8(sp)
    80002f7c:	e022                	sd	s0,0(sp)
    80002f7e:	0800                	add	s0,sp,16
  struct proc *p = myproc();
    80002f80:	fffff097          	auipc	ra,0xfffff
    80002f84:	a2e080e7          	jalr	-1490(ra) # 800019ae <myproc>
  p->new_tf->kernel_sp = p->trapframe->kernel_sp;
    80002f88:	18853783          	ld	a5,392(a0)
    80002f8c:	6d38                	ld	a4,88(a0)
    80002f8e:	6718                	ld	a4,8(a4)
    80002f90:	e798                	sd	a4,8(a5)
  p->new_tf->kernel_trap = p->trapframe->kernel_trap;
    80002f92:	18853783          	ld	a5,392(a0)
    80002f96:	6d38                	ld	a4,88(a0)
    80002f98:	6b18                	ld	a4,16(a4)
    80002f9a:	eb98                	sd	a4,16(a5)
  p->new_tf->kernel_satp = p->trapframe->kernel_satp;
    80002f9c:	18853783          	ld	a5,392(a0)
    80002fa0:	6d38                	ld	a4,88(a0)
    80002fa2:	6318                	ld	a4,0(a4)
    80002fa4:	e398                	sd	a4,0(a5)
  p->new_tf->kernel_hartid = p->trapframe->kernel_hartid;
    80002fa6:	18853783          	ld	a5,392(a0)
    80002faa:	6d38                	ld	a4,88(a0)
    80002fac:	7318                	ld	a4,32(a4)
    80002fae:	f398                	sd	a4,32(a5)
  *(p->trapframe) = *(p->new_tf);
    80002fb0:	18853683          	ld	a3,392(a0)
    80002fb4:	87b6                	mv	a5,a3
    80002fb6:	6d38                	ld	a4,88(a0)
    80002fb8:	12068693          	add	a3,a3,288
    80002fbc:	0007b883          	ld	a7,0(a5)
    80002fc0:	0087b803          	ld	a6,8(a5)
    80002fc4:	6b8c                	ld	a1,16(a5)
    80002fc6:	6f90                	ld	a2,24(a5)
    80002fc8:	01173023          	sd	a7,0(a4)
    80002fcc:	01073423          	sd	a6,8(a4)
    80002fd0:	eb0c                	sd	a1,16(a4)
    80002fd2:	ef10                	sd	a2,24(a4)
    80002fd4:	02078793          	add	a5,a5,32
    80002fd8:	02070713          	add	a4,a4,32
    80002fdc:	fed790e3          	bne	a5,a3,80002fbc <sys_sigreturn+0x44>
//   kfree((void*)p->new_tf);
  p->bool_sigalarm = 0;
    80002fe0:	16052a23          	sw	zero,372(a0)
  return p->trapframe->a0;
    80002fe4:	6d3c                	ld	a5,88(a0)
return 0;
}
    80002fe6:	7ba8                	ld	a0,112(a5)
    80002fe8:	60a2                	ld	ra,8(sp)
    80002fea:	6402                	ld	s0,0(sp)
    80002fec:	0141                	add	sp,sp,16
    80002fee:	8082                	ret

0000000080002ff0 <sys_exit>:

uint64
sys_exit(void)
{
    80002ff0:	1101                	add	sp,sp,-32
    80002ff2:	ec06                	sd	ra,24(sp)
    80002ff4:	e822                	sd	s0,16(sp)
    80002ff6:	1000                	add	s0,sp,32
  int n;
  argint(0, &n);
    80002ff8:	fec40593          	add	a1,s0,-20
    80002ffc:	4501                	li	a0,0
    80002ffe:	00000097          	auipc	ra,0x0
    80003002:	dee080e7          	jalr	-530(ra) # 80002dec <argint>
  exit(n);
    80003006:	fec42503          	lw	a0,-20(s0)
    8000300a:	fffff097          	auipc	ra,0xfffff
    8000300e:	1f4080e7          	jalr	500(ra) # 800021fe <exit>
  return 0; // not reached
}
    80003012:	4501                	li	a0,0
    80003014:	60e2                	ld	ra,24(sp)
    80003016:	6442                	ld	s0,16(sp)
    80003018:	6105                	add	sp,sp,32
    8000301a:	8082                	ret

000000008000301c <sys_getpid>:

uint64
sys_getpid(void)
{
    8000301c:	1141                	add	sp,sp,-16
    8000301e:	e406                	sd	ra,8(sp)
    80003020:	e022                	sd	s0,0(sp)
    80003022:	0800                	add	s0,sp,16
  return myproc()->pid;
    80003024:	fffff097          	auipc	ra,0xfffff
    80003028:	98a080e7          	jalr	-1654(ra) # 800019ae <myproc>
}
    8000302c:	5908                	lw	a0,48(a0)
    8000302e:	60a2                	ld	ra,8(sp)
    80003030:	6402                	ld	s0,0(sp)
    80003032:	0141                	add	sp,sp,16
    80003034:	8082                	ret

0000000080003036 <sys_fork>:

uint64
sys_fork(void)
{
    80003036:	1141                	add	sp,sp,-16
    80003038:	e406                	sd	ra,8(sp)
    8000303a:	e022                	sd	s0,0(sp)
    8000303c:	0800                	add	s0,sp,16
  return fork();
    8000303e:	fffff097          	auipc	ra,0xfffff
    80003042:	d9a080e7          	jalr	-614(ra) # 80001dd8 <fork>
}
    80003046:	60a2                	ld	ra,8(sp)
    80003048:	6402                	ld	s0,0(sp)
    8000304a:	0141                	add	sp,sp,16
    8000304c:	8082                	ret

000000008000304e <sys_wait>:

uint64
sys_wait(void)
{
    8000304e:	1101                	add	sp,sp,-32
    80003050:	ec06                	sd	ra,24(sp)
    80003052:	e822                	sd	s0,16(sp)
    80003054:	1000                	add	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80003056:	fe840593          	add	a1,s0,-24
    8000305a:	4501                	li	a0,0
    8000305c:	00000097          	auipc	ra,0x0
    80003060:	db0080e7          	jalr	-592(ra) # 80002e0c <argaddr>
  return wait(p);
    80003064:	fe843503          	ld	a0,-24(s0)
    80003068:	fffff097          	auipc	ra,0xfffff
    8000306c:	348080e7          	jalr	840(ra) # 800023b0 <wait>
}
    80003070:	60e2                	ld	ra,24(sp)
    80003072:	6442                	ld	s0,16(sp)
    80003074:	6105                	add	sp,sp,32
    80003076:	8082                	ret

0000000080003078 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80003078:	7179                	add	sp,sp,-48
    8000307a:	f406                	sd	ra,40(sp)
    8000307c:	f022                	sd	s0,32(sp)
    8000307e:	ec26                	sd	s1,24(sp)
    80003080:	1800                	add	s0,sp,48
  uint64 addr;
  int n;

  argint(0, &n);
    80003082:	fdc40593          	add	a1,s0,-36
    80003086:	4501                	li	a0,0
    80003088:	00000097          	auipc	ra,0x0
    8000308c:	d64080e7          	jalr	-668(ra) # 80002dec <argint>
  addr = myproc()->sz;
    80003090:	fffff097          	auipc	ra,0xfffff
    80003094:	91e080e7          	jalr	-1762(ra) # 800019ae <myproc>
    80003098:	6524                	ld	s1,72(a0)
  if (growproc(n) < 0)
    8000309a:	fdc42503          	lw	a0,-36(s0)
    8000309e:	fffff097          	auipc	ra,0xfffff
    800030a2:	cde080e7          	jalr	-802(ra) # 80001d7c <growproc>
    800030a6:	00054863          	bltz	a0,800030b6 <sys_sbrk+0x3e>
    return -1;
  return addr;
}
    800030aa:	8526                	mv	a0,s1
    800030ac:	70a2                	ld	ra,40(sp)
    800030ae:	7402                	ld	s0,32(sp)
    800030b0:	64e2                	ld	s1,24(sp)
    800030b2:	6145                	add	sp,sp,48
    800030b4:	8082                	ret
    return -1;
    800030b6:	54fd                	li	s1,-1
    800030b8:	bfcd                	j	800030aa <sys_sbrk+0x32>

00000000800030ba <sys_sleep>:

uint64
sys_sleep(void)
{
    800030ba:	7139                	add	sp,sp,-64
    800030bc:	fc06                	sd	ra,56(sp)
    800030be:	f822                	sd	s0,48(sp)
    800030c0:	f426                	sd	s1,40(sp)
    800030c2:	f04a                	sd	s2,32(sp)
    800030c4:	ec4e                	sd	s3,24(sp)
    800030c6:	0080                	add	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    800030c8:	fcc40593          	add	a1,s0,-52
    800030cc:	4501                	li	a0,0
    800030ce:	00000097          	auipc	ra,0x0
    800030d2:	d1e080e7          	jalr	-738(ra) # 80002dec <argint>
  acquire(&tickslock);
    800030d6:	00015517          	auipc	a0,0x15
    800030da:	ada50513          	add	a0,a0,-1318 # 80017bb0 <tickslock>
    800030de:	ffffe097          	auipc	ra,0xffffe
    800030e2:	af4080e7          	jalr	-1292(ra) # 80000bd2 <acquire>
  ticks0 = ticks;
    800030e6:	00006917          	auipc	s2,0x6
    800030ea:	82a92903          	lw	s2,-2006(s2) # 80008910 <ticks>
  while (ticks - ticks0 < n)
    800030ee:	fcc42783          	lw	a5,-52(s0)
    800030f2:	cf9d                	beqz	a5,80003130 <sys_sleep+0x76>
    if (killed(myproc()))
    {
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    800030f4:	00015997          	auipc	s3,0x15
    800030f8:	abc98993          	add	s3,s3,-1348 # 80017bb0 <tickslock>
    800030fc:	00006497          	auipc	s1,0x6
    80003100:	81448493          	add	s1,s1,-2028 # 80008910 <ticks>
    if (killed(myproc()))
    80003104:	fffff097          	auipc	ra,0xfffff
    80003108:	8aa080e7          	jalr	-1878(ra) # 800019ae <myproc>
    8000310c:	fffff097          	auipc	ra,0xfffff
    80003110:	272080e7          	jalr	626(ra) # 8000237e <killed>
    80003114:	ed15                	bnez	a0,80003150 <sys_sleep+0x96>
    sleep(&ticks, &tickslock);
    80003116:	85ce                	mv	a1,s3
    80003118:	8526                	mv	a0,s1
    8000311a:	fffff097          	auipc	ra,0xfffff
    8000311e:	fb0080e7          	jalr	-80(ra) # 800020ca <sleep>
  while (ticks - ticks0 < n)
    80003122:	409c                	lw	a5,0(s1)
    80003124:	412787bb          	subw	a5,a5,s2
    80003128:	fcc42703          	lw	a4,-52(s0)
    8000312c:	fce7ece3          	bltu	a5,a4,80003104 <sys_sleep+0x4a>
  }
  release(&tickslock);
    80003130:	00015517          	auipc	a0,0x15
    80003134:	a8050513          	add	a0,a0,-1408 # 80017bb0 <tickslock>
    80003138:	ffffe097          	auipc	ra,0xffffe
    8000313c:	b4e080e7          	jalr	-1202(ra) # 80000c86 <release>
  return 0;
    80003140:	4501                	li	a0,0
}
    80003142:	70e2                	ld	ra,56(sp)
    80003144:	7442                	ld	s0,48(sp)
    80003146:	74a2                	ld	s1,40(sp)
    80003148:	7902                	ld	s2,32(sp)
    8000314a:	69e2                	ld	s3,24(sp)
    8000314c:	6121                	add	sp,sp,64
    8000314e:	8082                	ret
      release(&tickslock);
    80003150:	00015517          	auipc	a0,0x15
    80003154:	a6050513          	add	a0,a0,-1440 # 80017bb0 <tickslock>
    80003158:	ffffe097          	auipc	ra,0xffffe
    8000315c:	b2e080e7          	jalr	-1234(ra) # 80000c86 <release>
      return -1;
    80003160:	557d                	li	a0,-1
    80003162:	b7c5                	j	80003142 <sys_sleep+0x88>

0000000080003164 <sys_kill>:

uint64
sys_kill(void)
{
    80003164:	1101                	add	sp,sp,-32
    80003166:	ec06                	sd	ra,24(sp)
    80003168:	e822                	sd	s0,16(sp)
    8000316a:	1000                	add	s0,sp,32
  int pid;

  argint(0, &pid);
    8000316c:	fec40593          	add	a1,s0,-20
    80003170:	4501                	li	a0,0
    80003172:	00000097          	auipc	ra,0x0
    80003176:	c7a080e7          	jalr	-902(ra) # 80002dec <argint>
  return kill(pid);
    8000317a:	fec42503          	lw	a0,-20(s0)
    8000317e:	fffff097          	auipc	ra,0xfffff
    80003182:	162080e7          	jalr	354(ra) # 800022e0 <kill>
}
    80003186:	60e2                	ld	ra,24(sp)
    80003188:	6442                	ld	s0,16(sp)
    8000318a:	6105                	add	sp,sp,32
    8000318c:	8082                	ret

000000008000318e <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    8000318e:	1101                	add	sp,sp,-32
    80003190:	ec06                	sd	ra,24(sp)
    80003192:	e822                	sd	s0,16(sp)
    80003194:	e426                	sd	s1,8(sp)
    80003196:	1000                	add	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80003198:	00015517          	auipc	a0,0x15
    8000319c:	a1850513          	add	a0,a0,-1512 # 80017bb0 <tickslock>
    800031a0:	ffffe097          	auipc	ra,0xffffe
    800031a4:	a32080e7          	jalr	-1486(ra) # 80000bd2 <acquire>
  xticks = ticks;
    800031a8:	00005497          	auipc	s1,0x5
    800031ac:	7684a483          	lw	s1,1896(s1) # 80008910 <ticks>
  release(&tickslock);
    800031b0:	00015517          	auipc	a0,0x15
    800031b4:	a0050513          	add	a0,a0,-1536 # 80017bb0 <tickslock>
    800031b8:	ffffe097          	auipc	ra,0xffffe
    800031bc:	ace080e7          	jalr	-1330(ra) # 80000c86 <release>
  return xticks;
}
    800031c0:	02049513          	sll	a0,s1,0x20
    800031c4:	9101                	srl	a0,a0,0x20
    800031c6:	60e2                	ld	ra,24(sp)
    800031c8:	6442                	ld	s0,16(sp)
    800031ca:	64a2                	ld	s1,8(sp)
    800031cc:	6105                	add	sp,sp,32
    800031ce:	8082                	ret

00000000800031d0 <sys_waitx>:

uint64
sys_waitx(void)
{
    800031d0:	7139                	add	sp,sp,-64
    800031d2:	fc06                	sd	ra,56(sp)
    800031d4:	f822                	sd	s0,48(sp)
    800031d6:	f426                	sd	s1,40(sp)
    800031d8:	f04a                	sd	s2,32(sp)
    800031da:	0080                	add	s0,sp,64
  uint64 addr, addr1, addr2;
  uint wtime, rtime;
  argaddr(0, &addr);
    800031dc:	fd840593          	add	a1,s0,-40
    800031e0:	4501                	li	a0,0
    800031e2:	00000097          	auipc	ra,0x0
    800031e6:	c2a080e7          	jalr	-982(ra) # 80002e0c <argaddr>
  argaddr(1, &addr1); // user virtual memory
    800031ea:	fd040593          	add	a1,s0,-48
    800031ee:	4505                	li	a0,1
    800031f0:	00000097          	auipc	ra,0x0
    800031f4:	c1c080e7          	jalr	-996(ra) # 80002e0c <argaddr>
  argaddr(2, &addr2);
    800031f8:	fc840593          	add	a1,s0,-56
    800031fc:	4509                	li	a0,2
    800031fe:	00000097          	auipc	ra,0x0
    80003202:	c0e080e7          	jalr	-1010(ra) # 80002e0c <argaddr>
  int ret = waitx(addr, &wtime, &rtime);
    80003206:	fc040613          	add	a2,s0,-64
    8000320a:	fc440593          	add	a1,s0,-60
    8000320e:	fd843503          	ld	a0,-40(s0)
    80003212:	fffff097          	auipc	ra,0xfffff
    80003216:	4b8080e7          	jalr	1208(ra) # 800026ca <waitx>
    8000321a:	892a                	mv	s2,a0
  struct proc *p = myproc();
    8000321c:	ffffe097          	auipc	ra,0xffffe
    80003220:	792080e7          	jalr	1938(ra) # 800019ae <myproc>
    80003224:	84aa                	mv	s1,a0
  if (copyout(p->pagetable, addr1, (char *)&wtime, sizeof(int)) < 0)
    80003226:	4691                	li	a3,4
    80003228:	fc440613          	add	a2,s0,-60
    8000322c:	fd043583          	ld	a1,-48(s0)
    80003230:	6928                	ld	a0,80(a0)
    80003232:	ffffe097          	auipc	ra,0xffffe
    80003236:	43c080e7          	jalr	1084(ra) # 8000166e <copyout>
    return -1;
    8000323a:	57fd                	li	a5,-1
  if (copyout(p->pagetable, addr1, (char *)&wtime, sizeof(int)) < 0)
    8000323c:	00054f63          	bltz	a0,8000325a <sys_waitx+0x8a>
  if (copyout(p->pagetable, addr2, (char *)&rtime, sizeof(int)) < 0)
    80003240:	4691                	li	a3,4
    80003242:	fc040613          	add	a2,s0,-64
    80003246:	fc843583          	ld	a1,-56(s0)
    8000324a:	68a8                	ld	a0,80(s1)
    8000324c:	ffffe097          	auipc	ra,0xffffe
    80003250:	422080e7          	jalr	1058(ra) # 8000166e <copyout>
    80003254:	00054a63          	bltz	a0,80003268 <sys_waitx+0x98>
    return -1;
  return ret;
    80003258:	87ca                	mv	a5,s2
    8000325a:	853e                	mv	a0,a5
    8000325c:	70e2                	ld	ra,56(sp)
    8000325e:	7442                	ld	s0,48(sp)
    80003260:	74a2                	ld	s1,40(sp)
    80003262:	7902                	ld	s2,32(sp)
    80003264:	6121                	add	sp,sp,64
    80003266:	8082                	ret
    return -1;
    80003268:	57fd                	li	a5,-1
    8000326a:	bfc5                	j	8000325a <sys_waitx+0x8a>

000000008000326c <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    8000326c:	7179                	add	sp,sp,-48
    8000326e:	f406                	sd	ra,40(sp)
    80003270:	f022                	sd	s0,32(sp)
    80003272:	ec26                	sd	s1,24(sp)
    80003274:	e84a                	sd	s2,16(sp)
    80003276:	e44e                	sd	s3,8(sp)
    80003278:	e052                	sd	s4,0(sp)
    8000327a:	1800                	add	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    8000327c:	00005597          	auipc	a1,0x5
    80003280:	2b458593          	add	a1,a1,692 # 80008530 <syscalls+0xd0>
    80003284:	00015517          	auipc	a0,0x15
    80003288:	94450513          	add	a0,a0,-1724 # 80017bc8 <bcache>
    8000328c:	ffffe097          	auipc	ra,0xffffe
    80003290:	8b6080e7          	jalr	-1866(ra) # 80000b42 <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80003294:	0001d797          	auipc	a5,0x1d
    80003298:	93478793          	add	a5,a5,-1740 # 8001fbc8 <bcache+0x8000>
    8000329c:	0001d717          	auipc	a4,0x1d
    800032a0:	b9470713          	add	a4,a4,-1132 # 8001fe30 <bcache+0x8268>
    800032a4:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    800032a8:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    800032ac:	00015497          	auipc	s1,0x15
    800032b0:	93448493          	add	s1,s1,-1740 # 80017be0 <bcache+0x18>
    b->next = bcache.head.next;
    800032b4:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    800032b6:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    800032b8:	00005a17          	auipc	s4,0x5
    800032bc:	280a0a13          	add	s4,s4,640 # 80008538 <syscalls+0xd8>
    b->next = bcache.head.next;
    800032c0:	2b893783          	ld	a5,696(s2)
    800032c4:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    800032c6:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    800032ca:	85d2                	mv	a1,s4
    800032cc:	01048513          	add	a0,s1,16
    800032d0:	00001097          	auipc	ra,0x1
    800032d4:	496080e7          	jalr	1174(ra) # 80004766 <initsleeplock>
    bcache.head.next->prev = b;
    800032d8:	2b893783          	ld	a5,696(s2)
    800032dc:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    800032de:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    800032e2:	45848493          	add	s1,s1,1112
    800032e6:	fd349de3          	bne	s1,s3,800032c0 <binit+0x54>
  }
}
    800032ea:	70a2                	ld	ra,40(sp)
    800032ec:	7402                	ld	s0,32(sp)
    800032ee:	64e2                	ld	s1,24(sp)
    800032f0:	6942                	ld	s2,16(sp)
    800032f2:	69a2                	ld	s3,8(sp)
    800032f4:	6a02                	ld	s4,0(sp)
    800032f6:	6145                	add	sp,sp,48
    800032f8:	8082                	ret

00000000800032fa <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    800032fa:	7179                	add	sp,sp,-48
    800032fc:	f406                	sd	ra,40(sp)
    800032fe:	f022                	sd	s0,32(sp)
    80003300:	ec26                	sd	s1,24(sp)
    80003302:	e84a                	sd	s2,16(sp)
    80003304:	e44e                	sd	s3,8(sp)
    80003306:	1800                	add	s0,sp,48
    80003308:	892a                	mv	s2,a0
    8000330a:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    8000330c:	00015517          	auipc	a0,0x15
    80003310:	8bc50513          	add	a0,a0,-1860 # 80017bc8 <bcache>
    80003314:	ffffe097          	auipc	ra,0xffffe
    80003318:	8be080e7          	jalr	-1858(ra) # 80000bd2 <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    8000331c:	0001d497          	auipc	s1,0x1d
    80003320:	b644b483          	ld	s1,-1180(s1) # 8001fe80 <bcache+0x82b8>
    80003324:	0001d797          	auipc	a5,0x1d
    80003328:	b0c78793          	add	a5,a5,-1268 # 8001fe30 <bcache+0x8268>
    8000332c:	02f48f63          	beq	s1,a5,8000336a <bread+0x70>
    80003330:	873e                	mv	a4,a5
    80003332:	a021                	j	8000333a <bread+0x40>
    80003334:	68a4                	ld	s1,80(s1)
    80003336:	02e48a63          	beq	s1,a4,8000336a <bread+0x70>
    if(b->dev == dev && b->blockno == blockno){
    8000333a:	449c                	lw	a5,8(s1)
    8000333c:	ff279ce3          	bne	a5,s2,80003334 <bread+0x3a>
    80003340:	44dc                	lw	a5,12(s1)
    80003342:	ff3799e3          	bne	a5,s3,80003334 <bread+0x3a>
      b->refcnt++;
    80003346:	40bc                	lw	a5,64(s1)
    80003348:	2785                	addw	a5,a5,1
    8000334a:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    8000334c:	00015517          	auipc	a0,0x15
    80003350:	87c50513          	add	a0,a0,-1924 # 80017bc8 <bcache>
    80003354:	ffffe097          	auipc	ra,0xffffe
    80003358:	932080e7          	jalr	-1742(ra) # 80000c86 <release>
      acquiresleep(&b->lock);
    8000335c:	01048513          	add	a0,s1,16
    80003360:	00001097          	auipc	ra,0x1
    80003364:	440080e7          	jalr	1088(ra) # 800047a0 <acquiresleep>
      return b;
    80003368:	a8b9                	j	800033c6 <bread+0xcc>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    8000336a:	0001d497          	auipc	s1,0x1d
    8000336e:	b0e4b483          	ld	s1,-1266(s1) # 8001fe78 <bcache+0x82b0>
    80003372:	0001d797          	auipc	a5,0x1d
    80003376:	abe78793          	add	a5,a5,-1346 # 8001fe30 <bcache+0x8268>
    8000337a:	00f48863          	beq	s1,a5,8000338a <bread+0x90>
    8000337e:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80003380:	40bc                	lw	a5,64(s1)
    80003382:	cf81                	beqz	a5,8000339a <bread+0xa0>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80003384:	64a4                	ld	s1,72(s1)
    80003386:	fee49de3          	bne	s1,a4,80003380 <bread+0x86>
  panic("bget: no buffers");
    8000338a:	00005517          	auipc	a0,0x5
    8000338e:	1b650513          	add	a0,a0,438 # 80008540 <syscalls+0xe0>
    80003392:	ffffd097          	auipc	ra,0xffffd
    80003396:	1aa080e7          	jalr	426(ra) # 8000053c <panic>
      b->dev = dev;
    8000339a:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    8000339e:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    800033a2:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    800033a6:	4785                	li	a5,1
    800033a8:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    800033aa:	00015517          	auipc	a0,0x15
    800033ae:	81e50513          	add	a0,a0,-2018 # 80017bc8 <bcache>
    800033b2:	ffffe097          	auipc	ra,0xffffe
    800033b6:	8d4080e7          	jalr	-1836(ra) # 80000c86 <release>
      acquiresleep(&b->lock);
    800033ba:	01048513          	add	a0,s1,16
    800033be:	00001097          	auipc	ra,0x1
    800033c2:	3e2080e7          	jalr	994(ra) # 800047a0 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    800033c6:	409c                	lw	a5,0(s1)
    800033c8:	cb89                	beqz	a5,800033da <bread+0xe0>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    800033ca:	8526                	mv	a0,s1
    800033cc:	70a2                	ld	ra,40(sp)
    800033ce:	7402                	ld	s0,32(sp)
    800033d0:	64e2                	ld	s1,24(sp)
    800033d2:	6942                	ld	s2,16(sp)
    800033d4:	69a2                	ld	s3,8(sp)
    800033d6:	6145                	add	sp,sp,48
    800033d8:	8082                	ret
    virtio_disk_rw(b, 0);
    800033da:	4581                	li	a1,0
    800033dc:	8526                	mv	a0,s1
    800033de:	00003097          	auipc	ra,0x3
    800033e2:	f84080e7          	jalr	-124(ra) # 80006362 <virtio_disk_rw>
    b->valid = 1;
    800033e6:	4785                	li	a5,1
    800033e8:	c09c                	sw	a5,0(s1)
  return b;
    800033ea:	b7c5                	j	800033ca <bread+0xd0>

00000000800033ec <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    800033ec:	1101                	add	sp,sp,-32
    800033ee:	ec06                	sd	ra,24(sp)
    800033f0:	e822                	sd	s0,16(sp)
    800033f2:	e426                	sd	s1,8(sp)
    800033f4:	1000                	add	s0,sp,32
    800033f6:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    800033f8:	0541                	add	a0,a0,16
    800033fa:	00001097          	auipc	ra,0x1
    800033fe:	440080e7          	jalr	1088(ra) # 8000483a <holdingsleep>
    80003402:	cd01                	beqz	a0,8000341a <bwrite+0x2e>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80003404:	4585                	li	a1,1
    80003406:	8526                	mv	a0,s1
    80003408:	00003097          	auipc	ra,0x3
    8000340c:	f5a080e7          	jalr	-166(ra) # 80006362 <virtio_disk_rw>
}
    80003410:	60e2                	ld	ra,24(sp)
    80003412:	6442                	ld	s0,16(sp)
    80003414:	64a2                	ld	s1,8(sp)
    80003416:	6105                	add	sp,sp,32
    80003418:	8082                	ret
    panic("bwrite");
    8000341a:	00005517          	auipc	a0,0x5
    8000341e:	13e50513          	add	a0,a0,318 # 80008558 <syscalls+0xf8>
    80003422:	ffffd097          	auipc	ra,0xffffd
    80003426:	11a080e7          	jalr	282(ra) # 8000053c <panic>

000000008000342a <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    8000342a:	1101                	add	sp,sp,-32
    8000342c:	ec06                	sd	ra,24(sp)
    8000342e:	e822                	sd	s0,16(sp)
    80003430:	e426                	sd	s1,8(sp)
    80003432:	e04a                	sd	s2,0(sp)
    80003434:	1000                	add	s0,sp,32
    80003436:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80003438:	01050913          	add	s2,a0,16
    8000343c:	854a                	mv	a0,s2
    8000343e:	00001097          	auipc	ra,0x1
    80003442:	3fc080e7          	jalr	1020(ra) # 8000483a <holdingsleep>
    80003446:	c925                	beqz	a0,800034b6 <brelse+0x8c>
    panic("brelse");

  releasesleep(&b->lock);
    80003448:	854a                	mv	a0,s2
    8000344a:	00001097          	auipc	ra,0x1
    8000344e:	3ac080e7          	jalr	940(ra) # 800047f6 <releasesleep>

  acquire(&bcache.lock);
    80003452:	00014517          	auipc	a0,0x14
    80003456:	77650513          	add	a0,a0,1910 # 80017bc8 <bcache>
    8000345a:	ffffd097          	auipc	ra,0xffffd
    8000345e:	778080e7          	jalr	1912(ra) # 80000bd2 <acquire>
  b->refcnt--;
    80003462:	40bc                	lw	a5,64(s1)
    80003464:	37fd                	addw	a5,a5,-1
    80003466:	0007871b          	sext.w	a4,a5
    8000346a:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    8000346c:	e71d                	bnez	a4,8000349a <brelse+0x70>
    // no one is waiting for it.
    b->next->prev = b->prev;
    8000346e:	68b8                	ld	a4,80(s1)
    80003470:	64bc                	ld	a5,72(s1)
    80003472:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80003474:	68b8                	ld	a4,80(s1)
    80003476:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80003478:	0001c797          	auipc	a5,0x1c
    8000347c:	75078793          	add	a5,a5,1872 # 8001fbc8 <bcache+0x8000>
    80003480:	2b87b703          	ld	a4,696(a5)
    80003484:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80003486:	0001d717          	auipc	a4,0x1d
    8000348a:	9aa70713          	add	a4,a4,-1622 # 8001fe30 <bcache+0x8268>
    8000348e:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80003490:	2b87b703          	ld	a4,696(a5)
    80003494:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80003496:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    8000349a:	00014517          	auipc	a0,0x14
    8000349e:	72e50513          	add	a0,a0,1838 # 80017bc8 <bcache>
    800034a2:	ffffd097          	auipc	ra,0xffffd
    800034a6:	7e4080e7          	jalr	2020(ra) # 80000c86 <release>
}
    800034aa:	60e2                	ld	ra,24(sp)
    800034ac:	6442                	ld	s0,16(sp)
    800034ae:	64a2                	ld	s1,8(sp)
    800034b0:	6902                	ld	s2,0(sp)
    800034b2:	6105                	add	sp,sp,32
    800034b4:	8082                	ret
    panic("brelse");
    800034b6:	00005517          	auipc	a0,0x5
    800034ba:	0aa50513          	add	a0,a0,170 # 80008560 <syscalls+0x100>
    800034be:	ffffd097          	auipc	ra,0xffffd
    800034c2:	07e080e7          	jalr	126(ra) # 8000053c <panic>

00000000800034c6 <bpin>:

void
bpin(struct buf *b) {
    800034c6:	1101                	add	sp,sp,-32
    800034c8:	ec06                	sd	ra,24(sp)
    800034ca:	e822                	sd	s0,16(sp)
    800034cc:	e426                	sd	s1,8(sp)
    800034ce:	1000                	add	s0,sp,32
    800034d0:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800034d2:	00014517          	auipc	a0,0x14
    800034d6:	6f650513          	add	a0,a0,1782 # 80017bc8 <bcache>
    800034da:	ffffd097          	auipc	ra,0xffffd
    800034de:	6f8080e7          	jalr	1784(ra) # 80000bd2 <acquire>
  b->refcnt++;
    800034e2:	40bc                	lw	a5,64(s1)
    800034e4:	2785                	addw	a5,a5,1
    800034e6:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800034e8:	00014517          	auipc	a0,0x14
    800034ec:	6e050513          	add	a0,a0,1760 # 80017bc8 <bcache>
    800034f0:	ffffd097          	auipc	ra,0xffffd
    800034f4:	796080e7          	jalr	1942(ra) # 80000c86 <release>
}
    800034f8:	60e2                	ld	ra,24(sp)
    800034fa:	6442                	ld	s0,16(sp)
    800034fc:	64a2                	ld	s1,8(sp)
    800034fe:	6105                	add	sp,sp,32
    80003500:	8082                	ret

0000000080003502 <bunpin>:

void
bunpin(struct buf *b) {
    80003502:	1101                	add	sp,sp,-32
    80003504:	ec06                	sd	ra,24(sp)
    80003506:	e822                	sd	s0,16(sp)
    80003508:	e426                	sd	s1,8(sp)
    8000350a:	1000                	add	s0,sp,32
    8000350c:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    8000350e:	00014517          	auipc	a0,0x14
    80003512:	6ba50513          	add	a0,a0,1722 # 80017bc8 <bcache>
    80003516:	ffffd097          	auipc	ra,0xffffd
    8000351a:	6bc080e7          	jalr	1724(ra) # 80000bd2 <acquire>
  b->refcnt--;
    8000351e:	40bc                	lw	a5,64(s1)
    80003520:	37fd                	addw	a5,a5,-1
    80003522:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003524:	00014517          	auipc	a0,0x14
    80003528:	6a450513          	add	a0,a0,1700 # 80017bc8 <bcache>
    8000352c:	ffffd097          	auipc	ra,0xffffd
    80003530:	75a080e7          	jalr	1882(ra) # 80000c86 <release>
}
    80003534:	60e2                	ld	ra,24(sp)
    80003536:	6442                	ld	s0,16(sp)
    80003538:	64a2                	ld	s1,8(sp)
    8000353a:	6105                	add	sp,sp,32
    8000353c:	8082                	ret

000000008000353e <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    8000353e:	1101                	add	sp,sp,-32
    80003540:	ec06                	sd	ra,24(sp)
    80003542:	e822                	sd	s0,16(sp)
    80003544:	e426                	sd	s1,8(sp)
    80003546:	e04a                	sd	s2,0(sp)
    80003548:	1000                	add	s0,sp,32
    8000354a:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    8000354c:	00d5d59b          	srlw	a1,a1,0xd
    80003550:	0001d797          	auipc	a5,0x1d
    80003554:	d547a783          	lw	a5,-684(a5) # 800202a4 <sb+0x1c>
    80003558:	9dbd                	addw	a1,a1,a5
    8000355a:	00000097          	auipc	ra,0x0
    8000355e:	da0080e7          	jalr	-608(ra) # 800032fa <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80003562:	0074f713          	and	a4,s1,7
    80003566:	4785                	li	a5,1
    80003568:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    8000356c:	14ce                	sll	s1,s1,0x33
    8000356e:	90d9                	srl	s1,s1,0x36
    80003570:	00950733          	add	a4,a0,s1
    80003574:	05874703          	lbu	a4,88(a4)
    80003578:	00e7f6b3          	and	a3,a5,a4
    8000357c:	c69d                	beqz	a3,800035aa <bfree+0x6c>
    8000357e:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    80003580:	94aa                	add	s1,s1,a0
    80003582:	fff7c793          	not	a5,a5
    80003586:	8f7d                	and	a4,a4,a5
    80003588:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    8000358c:	00001097          	auipc	ra,0x1
    80003590:	0f6080e7          	jalr	246(ra) # 80004682 <log_write>
  brelse(bp);
    80003594:	854a                	mv	a0,s2
    80003596:	00000097          	auipc	ra,0x0
    8000359a:	e94080e7          	jalr	-364(ra) # 8000342a <brelse>
}
    8000359e:	60e2                	ld	ra,24(sp)
    800035a0:	6442                	ld	s0,16(sp)
    800035a2:	64a2                	ld	s1,8(sp)
    800035a4:	6902                	ld	s2,0(sp)
    800035a6:	6105                	add	sp,sp,32
    800035a8:	8082                	ret
    panic("freeing free block");
    800035aa:	00005517          	auipc	a0,0x5
    800035ae:	fbe50513          	add	a0,a0,-66 # 80008568 <syscalls+0x108>
    800035b2:	ffffd097          	auipc	ra,0xffffd
    800035b6:	f8a080e7          	jalr	-118(ra) # 8000053c <panic>

00000000800035ba <balloc>:
{
    800035ba:	711d                	add	sp,sp,-96
    800035bc:	ec86                	sd	ra,88(sp)
    800035be:	e8a2                	sd	s0,80(sp)
    800035c0:	e4a6                	sd	s1,72(sp)
    800035c2:	e0ca                	sd	s2,64(sp)
    800035c4:	fc4e                	sd	s3,56(sp)
    800035c6:	f852                	sd	s4,48(sp)
    800035c8:	f456                	sd	s5,40(sp)
    800035ca:	f05a                	sd	s6,32(sp)
    800035cc:	ec5e                	sd	s7,24(sp)
    800035ce:	e862                	sd	s8,16(sp)
    800035d0:	e466                	sd	s9,8(sp)
    800035d2:	1080                	add	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    800035d4:	0001d797          	auipc	a5,0x1d
    800035d8:	cb87a783          	lw	a5,-840(a5) # 8002028c <sb+0x4>
    800035dc:	cff5                	beqz	a5,800036d8 <balloc+0x11e>
    800035de:	8baa                	mv	s7,a0
    800035e0:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    800035e2:	0001db17          	auipc	s6,0x1d
    800035e6:	ca6b0b13          	add	s6,s6,-858 # 80020288 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800035ea:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    800035ec:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800035ee:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    800035f0:	6c89                	lui	s9,0x2
    800035f2:	a061                	j	8000367a <balloc+0xc0>
        bp->data[bi/8] |= m;  // Mark block in use.
    800035f4:	97ca                	add	a5,a5,s2
    800035f6:	8e55                	or	a2,a2,a3
    800035f8:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    800035fc:	854a                	mv	a0,s2
    800035fe:	00001097          	auipc	ra,0x1
    80003602:	084080e7          	jalr	132(ra) # 80004682 <log_write>
        brelse(bp);
    80003606:	854a                	mv	a0,s2
    80003608:	00000097          	auipc	ra,0x0
    8000360c:	e22080e7          	jalr	-478(ra) # 8000342a <brelse>
  bp = bread(dev, bno);
    80003610:	85a6                	mv	a1,s1
    80003612:	855e                	mv	a0,s7
    80003614:	00000097          	auipc	ra,0x0
    80003618:	ce6080e7          	jalr	-794(ra) # 800032fa <bread>
    8000361c:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    8000361e:	40000613          	li	a2,1024
    80003622:	4581                	li	a1,0
    80003624:	05850513          	add	a0,a0,88
    80003628:	ffffd097          	auipc	ra,0xffffd
    8000362c:	6a6080e7          	jalr	1702(ra) # 80000cce <memset>
  log_write(bp);
    80003630:	854a                	mv	a0,s2
    80003632:	00001097          	auipc	ra,0x1
    80003636:	050080e7          	jalr	80(ra) # 80004682 <log_write>
  brelse(bp);
    8000363a:	854a                	mv	a0,s2
    8000363c:	00000097          	auipc	ra,0x0
    80003640:	dee080e7          	jalr	-530(ra) # 8000342a <brelse>
}
    80003644:	8526                	mv	a0,s1
    80003646:	60e6                	ld	ra,88(sp)
    80003648:	6446                	ld	s0,80(sp)
    8000364a:	64a6                	ld	s1,72(sp)
    8000364c:	6906                	ld	s2,64(sp)
    8000364e:	79e2                	ld	s3,56(sp)
    80003650:	7a42                	ld	s4,48(sp)
    80003652:	7aa2                	ld	s5,40(sp)
    80003654:	7b02                	ld	s6,32(sp)
    80003656:	6be2                	ld	s7,24(sp)
    80003658:	6c42                	ld	s8,16(sp)
    8000365a:	6ca2                	ld	s9,8(sp)
    8000365c:	6125                	add	sp,sp,96
    8000365e:	8082                	ret
    brelse(bp);
    80003660:	854a                	mv	a0,s2
    80003662:	00000097          	auipc	ra,0x0
    80003666:	dc8080e7          	jalr	-568(ra) # 8000342a <brelse>
  for(b = 0; b < sb.size; b += BPB){
    8000366a:	015c87bb          	addw	a5,s9,s5
    8000366e:	00078a9b          	sext.w	s5,a5
    80003672:	004b2703          	lw	a4,4(s6)
    80003676:	06eaf163          	bgeu	s5,a4,800036d8 <balloc+0x11e>
    bp = bread(dev, BBLOCK(b, sb));
    8000367a:	41fad79b          	sraw	a5,s5,0x1f
    8000367e:	0137d79b          	srlw	a5,a5,0x13
    80003682:	015787bb          	addw	a5,a5,s5
    80003686:	40d7d79b          	sraw	a5,a5,0xd
    8000368a:	01cb2583          	lw	a1,28(s6)
    8000368e:	9dbd                	addw	a1,a1,a5
    80003690:	855e                	mv	a0,s7
    80003692:	00000097          	auipc	ra,0x0
    80003696:	c68080e7          	jalr	-920(ra) # 800032fa <bread>
    8000369a:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000369c:	004b2503          	lw	a0,4(s6)
    800036a0:	000a849b          	sext.w	s1,s5
    800036a4:	8762                	mv	a4,s8
    800036a6:	faa4fde3          	bgeu	s1,a0,80003660 <balloc+0xa6>
      m = 1 << (bi % 8);
    800036aa:	00777693          	and	a3,a4,7
    800036ae:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    800036b2:	41f7579b          	sraw	a5,a4,0x1f
    800036b6:	01d7d79b          	srlw	a5,a5,0x1d
    800036ba:	9fb9                	addw	a5,a5,a4
    800036bc:	4037d79b          	sraw	a5,a5,0x3
    800036c0:	00f90633          	add	a2,s2,a5
    800036c4:	05864603          	lbu	a2,88(a2)
    800036c8:	00c6f5b3          	and	a1,a3,a2
    800036cc:	d585                	beqz	a1,800035f4 <balloc+0x3a>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800036ce:	2705                	addw	a4,a4,1
    800036d0:	2485                	addw	s1,s1,1
    800036d2:	fd471ae3          	bne	a4,s4,800036a6 <balloc+0xec>
    800036d6:	b769                	j	80003660 <balloc+0xa6>
  printf("balloc: out of blocks\n");
    800036d8:	00005517          	auipc	a0,0x5
    800036dc:	ea850513          	add	a0,a0,-344 # 80008580 <syscalls+0x120>
    800036e0:	ffffd097          	auipc	ra,0xffffd
    800036e4:	ea6080e7          	jalr	-346(ra) # 80000586 <printf>
  return 0;
    800036e8:	4481                	li	s1,0
    800036ea:	bfa9                	j	80003644 <balloc+0x8a>

00000000800036ec <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    800036ec:	7179                	add	sp,sp,-48
    800036ee:	f406                	sd	ra,40(sp)
    800036f0:	f022                	sd	s0,32(sp)
    800036f2:	ec26                	sd	s1,24(sp)
    800036f4:	e84a                	sd	s2,16(sp)
    800036f6:	e44e                	sd	s3,8(sp)
    800036f8:	e052                	sd	s4,0(sp)
    800036fa:	1800                	add	s0,sp,48
    800036fc:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    800036fe:	47ad                	li	a5,11
    80003700:	02b7e863          	bltu	a5,a1,80003730 <bmap+0x44>
    if((addr = ip->addrs[bn]) == 0){
    80003704:	02059793          	sll	a5,a1,0x20
    80003708:	01e7d593          	srl	a1,a5,0x1e
    8000370c:	00b504b3          	add	s1,a0,a1
    80003710:	0504a903          	lw	s2,80(s1)
    80003714:	06091e63          	bnez	s2,80003790 <bmap+0xa4>
      addr = balloc(ip->dev);
    80003718:	4108                	lw	a0,0(a0)
    8000371a:	00000097          	auipc	ra,0x0
    8000371e:	ea0080e7          	jalr	-352(ra) # 800035ba <balloc>
    80003722:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    80003726:	06090563          	beqz	s2,80003790 <bmap+0xa4>
        return 0;
      ip->addrs[bn] = addr;
    8000372a:	0524a823          	sw	s2,80(s1)
    8000372e:	a08d                	j	80003790 <bmap+0xa4>
    }
    return addr;
  }
  bn -= NDIRECT;
    80003730:	ff45849b          	addw	s1,a1,-12
    80003734:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    80003738:	0ff00793          	li	a5,255
    8000373c:	08e7e563          	bltu	a5,a4,800037c6 <bmap+0xda>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    80003740:	08052903          	lw	s2,128(a0)
    80003744:	00091d63          	bnez	s2,8000375e <bmap+0x72>
      addr = balloc(ip->dev);
    80003748:	4108                	lw	a0,0(a0)
    8000374a:	00000097          	auipc	ra,0x0
    8000374e:	e70080e7          	jalr	-400(ra) # 800035ba <balloc>
    80003752:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    80003756:	02090d63          	beqz	s2,80003790 <bmap+0xa4>
        return 0;
      ip->addrs[NDIRECT] = addr;
    8000375a:	0929a023          	sw	s2,128(s3)
    }
    bp = bread(ip->dev, addr);
    8000375e:	85ca                	mv	a1,s2
    80003760:	0009a503          	lw	a0,0(s3)
    80003764:	00000097          	auipc	ra,0x0
    80003768:	b96080e7          	jalr	-1130(ra) # 800032fa <bread>
    8000376c:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    8000376e:	05850793          	add	a5,a0,88
    if((addr = a[bn]) == 0){
    80003772:	02049713          	sll	a4,s1,0x20
    80003776:	01e75593          	srl	a1,a4,0x1e
    8000377a:	00b784b3          	add	s1,a5,a1
    8000377e:	0004a903          	lw	s2,0(s1)
    80003782:	02090063          	beqz	s2,800037a2 <bmap+0xb6>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80003786:	8552                	mv	a0,s4
    80003788:	00000097          	auipc	ra,0x0
    8000378c:	ca2080e7          	jalr	-862(ra) # 8000342a <brelse>
    return addr;
  }

  panic("bmap: out of range");
}
    80003790:	854a                	mv	a0,s2
    80003792:	70a2                	ld	ra,40(sp)
    80003794:	7402                	ld	s0,32(sp)
    80003796:	64e2                	ld	s1,24(sp)
    80003798:	6942                	ld	s2,16(sp)
    8000379a:	69a2                	ld	s3,8(sp)
    8000379c:	6a02                	ld	s4,0(sp)
    8000379e:	6145                	add	sp,sp,48
    800037a0:	8082                	ret
      addr = balloc(ip->dev);
    800037a2:	0009a503          	lw	a0,0(s3)
    800037a6:	00000097          	auipc	ra,0x0
    800037aa:	e14080e7          	jalr	-492(ra) # 800035ba <balloc>
    800037ae:	0005091b          	sext.w	s2,a0
      if(addr){
    800037b2:	fc090ae3          	beqz	s2,80003786 <bmap+0x9a>
        a[bn] = addr;
    800037b6:	0124a023          	sw	s2,0(s1)
        log_write(bp);
    800037ba:	8552                	mv	a0,s4
    800037bc:	00001097          	auipc	ra,0x1
    800037c0:	ec6080e7          	jalr	-314(ra) # 80004682 <log_write>
    800037c4:	b7c9                	j	80003786 <bmap+0x9a>
  panic("bmap: out of range");
    800037c6:	00005517          	auipc	a0,0x5
    800037ca:	dd250513          	add	a0,a0,-558 # 80008598 <syscalls+0x138>
    800037ce:	ffffd097          	auipc	ra,0xffffd
    800037d2:	d6e080e7          	jalr	-658(ra) # 8000053c <panic>

00000000800037d6 <iget>:
{
    800037d6:	7179                	add	sp,sp,-48
    800037d8:	f406                	sd	ra,40(sp)
    800037da:	f022                	sd	s0,32(sp)
    800037dc:	ec26                	sd	s1,24(sp)
    800037de:	e84a                	sd	s2,16(sp)
    800037e0:	e44e                	sd	s3,8(sp)
    800037e2:	e052                	sd	s4,0(sp)
    800037e4:	1800                	add	s0,sp,48
    800037e6:	89aa                	mv	s3,a0
    800037e8:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    800037ea:	0001d517          	auipc	a0,0x1d
    800037ee:	abe50513          	add	a0,a0,-1346 # 800202a8 <itable>
    800037f2:	ffffd097          	auipc	ra,0xffffd
    800037f6:	3e0080e7          	jalr	992(ra) # 80000bd2 <acquire>
  empty = 0;
    800037fa:	4901                	li	s2,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    800037fc:	0001d497          	auipc	s1,0x1d
    80003800:	ac448493          	add	s1,s1,-1340 # 800202c0 <itable+0x18>
    80003804:	0001e697          	auipc	a3,0x1e
    80003808:	54c68693          	add	a3,a3,1356 # 80021d50 <log>
    8000380c:	a039                	j	8000381a <iget+0x44>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    8000380e:	02090b63          	beqz	s2,80003844 <iget+0x6e>
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80003812:	08848493          	add	s1,s1,136
    80003816:	02d48a63          	beq	s1,a3,8000384a <iget+0x74>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    8000381a:	449c                	lw	a5,8(s1)
    8000381c:	fef059e3          	blez	a5,8000380e <iget+0x38>
    80003820:	4098                	lw	a4,0(s1)
    80003822:	ff3716e3          	bne	a4,s3,8000380e <iget+0x38>
    80003826:	40d8                	lw	a4,4(s1)
    80003828:	ff4713e3          	bne	a4,s4,8000380e <iget+0x38>
      ip->ref++;
    8000382c:	2785                	addw	a5,a5,1
    8000382e:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80003830:	0001d517          	auipc	a0,0x1d
    80003834:	a7850513          	add	a0,a0,-1416 # 800202a8 <itable>
    80003838:	ffffd097          	auipc	ra,0xffffd
    8000383c:	44e080e7          	jalr	1102(ra) # 80000c86 <release>
      return ip;
    80003840:	8926                	mv	s2,s1
    80003842:	a03d                	j	80003870 <iget+0x9a>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80003844:	f7f9                	bnez	a5,80003812 <iget+0x3c>
    80003846:	8926                	mv	s2,s1
    80003848:	b7e9                	j	80003812 <iget+0x3c>
  if(empty == 0)
    8000384a:	02090c63          	beqz	s2,80003882 <iget+0xac>
  ip->dev = dev;
    8000384e:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    80003852:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    80003856:	4785                	li	a5,1
    80003858:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    8000385c:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    80003860:	0001d517          	auipc	a0,0x1d
    80003864:	a4850513          	add	a0,a0,-1464 # 800202a8 <itable>
    80003868:	ffffd097          	auipc	ra,0xffffd
    8000386c:	41e080e7          	jalr	1054(ra) # 80000c86 <release>
}
    80003870:	854a                	mv	a0,s2
    80003872:	70a2                	ld	ra,40(sp)
    80003874:	7402                	ld	s0,32(sp)
    80003876:	64e2                	ld	s1,24(sp)
    80003878:	6942                	ld	s2,16(sp)
    8000387a:	69a2                	ld	s3,8(sp)
    8000387c:	6a02                	ld	s4,0(sp)
    8000387e:	6145                	add	sp,sp,48
    80003880:	8082                	ret
    panic("iget: no inodes");
    80003882:	00005517          	auipc	a0,0x5
    80003886:	d2e50513          	add	a0,a0,-722 # 800085b0 <syscalls+0x150>
    8000388a:	ffffd097          	auipc	ra,0xffffd
    8000388e:	cb2080e7          	jalr	-846(ra) # 8000053c <panic>

0000000080003892 <fsinit>:
fsinit(int dev) {
    80003892:	7179                	add	sp,sp,-48
    80003894:	f406                	sd	ra,40(sp)
    80003896:	f022                	sd	s0,32(sp)
    80003898:	ec26                	sd	s1,24(sp)
    8000389a:	e84a                	sd	s2,16(sp)
    8000389c:	e44e                	sd	s3,8(sp)
    8000389e:	1800                	add	s0,sp,48
    800038a0:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    800038a2:	4585                	li	a1,1
    800038a4:	00000097          	auipc	ra,0x0
    800038a8:	a56080e7          	jalr	-1450(ra) # 800032fa <bread>
    800038ac:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    800038ae:	0001d997          	auipc	s3,0x1d
    800038b2:	9da98993          	add	s3,s3,-1574 # 80020288 <sb>
    800038b6:	02000613          	li	a2,32
    800038ba:	05850593          	add	a1,a0,88
    800038be:	854e                	mv	a0,s3
    800038c0:	ffffd097          	auipc	ra,0xffffd
    800038c4:	46a080e7          	jalr	1130(ra) # 80000d2a <memmove>
  brelse(bp);
    800038c8:	8526                	mv	a0,s1
    800038ca:	00000097          	auipc	ra,0x0
    800038ce:	b60080e7          	jalr	-1184(ra) # 8000342a <brelse>
  if(sb.magic != FSMAGIC)
    800038d2:	0009a703          	lw	a4,0(s3)
    800038d6:	102037b7          	lui	a5,0x10203
    800038da:	04078793          	add	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    800038de:	02f71263          	bne	a4,a5,80003902 <fsinit+0x70>
  initlog(dev, &sb);
    800038e2:	0001d597          	auipc	a1,0x1d
    800038e6:	9a658593          	add	a1,a1,-1626 # 80020288 <sb>
    800038ea:	854a                	mv	a0,s2
    800038ec:	00001097          	auipc	ra,0x1
    800038f0:	b2c080e7          	jalr	-1236(ra) # 80004418 <initlog>
}
    800038f4:	70a2                	ld	ra,40(sp)
    800038f6:	7402                	ld	s0,32(sp)
    800038f8:	64e2                	ld	s1,24(sp)
    800038fa:	6942                	ld	s2,16(sp)
    800038fc:	69a2                	ld	s3,8(sp)
    800038fe:	6145                	add	sp,sp,48
    80003900:	8082                	ret
    panic("invalid file system");
    80003902:	00005517          	auipc	a0,0x5
    80003906:	cbe50513          	add	a0,a0,-834 # 800085c0 <syscalls+0x160>
    8000390a:	ffffd097          	auipc	ra,0xffffd
    8000390e:	c32080e7          	jalr	-974(ra) # 8000053c <panic>

0000000080003912 <iinit>:
{
    80003912:	7179                	add	sp,sp,-48
    80003914:	f406                	sd	ra,40(sp)
    80003916:	f022                	sd	s0,32(sp)
    80003918:	ec26                	sd	s1,24(sp)
    8000391a:	e84a                	sd	s2,16(sp)
    8000391c:	e44e                	sd	s3,8(sp)
    8000391e:	1800                	add	s0,sp,48
  initlock(&itable.lock, "itable");
    80003920:	00005597          	auipc	a1,0x5
    80003924:	cb858593          	add	a1,a1,-840 # 800085d8 <syscalls+0x178>
    80003928:	0001d517          	auipc	a0,0x1d
    8000392c:	98050513          	add	a0,a0,-1664 # 800202a8 <itable>
    80003930:	ffffd097          	auipc	ra,0xffffd
    80003934:	212080e7          	jalr	530(ra) # 80000b42 <initlock>
  for(i = 0; i < NINODE; i++) {
    80003938:	0001d497          	auipc	s1,0x1d
    8000393c:	99848493          	add	s1,s1,-1640 # 800202d0 <itable+0x28>
    80003940:	0001e997          	auipc	s3,0x1e
    80003944:	42098993          	add	s3,s3,1056 # 80021d60 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80003948:	00005917          	auipc	s2,0x5
    8000394c:	c9890913          	add	s2,s2,-872 # 800085e0 <syscalls+0x180>
    80003950:	85ca                	mv	a1,s2
    80003952:	8526                	mv	a0,s1
    80003954:	00001097          	auipc	ra,0x1
    80003958:	e12080e7          	jalr	-494(ra) # 80004766 <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    8000395c:	08848493          	add	s1,s1,136
    80003960:	ff3498e3          	bne	s1,s3,80003950 <iinit+0x3e>
}
    80003964:	70a2                	ld	ra,40(sp)
    80003966:	7402                	ld	s0,32(sp)
    80003968:	64e2                	ld	s1,24(sp)
    8000396a:	6942                	ld	s2,16(sp)
    8000396c:	69a2                	ld	s3,8(sp)
    8000396e:	6145                	add	sp,sp,48
    80003970:	8082                	ret

0000000080003972 <ialloc>:
{
    80003972:	7139                	add	sp,sp,-64
    80003974:	fc06                	sd	ra,56(sp)
    80003976:	f822                	sd	s0,48(sp)
    80003978:	f426                	sd	s1,40(sp)
    8000397a:	f04a                	sd	s2,32(sp)
    8000397c:	ec4e                	sd	s3,24(sp)
    8000397e:	e852                	sd	s4,16(sp)
    80003980:	e456                	sd	s5,8(sp)
    80003982:	e05a                	sd	s6,0(sp)
    80003984:	0080                	add	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    80003986:	0001d717          	auipc	a4,0x1d
    8000398a:	90e72703          	lw	a4,-1778(a4) # 80020294 <sb+0xc>
    8000398e:	4785                	li	a5,1
    80003990:	04e7f863          	bgeu	a5,a4,800039e0 <ialloc+0x6e>
    80003994:	8aaa                	mv	s5,a0
    80003996:	8b2e                	mv	s6,a1
    80003998:	4905                	li	s2,1
    bp = bread(dev, IBLOCK(inum, sb));
    8000399a:	0001da17          	auipc	s4,0x1d
    8000399e:	8eea0a13          	add	s4,s4,-1810 # 80020288 <sb>
    800039a2:	00495593          	srl	a1,s2,0x4
    800039a6:	018a2783          	lw	a5,24(s4)
    800039aa:	9dbd                	addw	a1,a1,a5
    800039ac:	8556                	mv	a0,s5
    800039ae:	00000097          	auipc	ra,0x0
    800039b2:	94c080e7          	jalr	-1716(ra) # 800032fa <bread>
    800039b6:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    800039b8:	05850993          	add	s3,a0,88
    800039bc:	00f97793          	and	a5,s2,15
    800039c0:	079a                	sll	a5,a5,0x6
    800039c2:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    800039c4:	00099783          	lh	a5,0(s3)
    800039c8:	cf9d                	beqz	a5,80003a06 <ialloc+0x94>
    brelse(bp);
    800039ca:	00000097          	auipc	ra,0x0
    800039ce:	a60080e7          	jalr	-1440(ra) # 8000342a <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    800039d2:	0905                	add	s2,s2,1
    800039d4:	00ca2703          	lw	a4,12(s4)
    800039d8:	0009079b          	sext.w	a5,s2
    800039dc:	fce7e3e3          	bltu	a5,a4,800039a2 <ialloc+0x30>
  printf("ialloc: no inodes\n");
    800039e0:	00005517          	auipc	a0,0x5
    800039e4:	c0850513          	add	a0,a0,-1016 # 800085e8 <syscalls+0x188>
    800039e8:	ffffd097          	auipc	ra,0xffffd
    800039ec:	b9e080e7          	jalr	-1122(ra) # 80000586 <printf>
  return 0;
    800039f0:	4501                	li	a0,0
}
    800039f2:	70e2                	ld	ra,56(sp)
    800039f4:	7442                	ld	s0,48(sp)
    800039f6:	74a2                	ld	s1,40(sp)
    800039f8:	7902                	ld	s2,32(sp)
    800039fa:	69e2                	ld	s3,24(sp)
    800039fc:	6a42                	ld	s4,16(sp)
    800039fe:	6aa2                	ld	s5,8(sp)
    80003a00:	6b02                	ld	s6,0(sp)
    80003a02:	6121                	add	sp,sp,64
    80003a04:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80003a06:	04000613          	li	a2,64
    80003a0a:	4581                	li	a1,0
    80003a0c:	854e                	mv	a0,s3
    80003a0e:	ffffd097          	auipc	ra,0xffffd
    80003a12:	2c0080e7          	jalr	704(ra) # 80000cce <memset>
      dip->type = type;
    80003a16:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    80003a1a:	8526                	mv	a0,s1
    80003a1c:	00001097          	auipc	ra,0x1
    80003a20:	c66080e7          	jalr	-922(ra) # 80004682 <log_write>
      brelse(bp);
    80003a24:	8526                	mv	a0,s1
    80003a26:	00000097          	auipc	ra,0x0
    80003a2a:	a04080e7          	jalr	-1532(ra) # 8000342a <brelse>
      return iget(dev, inum);
    80003a2e:	0009059b          	sext.w	a1,s2
    80003a32:	8556                	mv	a0,s5
    80003a34:	00000097          	auipc	ra,0x0
    80003a38:	da2080e7          	jalr	-606(ra) # 800037d6 <iget>
    80003a3c:	bf5d                	j	800039f2 <ialloc+0x80>

0000000080003a3e <iupdate>:
{
    80003a3e:	1101                	add	sp,sp,-32
    80003a40:	ec06                	sd	ra,24(sp)
    80003a42:	e822                	sd	s0,16(sp)
    80003a44:	e426                	sd	s1,8(sp)
    80003a46:	e04a                	sd	s2,0(sp)
    80003a48:	1000                	add	s0,sp,32
    80003a4a:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003a4c:	415c                	lw	a5,4(a0)
    80003a4e:	0047d79b          	srlw	a5,a5,0x4
    80003a52:	0001d597          	auipc	a1,0x1d
    80003a56:	84e5a583          	lw	a1,-1970(a1) # 800202a0 <sb+0x18>
    80003a5a:	9dbd                	addw	a1,a1,a5
    80003a5c:	4108                	lw	a0,0(a0)
    80003a5e:	00000097          	auipc	ra,0x0
    80003a62:	89c080e7          	jalr	-1892(ra) # 800032fa <bread>
    80003a66:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003a68:	05850793          	add	a5,a0,88
    80003a6c:	40d8                	lw	a4,4(s1)
    80003a6e:	8b3d                	and	a4,a4,15
    80003a70:	071a                	sll	a4,a4,0x6
    80003a72:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80003a74:	04449703          	lh	a4,68(s1)
    80003a78:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003a7c:	04649703          	lh	a4,70(s1)
    80003a80:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    80003a84:	04849703          	lh	a4,72(s1)
    80003a88:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003a8c:	04a49703          	lh	a4,74(s1)
    80003a90:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    80003a94:	44f8                	lw	a4,76(s1)
    80003a96:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80003a98:	03400613          	li	a2,52
    80003a9c:	05048593          	add	a1,s1,80
    80003aa0:	00c78513          	add	a0,a5,12
    80003aa4:	ffffd097          	auipc	ra,0xffffd
    80003aa8:	286080e7          	jalr	646(ra) # 80000d2a <memmove>
  log_write(bp);
    80003aac:	854a                	mv	a0,s2
    80003aae:	00001097          	auipc	ra,0x1
    80003ab2:	bd4080e7          	jalr	-1068(ra) # 80004682 <log_write>
  brelse(bp);
    80003ab6:	854a                	mv	a0,s2
    80003ab8:	00000097          	auipc	ra,0x0
    80003abc:	972080e7          	jalr	-1678(ra) # 8000342a <brelse>
}
    80003ac0:	60e2                	ld	ra,24(sp)
    80003ac2:	6442                	ld	s0,16(sp)
    80003ac4:	64a2                	ld	s1,8(sp)
    80003ac6:	6902                	ld	s2,0(sp)
    80003ac8:	6105                	add	sp,sp,32
    80003aca:	8082                	ret

0000000080003acc <idup>:
{
    80003acc:	1101                	add	sp,sp,-32
    80003ace:	ec06                	sd	ra,24(sp)
    80003ad0:	e822                	sd	s0,16(sp)
    80003ad2:	e426                	sd	s1,8(sp)
    80003ad4:	1000                	add	s0,sp,32
    80003ad6:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003ad8:	0001c517          	auipc	a0,0x1c
    80003adc:	7d050513          	add	a0,a0,2000 # 800202a8 <itable>
    80003ae0:	ffffd097          	auipc	ra,0xffffd
    80003ae4:	0f2080e7          	jalr	242(ra) # 80000bd2 <acquire>
  ip->ref++;
    80003ae8:	449c                	lw	a5,8(s1)
    80003aea:	2785                	addw	a5,a5,1
    80003aec:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003aee:	0001c517          	auipc	a0,0x1c
    80003af2:	7ba50513          	add	a0,a0,1978 # 800202a8 <itable>
    80003af6:	ffffd097          	auipc	ra,0xffffd
    80003afa:	190080e7          	jalr	400(ra) # 80000c86 <release>
}
    80003afe:	8526                	mv	a0,s1
    80003b00:	60e2                	ld	ra,24(sp)
    80003b02:	6442                	ld	s0,16(sp)
    80003b04:	64a2                	ld	s1,8(sp)
    80003b06:	6105                	add	sp,sp,32
    80003b08:	8082                	ret

0000000080003b0a <ilock>:
{
    80003b0a:	1101                	add	sp,sp,-32
    80003b0c:	ec06                	sd	ra,24(sp)
    80003b0e:	e822                	sd	s0,16(sp)
    80003b10:	e426                	sd	s1,8(sp)
    80003b12:	e04a                	sd	s2,0(sp)
    80003b14:	1000                	add	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    80003b16:	c115                	beqz	a0,80003b3a <ilock+0x30>
    80003b18:	84aa                	mv	s1,a0
    80003b1a:	451c                	lw	a5,8(a0)
    80003b1c:	00f05f63          	blez	a5,80003b3a <ilock+0x30>
  acquiresleep(&ip->lock);
    80003b20:	0541                	add	a0,a0,16
    80003b22:	00001097          	auipc	ra,0x1
    80003b26:	c7e080e7          	jalr	-898(ra) # 800047a0 <acquiresleep>
  if(ip->valid == 0){
    80003b2a:	40bc                	lw	a5,64(s1)
    80003b2c:	cf99                	beqz	a5,80003b4a <ilock+0x40>
}
    80003b2e:	60e2                	ld	ra,24(sp)
    80003b30:	6442                	ld	s0,16(sp)
    80003b32:	64a2                	ld	s1,8(sp)
    80003b34:	6902                	ld	s2,0(sp)
    80003b36:	6105                	add	sp,sp,32
    80003b38:	8082                	ret
    panic("ilock");
    80003b3a:	00005517          	auipc	a0,0x5
    80003b3e:	ac650513          	add	a0,a0,-1338 # 80008600 <syscalls+0x1a0>
    80003b42:	ffffd097          	auipc	ra,0xffffd
    80003b46:	9fa080e7          	jalr	-1542(ra) # 8000053c <panic>
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003b4a:	40dc                	lw	a5,4(s1)
    80003b4c:	0047d79b          	srlw	a5,a5,0x4
    80003b50:	0001c597          	auipc	a1,0x1c
    80003b54:	7505a583          	lw	a1,1872(a1) # 800202a0 <sb+0x18>
    80003b58:	9dbd                	addw	a1,a1,a5
    80003b5a:	4088                	lw	a0,0(s1)
    80003b5c:	fffff097          	auipc	ra,0xfffff
    80003b60:	79e080e7          	jalr	1950(ra) # 800032fa <bread>
    80003b64:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003b66:	05850593          	add	a1,a0,88
    80003b6a:	40dc                	lw	a5,4(s1)
    80003b6c:	8bbd                	and	a5,a5,15
    80003b6e:	079a                	sll	a5,a5,0x6
    80003b70:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80003b72:	00059783          	lh	a5,0(a1)
    80003b76:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80003b7a:	00259783          	lh	a5,2(a1)
    80003b7e:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80003b82:	00459783          	lh	a5,4(a1)
    80003b86:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80003b8a:	00659783          	lh	a5,6(a1)
    80003b8e:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    80003b92:	459c                	lw	a5,8(a1)
    80003b94:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003b96:	03400613          	li	a2,52
    80003b9a:	05b1                	add	a1,a1,12
    80003b9c:	05048513          	add	a0,s1,80
    80003ba0:	ffffd097          	auipc	ra,0xffffd
    80003ba4:	18a080e7          	jalr	394(ra) # 80000d2a <memmove>
    brelse(bp);
    80003ba8:	854a                	mv	a0,s2
    80003baa:	00000097          	auipc	ra,0x0
    80003bae:	880080e7          	jalr	-1920(ra) # 8000342a <brelse>
    ip->valid = 1;
    80003bb2:	4785                	li	a5,1
    80003bb4:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    80003bb6:	04449783          	lh	a5,68(s1)
    80003bba:	fbb5                	bnez	a5,80003b2e <ilock+0x24>
      panic("ilock: no type");
    80003bbc:	00005517          	auipc	a0,0x5
    80003bc0:	a4c50513          	add	a0,a0,-1460 # 80008608 <syscalls+0x1a8>
    80003bc4:	ffffd097          	auipc	ra,0xffffd
    80003bc8:	978080e7          	jalr	-1672(ra) # 8000053c <panic>

0000000080003bcc <iunlock>:
{
    80003bcc:	1101                	add	sp,sp,-32
    80003bce:	ec06                	sd	ra,24(sp)
    80003bd0:	e822                	sd	s0,16(sp)
    80003bd2:	e426                	sd	s1,8(sp)
    80003bd4:	e04a                	sd	s2,0(sp)
    80003bd6:	1000                	add	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    80003bd8:	c905                	beqz	a0,80003c08 <iunlock+0x3c>
    80003bda:	84aa                	mv	s1,a0
    80003bdc:	01050913          	add	s2,a0,16
    80003be0:	854a                	mv	a0,s2
    80003be2:	00001097          	auipc	ra,0x1
    80003be6:	c58080e7          	jalr	-936(ra) # 8000483a <holdingsleep>
    80003bea:	cd19                	beqz	a0,80003c08 <iunlock+0x3c>
    80003bec:	449c                	lw	a5,8(s1)
    80003bee:	00f05d63          	blez	a5,80003c08 <iunlock+0x3c>
  releasesleep(&ip->lock);
    80003bf2:	854a                	mv	a0,s2
    80003bf4:	00001097          	auipc	ra,0x1
    80003bf8:	c02080e7          	jalr	-1022(ra) # 800047f6 <releasesleep>
}
    80003bfc:	60e2                	ld	ra,24(sp)
    80003bfe:	6442                	ld	s0,16(sp)
    80003c00:	64a2                	ld	s1,8(sp)
    80003c02:	6902                	ld	s2,0(sp)
    80003c04:	6105                	add	sp,sp,32
    80003c06:	8082                	ret
    panic("iunlock");
    80003c08:	00005517          	auipc	a0,0x5
    80003c0c:	a1050513          	add	a0,a0,-1520 # 80008618 <syscalls+0x1b8>
    80003c10:	ffffd097          	auipc	ra,0xffffd
    80003c14:	92c080e7          	jalr	-1748(ra) # 8000053c <panic>

0000000080003c18 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003c18:	7179                	add	sp,sp,-48
    80003c1a:	f406                	sd	ra,40(sp)
    80003c1c:	f022                	sd	s0,32(sp)
    80003c1e:	ec26                	sd	s1,24(sp)
    80003c20:	e84a                	sd	s2,16(sp)
    80003c22:	e44e                	sd	s3,8(sp)
    80003c24:	e052                	sd	s4,0(sp)
    80003c26:	1800                	add	s0,sp,48
    80003c28:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    80003c2a:	05050493          	add	s1,a0,80
    80003c2e:	08050913          	add	s2,a0,128
    80003c32:	a021                	j	80003c3a <itrunc+0x22>
    80003c34:	0491                	add	s1,s1,4
    80003c36:	01248d63          	beq	s1,s2,80003c50 <itrunc+0x38>
    if(ip->addrs[i]){
    80003c3a:	408c                	lw	a1,0(s1)
    80003c3c:	dde5                	beqz	a1,80003c34 <itrunc+0x1c>
      bfree(ip->dev, ip->addrs[i]);
    80003c3e:	0009a503          	lw	a0,0(s3)
    80003c42:	00000097          	auipc	ra,0x0
    80003c46:	8fc080e7          	jalr	-1796(ra) # 8000353e <bfree>
      ip->addrs[i] = 0;
    80003c4a:	0004a023          	sw	zero,0(s1)
    80003c4e:	b7dd                	j	80003c34 <itrunc+0x1c>
    }
  }

  if(ip->addrs[NDIRECT]){
    80003c50:	0809a583          	lw	a1,128(s3)
    80003c54:	e185                	bnez	a1,80003c74 <itrunc+0x5c>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003c56:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003c5a:	854e                	mv	a0,s3
    80003c5c:	00000097          	auipc	ra,0x0
    80003c60:	de2080e7          	jalr	-542(ra) # 80003a3e <iupdate>
}
    80003c64:	70a2                	ld	ra,40(sp)
    80003c66:	7402                	ld	s0,32(sp)
    80003c68:	64e2                	ld	s1,24(sp)
    80003c6a:	6942                	ld	s2,16(sp)
    80003c6c:	69a2                	ld	s3,8(sp)
    80003c6e:	6a02                	ld	s4,0(sp)
    80003c70:	6145                	add	sp,sp,48
    80003c72:	8082                	ret
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80003c74:	0009a503          	lw	a0,0(s3)
    80003c78:	fffff097          	auipc	ra,0xfffff
    80003c7c:	682080e7          	jalr	1666(ra) # 800032fa <bread>
    80003c80:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    80003c82:	05850493          	add	s1,a0,88
    80003c86:	45850913          	add	s2,a0,1112
    80003c8a:	a021                	j	80003c92 <itrunc+0x7a>
    80003c8c:	0491                	add	s1,s1,4
    80003c8e:	01248b63          	beq	s1,s2,80003ca4 <itrunc+0x8c>
      if(a[j])
    80003c92:	408c                	lw	a1,0(s1)
    80003c94:	dde5                	beqz	a1,80003c8c <itrunc+0x74>
        bfree(ip->dev, a[j]);
    80003c96:	0009a503          	lw	a0,0(s3)
    80003c9a:	00000097          	auipc	ra,0x0
    80003c9e:	8a4080e7          	jalr	-1884(ra) # 8000353e <bfree>
    80003ca2:	b7ed                	j	80003c8c <itrunc+0x74>
    brelse(bp);
    80003ca4:	8552                	mv	a0,s4
    80003ca6:	fffff097          	auipc	ra,0xfffff
    80003caa:	784080e7          	jalr	1924(ra) # 8000342a <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003cae:	0809a583          	lw	a1,128(s3)
    80003cb2:	0009a503          	lw	a0,0(s3)
    80003cb6:	00000097          	auipc	ra,0x0
    80003cba:	888080e7          	jalr	-1912(ra) # 8000353e <bfree>
    ip->addrs[NDIRECT] = 0;
    80003cbe:	0809a023          	sw	zero,128(s3)
    80003cc2:	bf51                	j	80003c56 <itrunc+0x3e>

0000000080003cc4 <iput>:
{
    80003cc4:	1101                	add	sp,sp,-32
    80003cc6:	ec06                	sd	ra,24(sp)
    80003cc8:	e822                	sd	s0,16(sp)
    80003cca:	e426                	sd	s1,8(sp)
    80003ccc:	e04a                	sd	s2,0(sp)
    80003cce:	1000                	add	s0,sp,32
    80003cd0:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003cd2:	0001c517          	auipc	a0,0x1c
    80003cd6:	5d650513          	add	a0,a0,1494 # 800202a8 <itable>
    80003cda:	ffffd097          	auipc	ra,0xffffd
    80003cde:	ef8080e7          	jalr	-264(ra) # 80000bd2 <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003ce2:	4498                	lw	a4,8(s1)
    80003ce4:	4785                	li	a5,1
    80003ce6:	02f70363          	beq	a4,a5,80003d0c <iput+0x48>
  ip->ref--;
    80003cea:	449c                	lw	a5,8(s1)
    80003cec:	37fd                	addw	a5,a5,-1
    80003cee:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003cf0:	0001c517          	auipc	a0,0x1c
    80003cf4:	5b850513          	add	a0,a0,1464 # 800202a8 <itable>
    80003cf8:	ffffd097          	auipc	ra,0xffffd
    80003cfc:	f8e080e7          	jalr	-114(ra) # 80000c86 <release>
}
    80003d00:	60e2                	ld	ra,24(sp)
    80003d02:	6442                	ld	s0,16(sp)
    80003d04:	64a2                	ld	s1,8(sp)
    80003d06:	6902                	ld	s2,0(sp)
    80003d08:	6105                	add	sp,sp,32
    80003d0a:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003d0c:	40bc                	lw	a5,64(s1)
    80003d0e:	dff1                	beqz	a5,80003cea <iput+0x26>
    80003d10:	04a49783          	lh	a5,74(s1)
    80003d14:	fbf9                	bnez	a5,80003cea <iput+0x26>
    acquiresleep(&ip->lock);
    80003d16:	01048913          	add	s2,s1,16
    80003d1a:	854a                	mv	a0,s2
    80003d1c:	00001097          	auipc	ra,0x1
    80003d20:	a84080e7          	jalr	-1404(ra) # 800047a0 <acquiresleep>
    release(&itable.lock);
    80003d24:	0001c517          	auipc	a0,0x1c
    80003d28:	58450513          	add	a0,a0,1412 # 800202a8 <itable>
    80003d2c:	ffffd097          	auipc	ra,0xffffd
    80003d30:	f5a080e7          	jalr	-166(ra) # 80000c86 <release>
    itrunc(ip);
    80003d34:	8526                	mv	a0,s1
    80003d36:	00000097          	auipc	ra,0x0
    80003d3a:	ee2080e7          	jalr	-286(ra) # 80003c18 <itrunc>
    ip->type = 0;
    80003d3e:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    80003d42:	8526                	mv	a0,s1
    80003d44:	00000097          	auipc	ra,0x0
    80003d48:	cfa080e7          	jalr	-774(ra) # 80003a3e <iupdate>
    ip->valid = 0;
    80003d4c:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    80003d50:	854a                	mv	a0,s2
    80003d52:	00001097          	auipc	ra,0x1
    80003d56:	aa4080e7          	jalr	-1372(ra) # 800047f6 <releasesleep>
    acquire(&itable.lock);
    80003d5a:	0001c517          	auipc	a0,0x1c
    80003d5e:	54e50513          	add	a0,a0,1358 # 800202a8 <itable>
    80003d62:	ffffd097          	auipc	ra,0xffffd
    80003d66:	e70080e7          	jalr	-400(ra) # 80000bd2 <acquire>
    80003d6a:	b741                	j	80003cea <iput+0x26>

0000000080003d6c <iunlockput>:
{
    80003d6c:	1101                	add	sp,sp,-32
    80003d6e:	ec06                	sd	ra,24(sp)
    80003d70:	e822                	sd	s0,16(sp)
    80003d72:	e426                	sd	s1,8(sp)
    80003d74:	1000                	add	s0,sp,32
    80003d76:	84aa                	mv	s1,a0
  iunlock(ip);
    80003d78:	00000097          	auipc	ra,0x0
    80003d7c:	e54080e7          	jalr	-428(ra) # 80003bcc <iunlock>
  iput(ip);
    80003d80:	8526                	mv	a0,s1
    80003d82:	00000097          	auipc	ra,0x0
    80003d86:	f42080e7          	jalr	-190(ra) # 80003cc4 <iput>
}
    80003d8a:	60e2                	ld	ra,24(sp)
    80003d8c:	6442                	ld	s0,16(sp)
    80003d8e:	64a2                	ld	s1,8(sp)
    80003d90:	6105                	add	sp,sp,32
    80003d92:	8082                	ret

0000000080003d94 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003d94:	1141                	add	sp,sp,-16
    80003d96:	e422                	sd	s0,8(sp)
    80003d98:	0800                	add	s0,sp,16
  st->dev = ip->dev;
    80003d9a:	411c                	lw	a5,0(a0)
    80003d9c:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003d9e:	415c                	lw	a5,4(a0)
    80003da0:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003da2:	04451783          	lh	a5,68(a0)
    80003da6:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003daa:	04a51783          	lh	a5,74(a0)
    80003dae:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003db2:	04c56783          	lwu	a5,76(a0)
    80003db6:	e99c                	sd	a5,16(a1)
}
    80003db8:	6422                	ld	s0,8(sp)
    80003dba:	0141                	add	sp,sp,16
    80003dbc:	8082                	ret

0000000080003dbe <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003dbe:	457c                	lw	a5,76(a0)
    80003dc0:	0ed7e963          	bltu	a5,a3,80003eb2 <readi+0xf4>
{
    80003dc4:	7159                	add	sp,sp,-112
    80003dc6:	f486                	sd	ra,104(sp)
    80003dc8:	f0a2                	sd	s0,96(sp)
    80003dca:	eca6                	sd	s1,88(sp)
    80003dcc:	e8ca                	sd	s2,80(sp)
    80003dce:	e4ce                	sd	s3,72(sp)
    80003dd0:	e0d2                	sd	s4,64(sp)
    80003dd2:	fc56                	sd	s5,56(sp)
    80003dd4:	f85a                	sd	s6,48(sp)
    80003dd6:	f45e                	sd	s7,40(sp)
    80003dd8:	f062                	sd	s8,32(sp)
    80003dda:	ec66                	sd	s9,24(sp)
    80003ddc:	e86a                	sd	s10,16(sp)
    80003dde:	e46e                	sd	s11,8(sp)
    80003de0:	1880                	add	s0,sp,112
    80003de2:	8b2a                	mv	s6,a0
    80003de4:	8bae                	mv	s7,a1
    80003de6:	8a32                	mv	s4,a2
    80003de8:	84b6                	mv	s1,a3
    80003dea:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    80003dec:	9f35                	addw	a4,a4,a3
    return 0;
    80003dee:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80003df0:	0ad76063          	bltu	a4,a3,80003e90 <readi+0xd2>
  if(off + n > ip->size)
    80003df4:	00e7f463          	bgeu	a5,a4,80003dfc <readi+0x3e>
    n = ip->size - off;
    80003df8:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003dfc:	0a0a8963          	beqz	s5,80003eae <readi+0xf0>
    80003e00:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80003e02:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003e06:	5c7d                	li	s8,-1
    80003e08:	a82d                	j	80003e42 <readi+0x84>
    80003e0a:	020d1d93          	sll	s11,s10,0x20
    80003e0e:	020ddd93          	srl	s11,s11,0x20
    80003e12:	05890613          	add	a2,s2,88
    80003e16:	86ee                	mv	a3,s11
    80003e18:	963a                	add	a2,a2,a4
    80003e1a:	85d2                	mv	a1,s4
    80003e1c:	855e                	mv	a0,s7
    80003e1e:	ffffe097          	auipc	ra,0xffffe
    80003e22:	6c0080e7          	jalr	1728(ra) # 800024de <either_copyout>
    80003e26:	05850d63          	beq	a0,s8,80003e80 <readi+0xc2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80003e2a:	854a                	mv	a0,s2
    80003e2c:	fffff097          	auipc	ra,0xfffff
    80003e30:	5fe080e7          	jalr	1534(ra) # 8000342a <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003e34:	013d09bb          	addw	s3,s10,s3
    80003e38:	009d04bb          	addw	s1,s10,s1
    80003e3c:	9a6e                	add	s4,s4,s11
    80003e3e:	0559f763          	bgeu	s3,s5,80003e8c <readi+0xce>
    uint addr = bmap(ip, off/BSIZE);
    80003e42:	00a4d59b          	srlw	a1,s1,0xa
    80003e46:	855a                	mv	a0,s6
    80003e48:	00000097          	auipc	ra,0x0
    80003e4c:	8a4080e7          	jalr	-1884(ra) # 800036ec <bmap>
    80003e50:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    80003e54:	cd85                	beqz	a1,80003e8c <readi+0xce>
    bp = bread(ip->dev, addr);
    80003e56:	000b2503          	lw	a0,0(s6)
    80003e5a:	fffff097          	auipc	ra,0xfffff
    80003e5e:	4a0080e7          	jalr	1184(ra) # 800032fa <bread>
    80003e62:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003e64:	3ff4f713          	and	a4,s1,1023
    80003e68:	40ec87bb          	subw	a5,s9,a4
    80003e6c:	413a86bb          	subw	a3,s5,s3
    80003e70:	8d3e                	mv	s10,a5
    80003e72:	2781                	sext.w	a5,a5
    80003e74:	0006861b          	sext.w	a2,a3
    80003e78:	f8f679e3          	bgeu	a2,a5,80003e0a <readi+0x4c>
    80003e7c:	8d36                	mv	s10,a3
    80003e7e:	b771                	j	80003e0a <readi+0x4c>
      brelse(bp);
    80003e80:	854a                	mv	a0,s2
    80003e82:	fffff097          	auipc	ra,0xfffff
    80003e86:	5a8080e7          	jalr	1448(ra) # 8000342a <brelse>
      tot = -1;
    80003e8a:	59fd                	li	s3,-1
  }
  return tot;
    80003e8c:	0009851b          	sext.w	a0,s3
}
    80003e90:	70a6                	ld	ra,104(sp)
    80003e92:	7406                	ld	s0,96(sp)
    80003e94:	64e6                	ld	s1,88(sp)
    80003e96:	6946                	ld	s2,80(sp)
    80003e98:	69a6                	ld	s3,72(sp)
    80003e9a:	6a06                	ld	s4,64(sp)
    80003e9c:	7ae2                	ld	s5,56(sp)
    80003e9e:	7b42                	ld	s6,48(sp)
    80003ea0:	7ba2                	ld	s7,40(sp)
    80003ea2:	7c02                	ld	s8,32(sp)
    80003ea4:	6ce2                	ld	s9,24(sp)
    80003ea6:	6d42                	ld	s10,16(sp)
    80003ea8:	6da2                	ld	s11,8(sp)
    80003eaa:	6165                	add	sp,sp,112
    80003eac:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003eae:	89d6                	mv	s3,s5
    80003eb0:	bff1                	j	80003e8c <readi+0xce>
    return 0;
    80003eb2:	4501                	li	a0,0
}
    80003eb4:	8082                	ret

0000000080003eb6 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003eb6:	457c                	lw	a5,76(a0)
    80003eb8:	10d7e863          	bltu	a5,a3,80003fc8 <writei+0x112>
{
    80003ebc:	7159                	add	sp,sp,-112
    80003ebe:	f486                	sd	ra,104(sp)
    80003ec0:	f0a2                	sd	s0,96(sp)
    80003ec2:	eca6                	sd	s1,88(sp)
    80003ec4:	e8ca                	sd	s2,80(sp)
    80003ec6:	e4ce                	sd	s3,72(sp)
    80003ec8:	e0d2                	sd	s4,64(sp)
    80003eca:	fc56                	sd	s5,56(sp)
    80003ecc:	f85a                	sd	s6,48(sp)
    80003ece:	f45e                	sd	s7,40(sp)
    80003ed0:	f062                	sd	s8,32(sp)
    80003ed2:	ec66                	sd	s9,24(sp)
    80003ed4:	e86a                	sd	s10,16(sp)
    80003ed6:	e46e                	sd	s11,8(sp)
    80003ed8:	1880                	add	s0,sp,112
    80003eda:	8aaa                	mv	s5,a0
    80003edc:	8bae                	mv	s7,a1
    80003ede:	8a32                	mv	s4,a2
    80003ee0:	8936                	mv	s2,a3
    80003ee2:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80003ee4:	00e687bb          	addw	a5,a3,a4
    80003ee8:	0ed7e263          	bltu	a5,a3,80003fcc <writei+0x116>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    80003eec:	00043737          	lui	a4,0x43
    80003ef0:	0ef76063          	bltu	a4,a5,80003fd0 <writei+0x11a>
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003ef4:	0c0b0863          	beqz	s6,80003fc4 <writei+0x10e>
    80003ef8:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80003efa:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003efe:	5c7d                	li	s8,-1
    80003f00:	a091                	j	80003f44 <writei+0x8e>
    80003f02:	020d1d93          	sll	s11,s10,0x20
    80003f06:	020ddd93          	srl	s11,s11,0x20
    80003f0a:	05848513          	add	a0,s1,88
    80003f0e:	86ee                	mv	a3,s11
    80003f10:	8652                	mv	a2,s4
    80003f12:	85de                	mv	a1,s7
    80003f14:	953a                	add	a0,a0,a4
    80003f16:	ffffe097          	auipc	ra,0xffffe
    80003f1a:	61e080e7          	jalr	1566(ra) # 80002534 <either_copyin>
    80003f1e:	07850263          	beq	a0,s8,80003f82 <writei+0xcc>
      brelse(bp);
      break;
    }
    log_write(bp);
    80003f22:	8526                	mv	a0,s1
    80003f24:	00000097          	auipc	ra,0x0
    80003f28:	75e080e7          	jalr	1886(ra) # 80004682 <log_write>
    brelse(bp);
    80003f2c:	8526                	mv	a0,s1
    80003f2e:	fffff097          	auipc	ra,0xfffff
    80003f32:	4fc080e7          	jalr	1276(ra) # 8000342a <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003f36:	013d09bb          	addw	s3,s10,s3
    80003f3a:	012d093b          	addw	s2,s10,s2
    80003f3e:	9a6e                	add	s4,s4,s11
    80003f40:	0569f663          	bgeu	s3,s6,80003f8c <writei+0xd6>
    uint addr = bmap(ip, off/BSIZE);
    80003f44:	00a9559b          	srlw	a1,s2,0xa
    80003f48:	8556                	mv	a0,s5
    80003f4a:	fffff097          	auipc	ra,0xfffff
    80003f4e:	7a2080e7          	jalr	1954(ra) # 800036ec <bmap>
    80003f52:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    80003f56:	c99d                	beqz	a1,80003f8c <writei+0xd6>
    bp = bread(ip->dev, addr);
    80003f58:	000aa503          	lw	a0,0(s5)
    80003f5c:	fffff097          	auipc	ra,0xfffff
    80003f60:	39e080e7          	jalr	926(ra) # 800032fa <bread>
    80003f64:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003f66:	3ff97713          	and	a4,s2,1023
    80003f6a:	40ec87bb          	subw	a5,s9,a4
    80003f6e:	413b06bb          	subw	a3,s6,s3
    80003f72:	8d3e                	mv	s10,a5
    80003f74:	2781                	sext.w	a5,a5
    80003f76:	0006861b          	sext.w	a2,a3
    80003f7a:	f8f674e3          	bgeu	a2,a5,80003f02 <writei+0x4c>
    80003f7e:	8d36                	mv	s10,a3
    80003f80:	b749                	j	80003f02 <writei+0x4c>
      brelse(bp);
    80003f82:	8526                	mv	a0,s1
    80003f84:	fffff097          	auipc	ra,0xfffff
    80003f88:	4a6080e7          	jalr	1190(ra) # 8000342a <brelse>
  }

  if(off > ip->size)
    80003f8c:	04caa783          	lw	a5,76(s5)
    80003f90:	0127f463          	bgeu	a5,s2,80003f98 <writei+0xe2>
    ip->size = off;
    80003f94:	052aa623          	sw	s2,76(s5)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003f98:	8556                	mv	a0,s5
    80003f9a:	00000097          	auipc	ra,0x0
    80003f9e:	aa4080e7          	jalr	-1372(ra) # 80003a3e <iupdate>

  return tot;
    80003fa2:	0009851b          	sext.w	a0,s3
}
    80003fa6:	70a6                	ld	ra,104(sp)
    80003fa8:	7406                	ld	s0,96(sp)
    80003faa:	64e6                	ld	s1,88(sp)
    80003fac:	6946                	ld	s2,80(sp)
    80003fae:	69a6                	ld	s3,72(sp)
    80003fb0:	6a06                	ld	s4,64(sp)
    80003fb2:	7ae2                	ld	s5,56(sp)
    80003fb4:	7b42                	ld	s6,48(sp)
    80003fb6:	7ba2                	ld	s7,40(sp)
    80003fb8:	7c02                	ld	s8,32(sp)
    80003fba:	6ce2                	ld	s9,24(sp)
    80003fbc:	6d42                	ld	s10,16(sp)
    80003fbe:	6da2                	ld	s11,8(sp)
    80003fc0:	6165                	add	sp,sp,112
    80003fc2:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003fc4:	89da                	mv	s3,s6
    80003fc6:	bfc9                	j	80003f98 <writei+0xe2>
    return -1;
    80003fc8:	557d                	li	a0,-1
}
    80003fca:	8082                	ret
    return -1;
    80003fcc:	557d                	li	a0,-1
    80003fce:	bfe1                	j	80003fa6 <writei+0xf0>
    return -1;
    80003fd0:	557d                	li	a0,-1
    80003fd2:	bfd1                	j	80003fa6 <writei+0xf0>

0000000080003fd4 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003fd4:	1141                	add	sp,sp,-16
    80003fd6:	e406                	sd	ra,8(sp)
    80003fd8:	e022                	sd	s0,0(sp)
    80003fda:	0800                	add	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003fdc:	4639                	li	a2,14
    80003fde:	ffffd097          	auipc	ra,0xffffd
    80003fe2:	dc0080e7          	jalr	-576(ra) # 80000d9e <strncmp>
}
    80003fe6:	60a2                	ld	ra,8(sp)
    80003fe8:	6402                	ld	s0,0(sp)
    80003fea:	0141                	add	sp,sp,16
    80003fec:	8082                	ret

0000000080003fee <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003fee:	7139                	add	sp,sp,-64
    80003ff0:	fc06                	sd	ra,56(sp)
    80003ff2:	f822                	sd	s0,48(sp)
    80003ff4:	f426                	sd	s1,40(sp)
    80003ff6:	f04a                	sd	s2,32(sp)
    80003ff8:	ec4e                	sd	s3,24(sp)
    80003ffa:	e852                	sd	s4,16(sp)
    80003ffc:	0080                	add	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    80003ffe:	04451703          	lh	a4,68(a0)
    80004002:	4785                	li	a5,1
    80004004:	00f71a63          	bne	a4,a5,80004018 <dirlookup+0x2a>
    80004008:	892a                	mv	s2,a0
    8000400a:	89ae                	mv	s3,a1
    8000400c:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    8000400e:	457c                	lw	a5,76(a0)
    80004010:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80004012:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    80004014:	e79d                	bnez	a5,80004042 <dirlookup+0x54>
    80004016:	a8a5                	j	8000408e <dirlookup+0xa0>
    panic("dirlookup not DIR");
    80004018:	00004517          	auipc	a0,0x4
    8000401c:	60850513          	add	a0,a0,1544 # 80008620 <syscalls+0x1c0>
    80004020:	ffffc097          	auipc	ra,0xffffc
    80004024:	51c080e7          	jalr	1308(ra) # 8000053c <panic>
      panic("dirlookup read");
    80004028:	00004517          	auipc	a0,0x4
    8000402c:	61050513          	add	a0,a0,1552 # 80008638 <syscalls+0x1d8>
    80004030:	ffffc097          	auipc	ra,0xffffc
    80004034:	50c080e7          	jalr	1292(ra) # 8000053c <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80004038:	24c1                	addw	s1,s1,16
    8000403a:	04c92783          	lw	a5,76(s2)
    8000403e:	04f4f763          	bgeu	s1,a5,8000408c <dirlookup+0x9e>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004042:	4741                	li	a4,16
    80004044:	86a6                	mv	a3,s1
    80004046:	fc040613          	add	a2,s0,-64
    8000404a:	4581                	li	a1,0
    8000404c:	854a                	mv	a0,s2
    8000404e:	00000097          	auipc	ra,0x0
    80004052:	d70080e7          	jalr	-656(ra) # 80003dbe <readi>
    80004056:	47c1                	li	a5,16
    80004058:	fcf518e3          	bne	a0,a5,80004028 <dirlookup+0x3a>
    if(de.inum == 0)
    8000405c:	fc045783          	lhu	a5,-64(s0)
    80004060:	dfe1                	beqz	a5,80004038 <dirlookup+0x4a>
    if(namecmp(name, de.name) == 0){
    80004062:	fc240593          	add	a1,s0,-62
    80004066:	854e                	mv	a0,s3
    80004068:	00000097          	auipc	ra,0x0
    8000406c:	f6c080e7          	jalr	-148(ra) # 80003fd4 <namecmp>
    80004070:	f561                	bnez	a0,80004038 <dirlookup+0x4a>
      if(poff)
    80004072:	000a0463          	beqz	s4,8000407a <dirlookup+0x8c>
        *poff = off;
    80004076:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    8000407a:	fc045583          	lhu	a1,-64(s0)
    8000407e:	00092503          	lw	a0,0(s2)
    80004082:	fffff097          	auipc	ra,0xfffff
    80004086:	754080e7          	jalr	1876(ra) # 800037d6 <iget>
    8000408a:	a011                	j	8000408e <dirlookup+0xa0>
  return 0;
    8000408c:	4501                	li	a0,0
}
    8000408e:	70e2                	ld	ra,56(sp)
    80004090:	7442                	ld	s0,48(sp)
    80004092:	74a2                	ld	s1,40(sp)
    80004094:	7902                	ld	s2,32(sp)
    80004096:	69e2                	ld	s3,24(sp)
    80004098:	6a42                	ld	s4,16(sp)
    8000409a:	6121                	add	sp,sp,64
    8000409c:	8082                	ret

000000008000409e <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    8000409e:	711d                	add	sp,sp,-96
    800040a0:	ec86                	sd	ra,88(sp)
    800040a2:	e8a2                	sd	s0,80(sp)
    800040a4:	e4a6                	sd	s1,72(sp)
    800040a6:	e0ca                	sd	s2,64(sp)
    800040a8:	fc4e                	sd	s3,56(sp)
    800040aa:	f852                	sd	s4,48(sp)
    800040ac:	f456                	sd	s5,40(sp)
    800040ae:	f05a                	sd	s6,32(sp)
    800040b0:	ec5e                	sd	s7,24(sp)
    800040b2:	e862                	sd	s8,16(sp)
    800040b4:	e466                	sd	s9,8(sp)
    800040b6:	1080                	add	s0,sp,96
    800040b8:	84aa                	mv	s1,a0
    800040ba:	8b2e                	mv	s6,a1
    800040bc:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    800040be:	00054703          	lbu	a4,0(a0)
    800040c2:	02f00793          	li	a5,47
    800040c6:	02f70263          	beq	a4,a5,800040ea <namex+0x4c>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    800040ca:	ffffe097          	auipc	ra,0xffffe
    800040ce:	8e4080e7          	jalr	-1820(ra) # 800019ae <myproc>
    800040d2:	15053503          	ld	a0,336(a0)
    800040d6:	00000097          	auipc	ra,0x0
    800040da:	9f6080e7          	jalr	-1546(ra) # 80003acc <idup>
    800040de:	8a2a                	mv	s4,a0
  while(*path == '/')
    800040e0:	02f00913          	li	s2,47
  if(len >= DIRSIZ)
    800040e4:	4c35                	li	s8,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    800040e6:	4b85                	li	s7,1
    800040e8:	a875                	j	800041a4 <namex+0x106>
    ip = iget(ROOTDEV, ROOTINO);
    800040ea:	4585                	li	a1,1
    800040ec:	4505                	li	a0,1
    800040ee:	fffff097          	auipc	ra,0xfffff
    800040f2:	6e8080e7          	jalr	1768(ra) # 800037d6 <iget>
    800040f6:	8a2a                	mv	s4,a0
    800040f8:	b7e5                	j	800040e0 <namex+0x42>
      iunlockput(ip);
    800040fa:	8552                	mv	a0,s4
    800040fc:	00000097          	auipc	ra,0x0
    80004100:	c70080e7          	jalr	-912(ra) # 80003d6c <iunlockput>
      return 0;
    80004104:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80004106:	8552                	mv	a0,s4
    80004108:	60e6                	ld	ra,88(sp)
    8000410a:	6446                	ld	s0,80(sp)
    8000410c:	64a6                	ld	s1,72(sp)
    8000410e:	6906                	ld	s2,64(sp)
    80004110:	79e2                	ld	s3,56(sp)
    80004112:	7a42                	ld	s4,48(sp)
    80004114:	7aa2                	ld	s5,40(sp)
    80004116:	7b02                	ld	s6,32(sp)
    80004118:	6be2                	ld	s7,24(sp)
    8000411a:	6c42                	ld	s8,16(sp)
    8000411c:	6ca2                	ld	s9,8(sp)
    8000411e:	6125                	add	sp,sp,96
    80004120:	8082                	ret
      iunlock(ip);
    80004122:	8552                	mv	a0,s4
    80004124:	00000097          	auipc	ra,0x0
    80004128:	aa8080e7          	jalr	-1368(ra) # 80003bcc <iunlock>
      return ip;
    8000412c:	bfe9                	j	80004106 <namex+0x68>
      iunlockput(ip);
    8000412e:	8552                	mv	a0,s4
    80004130:	00000097          	auipc	ra,0x0
    80004134:	c3c080e7          	jalr	-964(ra) # 80003d6c <iunlockput>
      return 0;
    80004138:	8a4e                	mv	s4,s3
    8000413a:	b7f1                	j	80004106 <namex+0x68>
  len = path - s;
    8000413c:	40998633          	sub	a2,s3,s1
    80004140:	00060c9b          	sext.w	s9,a2
  if(len >= DIRSIZ)
    80004144:	099c5863          	bge	s8,s9,800041d4 <namex+0x136>
    memmove(name, s, DIRSIZ);
    80004148:	4639                	li	a2,14
    8000414a:	85a6                	mv	a1,s1
    8000414c:	8556                	mv	a0,s5
    8000414e:	ffffd097          	auipc	ra,0xffffd
    80004152:	bdc080e7          	jalr	-1060(ra) # 80000d2a <memmove>
    80004156:	84ce                	mv	s1,s3
  while(*path == '/')
    80004158:	0004c783          	lbu	a5,0(s1)
    8000415c:	01279763          	bne	a5,s2,8000416a <namex+0xcc>
    path++;
    80004160:	0485                	add	s1,s1,1
  while(*path == '/')
    80004162:	0004c783          	lbu	a5,0(s1)
    80004166:	ff278de3          	beq	a5,s2,80004160 <namex+0xc2>
    ilock(ip);
    8000416a:	8552                	mv	a0,s4
    8000416c:	00000097          	auipc	ra,0x0
    80004170:	99e080e7          	jalr	-1634(ra) # 80003b0a <ilock>
    if(ip->type != T_DIR){
    80004174:	044a1783          	lh	a5,68(s4)
    80004178:	f97791e3          	bne	a5,s7,800040fa <namex+0x5c>
    if(nameiparent && *path == '\0'){
    8000417c:	000b0563          	beqz	s6,80004186 <namex+0xe8>
    80004180:	0004c783          	lbu	a5,0(s1)
    80004184:	dfd9                	beqz	a5,80004122 <namex+0x84>
    if((next = dirlookup(ip, name, 0)) == 0){
    80004186:	4601                	li	a2,0
    80004188:	85d6                	mv	a1,s5
    8000418a:	8552                	mv	a0,s4
    8000418c:	00000097          	auipc	ra,0x0
    80004190:	e62080e7          	jalr	-414(ra) # 80003fee <dirlookup>
    80004194:	89aa                	mv	s3,a0
    80004196:	dd41                	beqz	a0,8000412e <namex+0x90>
    iunlockput(ip);
    80004198:	8552                	mv	a0,s4
    8000419a:	00000097          	auipc	ra,0x0
    8000419e:	bd2080e7          	jalr	-1070(ra) # 80003d6c <iunlockput>
    ip = next;
    800041a2:	8a4e                	mv	s4,s3
  while(*path == '/')
    800041a4:	0004c783          	lbu	a5,0(s1)
    800041a8:	01279763          	bne	a5,s2,800041b6 <namex+0x118>
    path++;
    800041ac:	0485                	add	s1,s1,1
  while(*path == '/')
    800041ae:	0004c783          	lbu	a5,0(s1)
    800041b2:	ff278de3          	beq	a5,s2,800041ac <namex+0x10e>
  if(*path == 0)
    800041b6:	cb9d                	beqz	a5,800041ec <namex+0x14e>
  while(*path != '/' && *path != 0)
    800041b8:	0004c783          	lbu	a5,0(s1)
    800041bc:	89a6                	mv	s3,s1
  len = path - s;
    800041be:	4c81                	li	s9,0
    800041c0:	4601                	li	a2,0
  while(*path != '/' && *path != 0)
    800041c2:	01278963          	beq	a5,s2,800041d4 <namex+0x136>
    800041c6:	dbbd                	beqz	a5,8000413c <namex+0x9e>
    path++;
    800041c8:	0985                	add	s3,s3,1
  while(*path != '/' && *path != 0)
    800041ca:	0009c783          	lbu	a5,0(s3)
    800041ce:	ff279ce3          	bne	a5,s2,800041c6 <namex+0x128>
    800041d2:	b7ad                	j	8000413c <namex+0x9e>
    memmove(name, s, len);
    800041d4:	2601                	sext.w	a2,a2
    800041d6:	85a6                	mv	a1,s1
    800041d8:	8556                	mv	a0,s5
    800041da:	ffffd097          	auipc	ra,0xffffd
    800041de:	b50080e7          	jalr	-1200(ra) # 80000d2a <memmove>
    name[len] = 0;
    800041e2:	9cd6                	add	s9,s9,s5
    800041e4:	000c8023          	sb	zero,0(s9) # 2000 <_entry-0x7fffe000>
    800041e8:	84ce                	mv	s1,s3
    800041ea:	b7bd                	j	80004158 <namex+0xba>
  if(nameiparent){
    800041ec:	f00b0de3          	beqz	s6,80004106 <namex+0x68>
    iput(ip);
    800041f0:	8552                	mv	a0,s4
    800041f2:	00000097          	auipc	ra,0x0
    800041f6:	ad2080e7          	jalr	-1326(ra) # 80003cc4 <iput>
    return 0;
    800041fa:	4a01                	li	s4,0
    800041fc:	b729                	j	80004106 <namex+0x68>

00000000800041fe <dirlink>:
{
    800041fe:	7139                	add	sp,sp,-64
    80004200:	fc06                	sd	ra,56(sp)
    80004202:	f822                	sd	s0,48(sp)
    80004204:	f426                	sd	s1,40(sp)
    80004206:	f04a                	sd	s2,32(sp)
    80004208:	ec4e                	sd	s3,24(sp)
    8000420a:	e852                	sd	s4,16(sp)
    8000420c:	0080                	add	s0,sp,64
    8000420e:	892a                	mv	s2,a0
    80004210:	8a2e                	mv	s4,a1
    80004212:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80004214:	4601                	li	a2,0
    80004216:	00000097          	auipc	ra,0x0
    8000421a:	dd8080e7          	jalr	-552(ra) # 80003fee <dirlookup>
    8000421e:	e93d                	bnez	a0,80004294 <dirlink+0x96>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80004220:	04c92483          	lw	s1,76(s2)
    80004224:	c49d                	beqz	s1,80004252 <dirlink+0x54>
    80004226:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004228:	4741                	li	a4,16
    8000422a:	86a6                	mv	a3,s1
    8000422c:	fc040613          	add	a2,s0,-64
    80004230:	4581                	li	a1,0
    80004232:	854a                	mv	a0,s2
    80004234:	00000097          	auipc	ra,0x0
    80004238:	b8a080e7          	jalr	-1142(ra) # 80003dbe <readi>
    8000423c:	47c1                	li	a5,16
    8000423e:	06f51163          	bne	a0,a5,800042a0 <dirlink+0xa2>
    if(de.inum == 0)
    80004242:	fc045783          	lhu	a5,-64(s0)
    80004246:	c791                	beqz	a5,80004252 <dirlink+0x54>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80004248:	24c1                	addw	s1,s1,16
    8000424a:	04c92783          	lw	a5,76(s2)
    8000424e:	fcf4ede3          	bltu	s1,a5,80004228 <dirlink+0x2a>
  strncpy(de.name, name, DIRSIZ);
    80004252:	4639                	li	a2,14
    80004254:	85d2                	mv	a1,s4
    80004256:	fc240513          	add	a0,s0,-62
    8000425a:	ffffd097          	auipc	ra,0xffffd
    8000425e:	b80080e7          	jalr	-1152(ra) # 80000dda <strncpy>
  de.inum = inum;
    80004262:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004266:	4741                	li	a4,16
    80004268:	86a6                	mv	a3,s1
    8000426a:	fc040613          	add	a2,s0,-64
    8000426e:	4581                	li	a1,0
    80004270:	854a                	mv	a0,s2
    80004272:	00000097          	auipc	ra,0x0
    80004276:	c44080e7          	jalr	-956(ra) # 80003eb6 <writei>
    8000427a:	1541                	add	a0,a0,-16
    8000427c:	00a03533          	snez	a0,a0
    80004280:	40a00533          	neg	a0,a0
}
    80004284:	70e2                	ld	ra,56(sp)
    80004286:	7442                	ld	s0,48(sp)
    80004288:	74a2                	ld	s1,40(sp)
    8000428a:	7902                	ld	s2,32(sp)
    8000428c:	69e2                	ld	s3,24(sp)
    8000428e:	6a42                	ld	s4,16(sp)
    80004290:	6121                	add	sp,sp,64
    80004292:	8082                	ret
    iput(ip);
    80004294:	00000097          	auipc	ra,0x0
    80004298:	a30080e7          	jalr	-1488(ra) # 80003cc4 <iput>
    return -1;
    8000429c:	557d                	li	a0,-1
    8000429e:	b7dd                	j	80004284 <dirlink+0x86>
      panic("dirlink read");
    800042a0:	00004517          	auipc	a0,0x4
    800042a4:	3a850513          	add	a0,a0,936 # 80008648 <syscalls+0x1e8>
    800042a8:	ffffc097          	auipc	ra,0xffffc
    800042ac:	294080e7          	jalr	660(ra) # 8000053c <panic>

00000000800042b0 <namei>:

struct inode*
namei(char *path)
{
    800042b0:	1101                	add	sp,sp,-32
    800042b2:	ec06                	sd	ra,24(sp)
    800042b4:	e822                	sd	s0,16(sp)
    800042b6:	1000                	add	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    800042b8:	fe040613          	add	a2,s0,-32
    800042bc:	4581                	li	a1,0
    800042be:	00000097          	auipc	ra,0x0
    800042c2:	de0080e7          	jalr	-544(ra) # 8000409e <namex>
}
    800042c6:	60e2                	ld	ra,24(sp)
    800042c8:	6442                	ld	s0,16(sp)
    800042ca:	6105                	add	sp,sp,32
    800042cc:	8082                	ret

00000000800042ce <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    800042ce:	1141                	add	sp,sp,-16
    800042d0:	e406                	sd	ra,8(sp)
    800042d2:	e022                	sd	s0,0(sp)
    800042d4:	0800                	add	s0,sp,16
    800042d6:	862e                	mv	a2,a1
  return namex(path, 1, name);
    800042d8:	4585                	li	a1,1
    800042da:	00000097          	auipc	ra,0x0
    800042de:	dc4080e7          	jalr	-572(ra) # 8000409e <namex>
}
    800042e2:	60a2                	ld	ra,8(sp)
    800042e4:	6402                	ld	s0,0(sp)
    800042e6:	0141                	add	sp,sp,16
    800042e8:	8082                	ret

00000000800042ea <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    800042ea:	1101                	add	sp,sp,-32
    800042ec:	ec06                	sd	ra,24(sp)
    800042ee:	e822                	sd	s0,16(sp)
    800042f0:	e426                	sd	s1,8(sp)
    800042f2:	e04a                	sd	s2,0(sp)
    800042f4:	1000                	add	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    800042f6:	0001e917          	auipc	s2,0x1e
    800042fa:	a5a90913          	add	s2,s2,-1446 # 80021d50 <log>
    800042fe:	01892583          	lw	a1,24(s2)
    80004302:	02892503          	lw	a0,40(s2)
    80004306:	fffff097          	auipc	ra,0xfffff
    8000430a:	ff4080e7          	jalr	-12(ra) # 800032fa <bread>
    8000430e:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80004310:	02c92603          	lw	a2,44(s2)
    80004314:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80004316:	00c05f63          	blez	a2,80004334 <write_head+0x4a>
    8000431a:	0001e717          	auipc	a4,0x1e
    8000431e:	a6670713          	add	a4,a4,-1434 # 80021d80 <log+0x30>
    80004322:	87aa                	mv	a5,a0
    80004324:	060a                	sll	a2,a2,0x2
    80004326:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80004328:	4314                	lw	a3,0(a4)
    8000432a:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    8000432c:	0711                	add	a4,a4,4
    8000432e:	0791                	add	a5,a5,4
    80004330:	fec79ce3          	bne	a5,a2,80004328 <write_head+0x3e>
  }
  bwrite(buf);
    80004334:	8526                	mv	a0,s1
    80004336:	fffff097          	auipc	ra,0xfffff
    8000433a:	0b6080e7          	jalr	182(ra) # 800033ec <bwrite>
  brelse(buf);
    8000433e:	8526                	mv	a0,s1
    80004340:	fffff097          	auipc	ra,0xfffff
    80004344:	0ea080e7          	jalr	234(ra) # 8000342a <brelse>
}
    80004348:	60e2                	ld	ra,24(sp)
    8000434a:	6442                	ld	s0,16(sp)
    8000434c:	64a2                	ld	s1,8(sp)
    8000434e:	6902                	ld	s2,0(sp)
    80004350:	6105                	add	sp,sp,32
    80004352:	8082                	ret

0000000080004354 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80004354:	0001e797          	auipc	a5,0x1e
    80004358:	a287a783          	lw	a5,-1496(a5) # 80021d7c <log+0x2c>
    8000435c:	0af05d63          	blez	a5,80004416 <install_trans+0xc2>
{
    80004360:	7139                	add	sp,sp,-64
    80004362:	fc06                	sd	ra,56(sp)
    80004364:	f822                	sd	s0,48(sp)
    80004366:	f426                	sd	s1,40(sp)
    80004368:	f04a                	sd	s2,32(sp)
    8000436a:	ec4e                	sd	s3,24(sp)
    8000436c:	e852                	sd	s4,16(sp)
    8000436e:	e456                	sd	s5,8(sp)
    80004370:	e05a                	sd	s6,0(sp)
    80004372:	0080                	add	s0,sp,64
    80004374:	8b2a                	mv	s6,a0
    80004376:	0001ea97          	auipc	s5,0x1e
    8000437a:	a0aa8a93          	add	s5,s5,-1526 # 80021d80 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    8000437e:	4a01                	li	s4,0
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80004380:	0001e997          	auipc	s3,0x1e
    80004384:	9d098993          	add	s3,s3,-1584 # 80021d50 <log>
    80004388:	a00d                	j	800043aa <install_trans+0x56>
    brelse(lbuf);
    8000438a:	854a                	mv	a0,s2
    8000438c:	fffff097          	auipc	ra,0xfffff
    80004390:	09e080e7          	jalr	158(ra) # 8000342a <brelse>
    brelse(dbuf);
    80004394:	8526                	mv	a0,s1
    80004396:	fffff097          	auipc	ra,0xfffff
    8000439a:	094080e7          	jalr	148(ra) # 8000342a <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    8000439e:	2a05                	addw	s4,s4,1
    800043a0:	0a91                	add	s5,s5,4
    800043a2:	02c9a783          	lw	a5,44(s3)
    800043a6:	04fa5e63          	bge	s4,a5,80004402 <install_trans+0xae>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    800043aa:	0189a583          	lw	a1,24(s3)
    800043ae:	014585bb          	addw	a1,a1,s4
    800043b2:	2585                	addw	a1,a1,1
    800043b4:	0289a503          	lw	a0,40(s3)
    800043b8:	fffff097          	auipc	ra,0xfffff
    800043bc:	f42080e7          	jalr	-190(ra) # 800032fa <bread>
    800043c0:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    800043c2:	000aa583          	lw	a1,0(s5)
    800043c6:	0289a503          	lw	a0,40(s3)
    800043ca:	fffff097          	auipc	ra,0xfffff
    800043ce:	f30080e7          	jalr	-208(ra) # 800032fa <bread>
    800043d2:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    800043d4:	40000613          	li	a2,1024
    800043d8:	05890593          	add	a1,s2,88
    800043dc:	05850513          	add	a0,a0,88
    800043e0:	ffffd097          	auipc	ra,0xffffd
    800043e4:	94a080e7          	jalr	-1718(ra) # 80000d2a <memmove>
    bwrite(dbuf);  // write dst to disk
    800043e8:	8526                	mv	a0,s1
    800043ea:	fffff097          	auipc	ra,0xfffff
    800043ee:	002080e7          	jalr	2(ra) # 800033ec <bwrite>
    if(recovering == 0)
    800043f2:	f80b1ce3          	bnez	s6,8000438a <install_trans+0x36>
      bunpin(dbuf);
    800043f6:	8526                	mv	a0,s1
    800043f8:	fffff097          	auipc	ra,0xfffff
    800043fc:	10a080e7          	jalr	266(ra) # 80003502 <bunpin>
    80004400:	b769                	j	8000438a <install_trans+0x36>
}
    80004402:	70e2                	ld	ra,56(sp)
    80004404:	7442                	ld	s0,48(sp)
    80004406:	74a2                	ld	s1,40(sp)
    80004408:	7902                	ld	s2,32(sp)
    8000440a:	69e2                	ld	s3,24(sp)
    8000440c:	6a42                	ld	s4,16(sp)
    8000440e:	6aa2                	ld	s5,8(sp)
    80004410:	6b02                	ld	s6,0(sp)
    80004412:	6121                	add	sp,sp,64
    80004414:	8082                	ret
    80004416:	8082                	ret

0000000080004418 <initlog>:
{
    80004418:	7179                	add	sp,sp,-48
    8000441a:	f406                	sd	ra,40(sp)
    8000441c:	f022                	sd	s0,32(sp)
    8000441e:	ec26                	sd	s1,24(sp)
    80004420:	e84a                	sd	s2,16(sp)
    80004422:	e44e                	sd	s3,8(sp)
    80004424:	1800                	add	s0,sp,48
    80004426:	892a                	mv	s2,a0
    80004428:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    8000442a:	0001e497          	auipc	s1,0x1e
    8000442e:	92648493          	add	s1,s1,-1754 # 80021d50 <log>
    80004432:	00004597          	auipc	a1,0x4
    80004436:	22658593          	add	a1,a1,550 # 80008658 <syscalls+0x1f8>
    8000443a:	8526                	mv	a0,s1
    8000443c:	ffffc097          	auipc	ra,0xffffc
    80004440:	706080e7          	jalr	1798(ra) # 80000b42 <initlock>
  log.start = sb->logstart;
    80004444:	0149a583          	lw	a1,20(s3)
    80004448:	cc8c                	sw	a1,24(s1)
  log.size = sb->nlog;
    8000444a:	0109a783          	lw	a5,16(s3)
    8000444e:	ccdc                	sw	a5,28(s1)
  log.dev = dev;
    80004450:	0324a423          	sw	s2,40(s1)
  struct buf *buf = bread(log.dev, log.start);
    80004454:	854a                	mv	a0,s2
    80004456:	fffff097          	auipc	ra,0xfffff
    8000445a:	ea4080e7          	jalr	-348(ra) # 800032fa <bread>
  log.lh.n = lh->n;
    8000445e:	4d30                	lw	a2,88(a0)
    80004460:	d4d0                	sw	a2,44(s1)
  for (i = 0; i < log.lh.n; i++) {
    80004462:	00c05f63          	blez	a2,80004480 <initlog+0x68>
    80004466:	87aa                	mv	a5,a0
    80004468:	0001e717          	auipc	a4,0x1e
    8000446c:	91870713          	add	a4,a4,-1768 # 80021d80 <log+0x30>
    80004470:	060a                	sll	a2,a2,0x2
    80004472:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80004474:	4ff4                	lw	a3,92(a5)
    80004476:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80004478:	0791                	add	a5,a5,4
    8000447a:	0711                	add	a4,a4,4
    8000447c:	fec79ce3          	bne	a5,a2,80004474 <initlog+0x5c>
  brelse(buf);
    80004480:	fffff097          	auipc	ra,0xfffff
    80004484:	faa080e7          	jalr	-86(ra) # 8000342a <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80004488:	4505                	li	a0,1
    8000448a:	00000097          	auipc	ra,0x0
    8000448e:	eca080e7          	jalr	-310(ra) # 80004354 <install_trans>
  log.lh.n = 0;
    80004492:	0001e797          	auipc	a5,0x1e
    80004496:	8e07a523          	sw	zero,-1814(a5) # 80021d7c <log+0x2c>
  write_head(); // clear the log
    8000449a:	00000097          	auipc	ra,0x0
    8000449e:	e50080e7          	jalr	-432(ra) # 800042ea <write_head>
}
    800044a2:	70a2                	ld	ra,40(sp)
    800044a4:	7402                	ld	s0,32(sp)
    800044a6:	64e2                	ld	s1,24(sp)
    800044a8:	6942                	ld	s2,16(sp)
    800044aa:	69a2                	ld	s3,8(sp)
    800044ac:	6145                	add	sp,sp,48
    800044ae:	8082                	ret

00000000800044b0 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    800044b0:	1101                	add	sp,sp,-32
    800044b2:	ec06                	sd	ra,24(sp)
    800044b4:	e822                	sd	s0,16(sp)
    800044b6:	e426                	sd	s1,8(sp)
    800044b8:	e04a                	sd	s2,0(sp)
    800044ba:	1000                	add	s0,sp,32
  acquire(&log.lock);
    800044bc:	0001e517          	auipc	a0,0x1e
    800044c0:	89450513          	add	a0,a0,-1900 # 80021d50 <log>
    800044c4:	ffffc097          	auipc	ra,0xffffc
    800044c8:	70e080e7          	jalr	1806(ra) # 80000bd2 <acquire>
  while(1){
    if(log.committing){
    800044cc:	0001e497          	auipc	s1,0x1e
    800044d0:	88448493          	add	s1,s1,-1916 # 80021d50 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    800044d4:	4979                	li	s2,30
    800044d6:	a039                	j	800044e4 <begin_op+0x34>
      sleep(&log, &log.lock);
    800044d8:	85a6                	mv	a1,s1
    800044da:	8526                	mv	a0,s1
    800044dc:	ffffe097          	auipc	ra,0xffffe
    800044e0:	bee080e7          	jalr	-1042(ra) # 800020ca <sleep>
    if(log.committing){
    800044e4:	50dc                	lw	a5,36(s1)
    800044e6:	fbed                	bnez	a5,800044d8 <begin_op+0x28>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    800044e8:	5098                	lw	a4,32(s1)
    800044ea:	2705                	addw	a4,a4,1
    800044ec:	0027179b          	sllw	a5,a4,0x2
    800044f0:	9fb9                	addw	a5,a5,a4
    800044f2:	0017979b          	sllw	a5,a5,0x1
    800044f6:	54d4                	lw	a3,44(s1)
    800044f8:	9fb5                	addw	a5,a5,a3
    800044fa:	00f95963          	bge	s2,a5,8000450c <begin_op+0x5c>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    800044fe:	85a6                	mv	a1,s1
    80004500:	8526                	mv	a0,s1
    80004502:	ffffe097          	auipc	ra,0xffffe
    80004506:	bc8080e7          	jalr	-1080(ra) # 800020ca <sleep>
    8000450a:	bfe9                	j	800044e4 <begin_op+0x34>
    } else {
      log.outstanding += 1;
    8000450c:	0001e517          	auipc	a0,0x1e
    80004510:	84450513          	add	a0,a0,-1980 # 80021d50 <log>
    80004514:	d118                	sw	a4,32(a0)
      release(&log.lock);
    80004516:	ffffc097          	auipc	ra,0xffffc
    8000451a:	770080e7          	jalr	1904(ra) # 80000c86 <release>
      break;
    }
  }
}
    8000451e:	60e2                	ld	ra,24(sp)
    80004520:	6442                	ld	s0,16(sp)
    80004522:	64a2                	ld	s1,8(sp)
    80004524:	6902                	ld	s2,0(sp)
    80004526:	6105                	add	sp,sp,32
    80004528:	8082                	ret

000000008000452a <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    8000452a:	7139                	add	sp,sp,-64
    8000452c:	fc06                	sd	ra,56(sp)
    8000452e:	f822                	sd	s0,48(sp)
    80004530:	f426                	sd	s1,40(sp)
    80004532:	f04a                	sd	s2,32(sp)
    80004534:	ec4e                	sd	s3,24(sp)
    80004536:	e852                	sd	s4,16(sp)
    80004538:	e456                	sd	s5,8(sp)
    8000453a:	0080                	add	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    8000453c:	0001e497          	auipc	s1,0x1e
    80004540:	81448493          	add	s1,s1,-2028 # 80021d50 <log>
    80004544:	8526                	mv	a0,s1
    80004546:	ffffc097          	auipc	ra,0xffffc
    8000454a:	68c080e7          	jalr	1676(ra) # 80000bd2 <acquire>
  log.outstanding -= 1;
    8000454e:	509c                	lw	a5,32(s1)
    80004550:	37fd                	addw	a5,a5,-1
    80004552:	0007891b          	sext.w	s2,a5
    80004556:	d09c                	sw	a5,32(s1)
  if(log.committing)
    80004558:	50dc                	lw	a5,36(s1)
    8000455a:	e7b9                	bnez	a5,800045a8 <end_op+0x7e>
    panic("log.committing");
  if(log.outstanding == 0){
    8000455c:	04091e63          	bnez	s2,800045b8 <end_op+0x8e>
    do_commit = 1;
    log.committing = 1;
    80004560:	0001d497          	auipc	s1,0x1d
    80004564:	7f048493          	add	s1,s1,2032 # 80021d50 <log>
    80004568:	4785                	li	a5,1
    8000456a:	d0dc                	sw	a5,36(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    8000456c:	8526                	mv	a0,s1
    8000456e:	ffffc097          	auipc	ra,0xffffc
    80004572:	718080e7          	jalr	1816(ra) # 80000c86 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80004576:	54dc                	lw	a5,44(s1)
    80004578:	06f04763          	bgtz	a5,800045e6 <end_op+0xbc>
    acquire(&log.lock);
    8000457c:	0001d497          	auipc	s1,0x1d
    80004580:	7d448493          	add	s1,s1,2004 # 80021d50 <log>
    80004584:	8526                	mv	a0,s1
    80004586:	ffffc097          	auipc	ra,0xffffc
    8000458a:	64c080e7          	jalr	1612(ra) # 80000bd2 <acquire>
    log.committing = 0;
    8000458e:	0204a223          	sw	zero,36(s1)
    wakeup(&log);
    80004592:	8526                	mv	a0,s1
    80004594:	ffffe097          	auipc	ra,0xffffe
    80004598:	b9a080e7          	jalr	-1126(ra) # 8000212e <wakeup>
    release(&log.lock);
    8000459c:	8526                	mv	a0,s1
    8000459e:	ffffc097          	auipc	ra,0xffffc
    800045a2:	6e8080e7          	jalr	1768(ra) # 80000c86 <release>
}
    800045a6:	a03d                	j	800045d4 <end_op+0xaa>
    panic("log.committing");
    800045a8:	00004517          	auipc	a0,0x4
    800045ac:	0b850513          	add	a0,a0,184 # 80008660 <syscalls+0x200>
    800045b0:	ffffc097          	auipc	ra,0xffffc
    800045b4:	f8c080e7          	jalr	-116(ra) # 8000053c <panic>
    wakeup(&log);
    800045b8:	0001d497          	auipc	s1,0x1d
    800045bc:	79848493          	add	s1,s1,1944 # 80021d50 <log>
    800045c0:	8526                	mv	a0,s1
    800045c2:	ffffe097          	auipc	ra,0xffffe
    800045c6:	b6c080e7          	jalr	-1172(ra) # 8000212e <wakeup>
  release(&log.lock);
    800045ca:	8526                	mv	a0,s1
    800045cc:	ffffc097          	auipc	ra,0xffffc
    800045d0:	6ba080e7          	jalr	1722(ra) # 80000c86 <release>
}
    800045d4:	70e2                	ld	ra,56(sp)
    800045d6:	7442                	ld	s0,48(sp)
    800045d8:	74a2                	ld	s1,40(sp)
    800045da:	7902                	ld	s2,32(sp)
    800045dc:	69e2                	ld	s3,24(sp)
    800045de:	6a42                	ld	s4,16(sp)
    800045e0:	6aa2                	ld	s5,8(sp)
    800045e2:	6121                	add	sp,sp,64
    800045e4:	8082                	ret
  for (tail = 0; tail < log.lh.n; tail++) {
    800045e6:	0001da97          	auipc	s5,0x1d
    800045ea:	79aa8a93          	add	s5,s5,1946 # 80021d80 <log+0x30>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    800045ee:	0001da17          	auipc	s4,0x1d
    800045f2:	762a0a13          	add	s4,s4,1890 # 80021d50 <log>
    800045f6:	018a2583          	lw	a1,24(s4)
    800045fa:	012585bb          	addw	a1,a1,s2
    800045fe:	2585                	addw	a1,a1,1
    80004600:	028a2503          	lw	a0,40(s4)
    80004604:	fffff097          	auipc	ra,0xfffff
    80004608:	cf6080e7          	jalr	-778(ra) # 800032fa <bread>
    8000460c:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    8000460e:	000aa583          	lw	a1,0(s5)
    80004612:	028a2503          	lw	a0,40(s4)
    80004616:	fffff097          	auipc	ra,0xfffff
    8000461a:	ce4080e7          	jalr	-796(ra) # 800032fa <bread>
    8000461e:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80004620:	40000613          	li	a2,1024
    80004624:	05850593          	add	a1,a0,88
    80004628:	05848513          	add	a0,s1,88
    8000462c:	ffffc097          	auipc	ra,0xffffc
    80004630:	6fe080e7          	jalr	1790(ra) # 80000d2a <memmove>
    bwrite(to);  // write the log
    80004634:	8526                	mv	a0,s1
    80004636:	fffff097          	auipc	ra,0xfffff
    8000463a:	db6080e7          	jalr	-586(ra) # 800033ec <bwrite>
    brelse(from);
    8000463e:	854e                	mv	a0,s3
    80004640:	fffff097          	auipc	ra,0xfffff
    80004644:	dea080e7          	jalr	-534(ra) # 8000342a <brelse>
    brelse(to);
    80004648:	8526                	mv	a0,s1
    8000464a:	fffff097          	auipc	ra,0xfffff
    8000464e:	de0080e7          	jalr	-544(ra) # 8000342a <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004652:	2905                	addw	s2,s2,1
    80004654:	0a91                	add	s5,s5,4
    80004656:	02ca2783          	lw	a5,44(s4)
    8000465a:	f8f94ee3          	blt	s2,a5,800045f6 <end_op+0xcc>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    8000465e:	00000097          	auipc	ra,0x0
    80004662:	c8c080e7          	jalr	-884(ra) # 800042ea <write_head>
    install_trans(0); // Now install writes to home locations
    80004666:	4501                	li	a0,0
    80004668:	00000097          	auipc	ra,0x0
    8000466c:	cec080e7          	jalr	-788(ra) # 80004354 <install_trans>
    log.lh.n = 0;
    80004670:	0001d797          	auipc	a5,0x1d
    80004674:	7007a623          	sw	zero,1804(a5) # 80021d7c <log+0x2c>
    write_head();    // Erase the transaction from the log
    80004678:	00000097          	auipc	ra,0x0
    8000467c:	c72080e7          	jalr	-910(ra) # 800042ea <write_head>
    80004680:	bdf5                	j	8000457c <end_op+0x52>

0000000080004682 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80004682:	1101                	add	sp,sp,-32
    80004684:	ec06                	sd	ra,24(sp)
    80004686:	e822                	sd	s0,16(sp)
    80004688:	e426                	sd	s1,8(sp)
    8000468a:	e04a                	sd	s2,0(sp)
    8000468c:	1000                	add	s0,sp,32
    8000468e:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80004690:	0001d917          	auipc	s2,0x1d
    80004694:	6c090913          	add	s2,s2,1728 # 80021d50 <log>
    80004698:	854a                	mv	a0,s2
    8000469a:	ffffc097          	auipc	ra,0xffffc
    8000469e:	538080e7          	jalr	1336(ra) # 80000bd2 <acquire>
  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
    800046a2:	02c92603          	lw	a2,44(s2)
    800046a6:	47f5                	li	a5,29
    800046a8:	06c7c563          	blt	a5,a2,80004712 <log_write+0x90>
    800046ac:	0001d797          	auipc	a5,0x1d
    800046b0:	6c07a783          	lw	a5,1728(a5) # 80021d6c <log+0x1c>
    800046b4:	37fd                	addw	a5,a5,-1
    800046b6:	04f65e63          	bge	a2,a5,80004712 <log_write+0x90>
    panic("too big a transaction");
  if (log.outstanding < 1)
    800046ba:	0001d797          	auipc	a5,0x1d
    800046be:	6b67a783          	lw	a5,1718(a5) # 80021d70 <log+0x20>
    800046c2:	06f05063          	blez	a5,80004722 <log_write+0xa0>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    800046c6:	4781                	li	a5,0
    800046c8:	06c05563          	blez	a2,80004732 <log_write+0xb0>
    if (log.lh.block[i] == b->blockno)   // log absorption
    800046cc:	44cc                	lw	a1,12(s1)
    800046ce:	0001d717          	auipc	a4,0x1d
    800046d2:	6b270713          	add	a4,a4,1714 # 80021d80 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    800046d6:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    800046d8:	4314                	lw	a3,0(a4)
    800046da:	04b68c63          	beq	a3,a1,80004732 <log_write+0xb0>
  for (i = 0; i < log.lh.n; i++) {
    800046de:	2785                	addw	a5,a5,1
    800046e0:	0711                	add	a4,a4,4
    800046e2:	fef61be3          	bne	a2,a5,800046d8 <log_write+0x56>
      break;
  }
  log.lh.block[i] = b->blockno;
    800046e6:	0621                	add	a2,a2,8
    800046e8:	060a                	sll	a2,a2,0x2
    800046ea:	0001d797          	auipc	a5,0x1d
    800046ee:	66678793          	add	a5,a5,1638 # 80021d50 <log>
    800046f2:	97b2                	add	a5,a5,a2
    800046f4:	44d8                	lw	a4,12(s1)
    800046f6:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    800046f8:	8526                	mv	a0,s1
    800046fa:	fffff097          	auipc	ra,0xfffff
    800046fe:	dcc080e7          	jalr	-564(ra) # 800034c6 <bpin>
    log.lh.n++;
    80004702:	0001d717          	auipc	a4,0x1d
    80004706:	64e70713          	add	a4,a4,1614 # 80021d50 <log>
    8000470a:	575c                	lw	a5,44(a4)
    8000470c:	2785                	addw	a5,a5,1
    8000470e:	d75c                	sw	a5,44(a4)
    80004710:	a82d                	j	8000474a <log_write+0xc8>
    panic("too big a transaction");
    80004712:	00004517          	auipc	a0,0x4
    80004716:	f5e50513          	add	a0,a0,-162 # 80008670 <syscalls+0x210>
    8000471a:	ffffc097          	auipc	ra,0xffffc
    8000471e:	e22080e7          	jalr	-478(ra) # 8000053c <panic>
    panic("log_write outside of trans");
    80004722:	00004517          	auipc	a0,0x4
    80004726:	f6650513          	add	a0,a0,-154 # 80008688 <syscalls+0x228>
    8000472a:	ffffc097          	auipc	ra,0xffffc
    8000472e:	e12080e7          	jalr	-494(ra) # 8000053c <panic>
  log.lh.block[i] = b->blockno;
    80004732:	00878693          	add	a3,a5,8
    80004736:	068a                	sll	a3,a3,0x2
    80004738:	0001d717          	auipc	a4,0x1d
    8000473c:	61870713          	add	a4,a4,1560 # 80021d50 <log>
    80004740:	9736                	add	a4,a4,a3
    80004742:	44d4                	lw	a3,12(s1)
    80004744:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) {  // Add new block to log?
    80004746:	faf609e3          	beq	a2,a5,800046f8 <log_write+0x76>
  }
  release(&log.lock);
    8000474a:	0001d517          	auipc	a0,0x1d
    8000474e:	60650513          	add	a0,a0,1542 # 80021d50 <log>
    80004752:	ffffc097          	auipc	ra,0xffffc
    80004756:	534080e7          	jalr	1332(ra) # 80000c86 <release>
}
    8000475a:	60e2                	ld	ra,24(sp)
    8000475c:	6442                	ld	s0,16(sp)
    8000475e:	64a2                	ld	s1,8(sp)
    80004760:	6902                	ld	s2,0(sp)
    80004762:	6105                	add	sp,sp,32
    80004764:	8082                	ret

0000000080004766 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80004766:	1101                	add	sp,sp,-32
    80004768:	ec06                	sd	ra,24(sp)
    8000476a:	e822                	sd	s0,16(sp)
    8000476c:	e426                	sd	s1,8(sp)
    8000476e:	e04a                	sd	s2,0(sp)
    80004770:	1000                	add	s0,sp,32
    80004772:	84aa                	mv	s1,a0
    80004774:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80004776:	00004597          	auipc	a1,0x4
    8000477a:	f3258593          	add	a1,a1,-206 # 800086a8 <syscalls+0x248>
    8000477e:	0521                	add	a0,a0,8
    80004780:	ffffc097          	auipc	ra,0xffffc
    80004784:	3c2080e7          	jalr	962(ra) # 80000b42 <initlock>
  lk->name = name;
    80004788:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    8000478c:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004790:	0204a423          	sw	zero,40(s1)
}
    80004794:	60e2                	ld	ra,24(sp)
    80004796:	6442                	ld	s0,16(sp)
    80004798:	64a2                	ld	s1,8(sp)
    8000479a:	6902                	ld	s2,0(sp)
    8000479c:	6105                	add	sp,sp,32
    8000479e:	8082                	ret

00000000800047a0 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    800047a0:	1101                	add	sp,sp,-32
    800047a2:	ec06                	sd	ra,24(sp)
    800047a4:	e822                	sd	s0,16(sp)
    800047a6:	e426                	sd	s1,8(sp)
    800047a8:	e04a                	sd	s2,0(sp)
    800047aa:	1000                	add	s0,sp,32
    800047ac:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800047ae:	00850913          	add	s2,a0,8
    800047b2:	854a                	mv	a0,s2
    800047b4:	ffffc097          	auipc	ra,0xffffc
    800047b8:	41e080e7          	jalr	1054(ra) # 80000bd2 <acquire>
  while (lk->locked) {
    800047bc:	409c                	lw	a5,0(s1)
    800047be:	cb89                	beqz	a5,800047d0 <acquiresleep+0x30>
    sleep(lk, &lk->lk);
    800047c0:	85ca                	mv	a1,s2
    800047c2:	8526                	mv	a0,s1
    800047c4:	ffffe097          	auipc	ra,0xffffe
    800047c8:	906080e7          	jalr	-1786(ra) # 800020ca <sleep>
  while (lk->locked) {
    800047cc:	409c                	lw	a5,0(s1)
    800047ce:	fbed                	bnez	a5,800047c0 <acquiresleep+0x20>
  }
  lk->locked = 1;
    800047d0:	4785                	li	a5,1
    800047d2:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    800047d4:	ffffd097          	auipc	ra,0xffffd
    800047d8:	1da080e7          	jalr	474(ra) # 800019ae <myproc>
    800047dc:	591c                	lw	a5,48(a0)
    800047de:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    800047e0:	854a                	mv	a0,s2
    800047e2:	ffffc097          	auipc	ra,0xffffc
    800047e6:	4a4080e7          	jalr	1188(ra) # 80000c86 <release>
}
    800047ea:	60e2                	ld	ra,24(sp)
    800047ec:	6442                	ld	s0,16(sp)
    800047ee:	64a2                	ld	s1,8(sp)
    800047f0:	6902                	ld	s2,0(sp)
    800047f2:	6105                	add	sp,sp,32
    800047f4:	8082                	ret

00000000800047f6 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    800047f6:	1101                	add	sp,sp,-32
    800047f8:	ec06                	sd	ra,24(sp)
    800047fa:	e822                	sd	s0,16(sp)
    800047fc:	e426                	sd	s1,8(sp)
    800047fe:	e04a                	sd	s2,0(sp)
    80004800:	1000                	add	s0,sp,32
    80004802:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004804:	00850913          	add	s2,a0,8
    80004808:	854a                	mv	a0,s2
    8000480a:	ffffc097          	auipc	ra,0xffffc
    8000480e:	3c8080e7          	jalr	968(ra) # 80000bd2 <acquire>
  lk->locked = 0;
    80004812:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004816:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    8000481a:	8526                	mv	a0,s1
    8000481c:	ffffe097          	auipc	ra,0xffffe
    80004820:	912080e7          	jalr	-1774(ra) # 8000212e <wakeup>
  release(&lk->lk);
    80004824:	854a                	mv	a0,s2
    80004826:	ffffc097          	auipc	ra,0xffffc
    8000482a:	460080e7          	jalr	1120(ra) # 80000c86 <release>
}
    8000482e:	60e2                	ld	ra,24(sp)
    80004830:	6442                	ld	s0,16(sp)
    80004832:	64a2                	ld	s1,8(sp)
    80004834:	6902                	ld	s2,0(sp)
    80004836:	6105                	add	sp,sp,32
    80004838:	8082                	ret

000000008000483a <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    8000483a:	7179                	add	sp,sp,-48
    8000483c:	f406                	sd	ra,40(sp)
    8000483e:	f022                	sd	s0,32(sp)
    80004840:	ec26                	sd	s1,24(sp)
    80004842:	e84a                	sd	s2,16(sp)
    80004844:	e44e                	sd	s3,8(sp)
    80004846:	1800                	add	s0,sp,48
    80004848:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    8000484a:	00850913          	add	s2,a0,8
    8000484e:	854a                	mv	a0,s2
    80004850:	ffffc097          	auipc	ra,0xffffc
    80004854:	382080e7          	jalr	898(ra) # 80000bd2 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004858:	409c                	lw	a5,0(s1)
    8000485a:	ef99                	bnez	a5,80004878 <holdingsleep+0x3e>
    8000485c:	4481                	li	s1,0
  release(&lk->lk);
    8000485e:	854a                	mv	a0,s2
    80004860:	ffffc097          	auipc	ra,0xffffc
    80004864:	426080e7          	jalr	1062(ra) # 80000c86 <release>
  return r;
}
    80004868:	8526                	mv	a0,s1
    8000486a:	70a2                	ld	ra,40(sp)
    8000486c:	7402                	ld	s0,32(sp)
    8000486e:	64e2                	ld	s1,24(sp)
    80004870:	6942                	ld	s2,16(sp)
    80004872:	69a2                	ld	s3,8(sp)
    80004874:	6145                	add	sp,sp,48
    80004876:	8082                	ret
  r = lk->locked && (lk->pid == myproc()->pid);
    80004878:	0284a983          	lw	s3,40(s1)
    8000487c:	ffffd097          	auipc	ra,0xffffd
    80004880:	132080e7          	jalr	306(ra) # 800019ae <myproc>
    80004884:	5904                	lw	s1,48(a0)
    80004886:	413484b3          	sub	s1,s1,s3
    8000488a:	0014b493          	seqz	s1,s1
    8000488e:	bfc1                	j	8000485e <holdingsleep+0x24>

0000000080004890 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004890:	1141                	add	sp,sp,-16
    80004892:	e406                	sd	ra,8(sp)
    80004894:	e022                	sd	s0,0(sp)
    80004896:	0800                	add	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80004898:	00004597          	auipc	a1,0x4
    8000489c:	e2058593          	add	a1,a1,-480 # 800086b8 <syscalls+0x258>
    800048a0:	0001d517          	auipc	a0,0x1d
    800048a4:	5f850513          	add	a0,a0,1528 # 80021e98 <ftable>
    800048a8:	ffffc097          	auipc	ra,0xffffc
    800048ac:	29a080e7          	jalr	666(ra) # 80000b42 <initlock>
}
    800048b0:	60a2                	ld	ra,8(sp)
    800048b2:	6402                	ld	s0,0(sp)
    800048b4:	0141                	add	sp,sp,16
    800048b6:	8082                	ret

00000000800048b8 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    800048b8:	1101                	add	sp,sp,-32
    800048ba:	ec06                	sd	ra,24(sp)
    800048bc:	e822                	sd	s0,16(sp)
    800048be:	e426                	sd	s1,8(sp)
    800048c0:	1000                	add	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    800048c2:	0001d517          	auipc	a0,0x1d
    800048c6:	5d650513          	add	a0,a0,1494 # 80021e98 <ftable>
    800048ca:	ffffc097          	auipc	ra,0xffffc
    800048ce:	308080e7          	jalr	776(ra) # 80000bd2 <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    800048d2:	0001d497          	auipc	s1,0x1d
    800048d6:	5de48493          	add	s1,s1,1502 # 80021eb0 <ftable+0x18>
    800048da:	0001e717          	auipc	a4,0x1e
    800048de:	57670713          	add	a4,a4,1398 # 80022e50 <disk>
    if(f->ref == 0){
    800048e2:	40dc                	lw	a5,4(s1)
    800048e4:	cf99                	beqz	a5,80004902 <filealloc+0x4a>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    800048e6:	02848493          	add	s1,s1,40
    800048ea:	fee49ce3          	bne	s1,a4,800048e2 <filealloc+0x2a>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    800048ee:	0001d517          	auipc	a0,0x1d
    800048f2:	5aa50513          	add	a0,a0,1450 # 80021e98 <ftable>
    800048f6:	ffffc097          	auipc	ra,0xffffc
    800048fa:	390080e7          	jalr	912(ra) # 80000c86 <release>
  return 0;
    800048fe:	4481                	li	s1,0
    80004900:	a819                	j	80004916 <filealloc+0x5e>
      f->ref = 1;
    80004902:	4785                	li	a5,1
    80004904:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    80004906:	0001d517          	auipc	a0,0x1d
    8000490a:	59250513          	add	a0,a0,1426 # 80021e98 <ftable>
    8000490e:	ffffc097          	auipc	ra,0xffffc
    80004912:	378080e7          	jalr	888(ra) # 80000c86 <release>
}
    80004916:	8526                	mv	a0,s1
    80004918:	60e2                	ld	ra,24(sp)
    8000491a:	6442                	ld	s0,16(sp)
    8000491c:	64a2                	ld	s1,8(sp)
    8000491e:	6105                	add	sp,sp,32
    80004920:	8082                	ret

0000000080004922 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    80004922:	1101                	add	sp,sp,-32
    80004924:	ec06                	sd	ra,24(sp)
    80004926:	e822                	sd	s0,16(sp)
    80004928:	e426                	sd	s1,8(sp)
    8000492a:	1000                	add	s0,sp,32
    8000492c:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    8000492e:	0001d517          	auipc	a0,0x1d
    80004932:	56a50513          	add	a0,a0,1386 # 80021e98 <ftable>
    80004936:	ffffc097          	auipc	ra,0xffffc
    8000493a:	29c080e7          	jalr	668(ra) # 80000bd2 <acquire>
  if(f->ref < 1)
    8000493e:	40dc                	lw	a5,4(s1)
    80004940:	02f05263          	blez	a5,80004964 <filedup+0x42>
    panic("filedup");
  f->ref++;
    80004944:	2785                	addw	a5,a5,1
    80004946:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80004948:	0001d517          	auipc	a0,0x1d
    8000494c:	55050513          	add	a0,a0,1360 # 80021e98 <ftable>
    80004950:	ffffc097          	auipc	ra,0xffffc
    80004954:	336080e7          	jalr	822(ra) # 80000c86 <release>
  return f;
}
    80004958:	8526                	mv	a0,s1
    8000495a:	60e2                	ld	ra,24(sp)
    8000495c:	6442                	ld	s0,16(sp)
    8000495e:	64a2                	ld	s1,8(sp)
    80004960:	6105                	add	sp,sp,32
    80004962:	8082                	ret
    panic("filedup");
    80004964:	00004517          	auipc	a0,0x4
    80004968:	d5c50513          	add	a0,a0,-676 # 800086c0 <syscalls+0x260>
    8000496c:	ffffc097          	auipc	ra,0xffffc
    80004970:	bd0080e7          	jalr	-1072(ra) # 8000053c <panic>

0000000080004974 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80004974:	7139                	add	sp,sp,-64
    80004976:	fc06                	sd	ra,56(sp)
    80004978:	f822                	sd	s0,48(sp)
    8000497a:	f426                	sd	s1,40(sp)
    8000497c:	f04a                	sd	s2,32(sp)
    8000497e:	ec4e                	sd	s3,24(sp)
    80004980:	e852                	sd	s4,16(sp)
    80004982:	e456                	sd	s5,8(sp)
    80004984:	0080                	add	s0,sp,64
    80004986:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80004988:	0001d517          	auipc	a0,0x1d
    8000498c:	51050513          	add	a0,a0,1296 # 80021e98 <ftable>
    80004990:	ffffc097          	auipc	ra,0xffffc
    80004994:	242080e7          	jalr	578(ra) # 80000bd2 <acquire>
  if(f->ref < 1)
    80004998:	40dc                	lw	a5,4(s1)
    8000499a:	06f05163          	blez	a5,800049fc <fileclose+0x88>
    panic("fileclose");
  if(--f->ref > 0){
    8000499e:	37fd                	addw	a5,a5,-1
    800049a0:	0007871b          	sext.w	a4,a5
    800049a4:	c0dc                	sw	a5,4(s1)
    800049a6:	06e04363          	bgtz	a4,80004a0c <fileclose+0x98>
    release(&ftable.lock);
    return;
  }
  ff = *f;
    800049aa:	0004a903          	lw	s2,0(s1)
    800049ae:	0094ca83          	lbu	s5,9(s1)
    800049b2:	0104ba03          	ld	s4,16(s1)
    800049b6:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    800049ba:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    800049be:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    800049c2:	0001d517          	auipc	a0,0x1d
    800049c6:	4d650513          	add	a0,a0,1238 # 80021e98 <ftable>
    800049ca:	ffffc097          	auipc	ra,0xffffc
    800049ce:	2bc080e7          	jalr	700(ra) # 80000c86 <release>

  if(ff.type == FD_PIPE){
    800049d2:	4785                	li	a5,1
    800049d4:	04f90d63          	beq	s2,a5,80004a2e <fileclose+0xba>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    800049d8:	3979                	addw	s2,s2,-2
    800049da:	4785                	li	a5,1
    800049dc:	0527e063          	bltu	a5,s2,80004a1c <fileclose+0xa8>
    begin_op();
    800049e0:	00000097          	auipc	ra,0x0
    800049e4:	ad0080e7          	jalr	-1328(ra) # 800044b0 <begin_op>
    iput(ff.ip);
    800049e8:	854e                	mv	a0,s3
    800049ea:	fffff097          	auipc	ra,0xfffff
    800049ee:	2da080e7          	jalr	730(ra) # 80003cc4 <iput>
    end_op();
    800049f2:	00000097          	auipc	ra,0x0
    800049f6:	b38080e7          	jalr	-1224(ra) # 8000452a <end_op>
    800049fa:	a00d                	j	80004a1c <fileclose+0xa8>
    panic("fileclose");
    800049fc:	00004517          	auipc	a0,0x4
    80004a00:	ccc50513          	add	a0,a0,-820 # 800086c8 <syscalls+0x268>
    80004a04:	ffffc097          	auipc	ra,0xffffc
    80004a08:	b38080e7          	jalr	-1224(ra) # 8000053c <panic>
    release(&ftable.lock);
    80004a0c:	0001d517          	auipc	a0,0x1d
    80004a10:	48c50513          	add	a0,a0,1164 # 80021e98 <ftable>
    80004a14:	ffffc097          	auipc	ra,0xffffc
    80004a18:	272080e7          	jalr	626(ra) # 80000c86 <release>
  }
}
    80004a1c:	70e2                	ld	ra,56(sp)
    80004a1e:	7442                	ld	s0,48(sp)
    80004a20:	74a2                	ld	s1,40(sp)
    80004a22:	7902                	ld	s2,32(sp)
    80004a24:	69e2                	ld	s3,24(sp)
    80004a26:	6a42                	ld	s4,16(sp)
    80004a28:	6aa2                	ld	s5,8(sp)
    80004a2a:	6121                	add	sp,sp,64
    80004a2c:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80004a2e:	85d6                	mv	a1,s5
    80004a30:	8552                	mv	a0,s4
    80004a32:	00000097          	auipc	ra,0x0
    80004a36:	348080e7          	jalr	840(ra) # 80004d7a <pipeclose>
    80004a3a:	b7cd                	j	80004a1c <fileclose+0xa8>

0000000080004a3c <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    80004a3c:	715d                	add	sp,sp,-80
    80004a3e:	e486                	sd	ra,72(sp)
    80004a40:	e0a2                	sd	s0,64(sp)
    80004a42:	fc26                	sd	s1,56(sp)
    80004a44:	f84a                	sd	s2,48(sp)
    80004a46:	f44e                	sd	s3,40(sp)
    80004a48:	0880                	add	s0,sp,80
    80004a4a:	84aa                	mv	s1,a0
    80004a4c:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    80004a4e:	ffffd097          	auipc	ra,0xffffd
    80004a52:	f60080e7          	jalr	-160(ra) # 800019ae <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    80004a56:	409c                	lw	a5,0(s1)
    80004a58:	37f9                	addw	a5,a5,-2
    80004a5a:	4705                	li	a4,1
    80004a5c:	04f76763          	bltu	a4,a5,80004aaa <filestat+0x6e>
    80004a60:	892a                	mv	s2,a0
    ilock(f->ip);
    80004a62:	6c88                	ld	a0,24(s1)
    80004a64:	fffff097          	auipc	ra,0xfffff
    80004a68:	0a6080e7          	jalr	166(ra) # 80003b0a <ilock>
    stati(f->ip, &st);
    80004a6c:	fb840593          	add	a1,s0,-72
    80004a70:	6c88                	ld	a0,24(s1)
    80004a72:	fffff097          	auipc	ra,0xfffff
    80004a76:	322080e7          	jalr	802(ra) # 80003d94 <stati>
    iunlock(f->ip);
    80004a7a:	6c88                	ld	a0,24(s1)
    80004a7c:	fffff097          	auipc	ra,0xfffff
    80004a80:	150080e7          	jalr	336(ra) # 80003bcc <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    80004a84:	46e1                	li	a3,24
    80004a86:	fb840613          	add	a2,s0,-72
    80004a8a:	85ce                	mv	a1,s3
    80004a8c:	05093503          	ld	a0,80(s2)
    80004a90:	ffffd097          	auipc	ra,0xffffd
    80004a94:	bde080e7          	jalr	-1058(ra) # 8000166e <copyout>
    80004a98:	41f5551b          	sraw	a0,a0,0x1f
      return -1;
    return 0;
  }
  return -1;
}
    80004a9c:	60a6                	ld	ra,72(sp)
    80004a9e:	6406                	ld	s0,64(sp)
    80004aa0:	74e2                	ld	s1,56(sp)
    80004aa2:	7942                	ld	s2,48(sp)
    80004aa4:	79a2                	ld	s3,40(sp)
    80004aa6:	6161                	add	sp,sp,80
    80004aa8:	8082                	ret
  return -1;
    80004aaa:	557d                	li	a0,-1
    80004aac:	bfc5                	j	80004a9c <filestat+0x60>

0000000080004aae <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80004aae:	7179                	add	sp,sp,-48
    80004ab0:	f406                	sd	ra,40(sp)
    80004ab2:	f022                	sd	s0,32(sp)
    80004ab4:	ec26                	sd	s1,24(sp)
    80004ab6:	e84a                	sd	s2,16(sp)
    80004ab8:	e44e                	sd	s3,8(sp)
    80004aba:	1800                	add	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    80004abc:	00854783          	lbu	a5,8(a0)
    80004ac0:	c3d5                	beqz	a5,80004b64 <fileread+0xb6>
    80004ac2:	84aa                	mv	s1,a0
    80004ac4:	89ae                	mv	s3,a1
    80004ac6:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    80004ac8:	411c                	lw	a5,0(a0)
    80004aca:	4705                	li	a4,1
    80004acc:	04e78963          	beq	a5,a4,80004b1e <fileread+0x70>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004ad0:	470d                	li	a4,3
    80004ad2:	04e78d63          	beq	a5,a4,80004b2c <fileread+0x7e>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    80004ad6:	4709                	li	a4,2
    80004ad8:	06e79e63          	bne	a5,a4,80004b54 <fileread+0xa6>
    ilock(f->ip);
    80004adc:	6d08                	ld	a0,24(a0)
    80004ade:	fffff097          	auipc	ra,0xfffff
    80004ae2:	02c080e7          	jalr	44(ra) # 80003b0a <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004ae6:	874a                	mv	a4,s2
    80004ae8:	5094                	lw	a3,32(s1)
    80004aea:	864e                	mv	a2,s3
    80004aec:	4585                	li	a1,1
    80004aee:	6c88                	ld	a0,24(s1)
    80004af0:	fffff097          	auipc	ra,0xfffff
    80004af4:	2ce080e7          	jalr	718(ra) # 80003dbe <readi>
    80004af8:	892a                	mv	s2,a0
    80004afa:	00a05563          	blez	a0,80004b04 <fileread+0x56>
      f->off += r;
    80004afe:	509c                	lw	a5,32(s1)
    80004b00:	9fa9                	addw	a5,a5,a0
    80004b02:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80004b04:	6c88                	ld	a0,24(s1)
    80004b06:	fffff097          	auipc	ra,0xfffff
    80004b0a:	0c6080e7          	jalr	198(ra) # 80003bcc <iunlock>
  } else {
    panic("fileread");
  }

  return r;
}
    80004b0e:	854a                	mv	a0,s2
    80004b10:	70a2                	ld	ra,40(sp)
    80004b12:	7402                	ld	s0,32(sp)
    80004b14:	64e2                	ld	s1,24(sp)
    80004b16:	6942                	ld	s2,16(sp)
    80004b18:	69a2                	ld	s3,8(sp)
    80004b1a:	6145                	add	sp,sp,48
    80004b1c:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80004b1e:	6908                	ld	a0,16(a0)
    80004b20:	00000097          	auipc	ra,0x0
    80004b24:	3c2080e7          	jalr	962(ra) # 80004ee2 <piperead>
    80004b28:	892a                	mv	s2,a0
    80004b2a:	b7d5                	j	80004b0e <fileread+0x60>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004b2c:	02451783          	lh	a5,36(a0)
    80004b30:	03079693          	sll	a3,a5,0x30
    80004b34:	92c1                	srl	a3,a3,0x30
    80004b36:	4725                	li	a4,9
    80004b38:	02d76863          	bltu	a4,a3,80004b68 <fileread+0xba>
    80004b3c:	0792                	sll	a5,a5,0x4
    80004b3e:	0001d717          	auipc	a4,0x1d
    80004b42:	2ba70713          	add	a4,a4,698 # 80021df8 <devsw>
    80004b46:	97ba                	add	a5,a5,a4
    80004b48:	639c                	ld	a5,0(a5)
    80004b4a:	c38d                	beqz	a5,80004b6c <fileread+0xbe>
    r = devsw[f->major].read(1, addr, n);
    80004b4c:	4505                	li	a0,1
    80004b4e:	9782                	jalr	a5
    80004b50:	892a                	mv	s2,a0
    80004b52:	bf75                	j	80004b0e <fileread+0x60>
    panic("fileread");
    80004b54:	00004517          	auipc	a0,0x4
    80004b58:	b8450513          	add	a0,a0,-1148 # 800086d8 <syscalls+0x278>
    80004b5c:	ffffc097          	auipc	ra,0xffffc
    80004b60:	9e0080e7          	jalr	-1568(ra) # 8000053c <panic>
    return -1;
    80004b64:	597d                	li	s2,-1
    80004b66:	b765                	j	80004b0e <fileread+0x60>
      return -1;
    80004b68:	597d                	li	s2,-1
    80004b6a:	b755                	j	80004b0e <fileread+0x60>
    80004b6c:	597d                	li	s2,-1
    80004b6e:	b745                	j	80004b0e <fileread+0x60>

0000000080004b70 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    80004b70:	00954783          	lbu	a5,9(a0)
    80004b74:	10078e63          	beqz	a5,80004c90 <filewrite+0x120>
{
    80004b78:	715d                	add	sp,sp,-80
    80004b7a:	e486                	sd	ra,72(sp)
    80004b7c:	e0a2                	sd	s0,64(sp)
    80004b7e:	fc26                	sd	s1,56(sp)
    80004b80:	f84a                	sd	s2,48(sp)
    80004b82:	f44e                	sd	s3,40(sp)
    80004b84:	f052                	sd	s4,32(sp)
    80004b86:	ec56                	sd	s5,24(sp)
    80004b88:	e85a                	sd	s6,16(sp)
    80004b8a:	e45e                	sd	s7,8(sp)
    80004b8c:	e062                	sd	s8,0(sp)
    80004b8e:	0880                	add	s0,sp,80
    80004b90:	892a                	mv	s2,a0
    80004b92:	8b2e                	mv	s6,a1
    80004b94:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    80004b96:	411c                	lw	a5,0(a0)
    80004b98:	4705                	li	a4,1
    80004b9a:	02e78263          	beq	a5,a4,80004bbe <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004b9e:	470d                	li	a4,3
    80004ba0:	02e78563          	beq	a5,a4,80004bca <filewrite+0x5a>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    80004ba4:	4709                	li	a4,2
    80004ba6:	0ce79d63          	bne	a5,a4,80004c80 <filewrite+0x110>
    // and 2 blocks of slop for non-aligned writes.
    // this really belongs lower down, since writei()
    // might be writing a device like the console.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    80004baa:	0ac05b63          	blez	a2,80004c60 <filewrite+0xf0>
    int i = 0;
    80004bae:	4981                	li	s3,0
      int n1 = n - i;
      if(n1 > max)
    80004bb0:	6b85                	lui	s7,0x1
    80004bb2:	c00b8b93          	add	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    80004bb6:	6c05                	lui	s8,0x1
    80004bb8:	c00c0c1b          	addw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    80004bbc:	a851                	j	80004c50 <filewrite+0xe0>
    ret = pipewrite(f->pipe, addr, n);
    80004bbe:	6908                	ld	a0,16(a0)
    80004bc0:	00000097          	auipc	ra,0x0
    80004bc4:	22a080e7          	jalr	554(ra) # 80004dea <pipewrite>
    80004bc8:	a045                	j	80004c68 <filewrite+0xf8>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004bca:	02451783          	lh	a5,36(a0)
    80004bce:	03079693          	sll	a3,a5,0x30
    80004bd2:	92c1                	srl	a3,a3,0x30
    80004bd4:	4725                	li	a4,9
    80004bd6:	0ad76f63          	bltu	a4,a3,80004c94 <filewrite+0x124>
    80004bda:	0792                	sll	a5,a5,0x4
    80004bdc:	0001d717          	auipc	a4,0x1d
    80004be0:	21c70713          	add	a4,a4,540 # 80021df8 <devsw>
    80004be4:	97ba                	add	a5,a5,a4
    80004be6:	679c                	ld	a5,8(a5)
    80004be8:	cbc5                	beqz	a5,80004c98 <filewrite+0x128>
    ret = devsw[f->major].write(1, addr, n);
    80004bea:	4505                	li	a0,1
    80004bec:	9782                	jalr	a5
    80004bee:	a8ad                	j	80004c68 <filewrite+0xf8>
      if(n1 > max)
    80004bf0:	00048a9b          	sext.w	s5,s1
        n1 = max;

      begin_op();
    80004bf4:	00000097          	auipc	ra,0x0
    80004bf8:	8bc080e7          	jalr	-1860(ra) # 800044b0 <begin_op>
      ilock(f->ip);
    80004bfc:	01893503          	ld	a0,24(s2)
    80004c00:	fffff097          	auipc	ra,0xfffff
    80004c04:	f0a080e7          	jalr	-246(ra) # 80003b0a <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004c08:	8756                	mv	a4,s5
    80004c0a:	02092683          	lw	a3,32(s2)
    80004c0e:	01698633          	add	a2,s3,s6
    80004c12:	4585                	li	a1,1
    80004c14:	01893503          	ld	a0,24(s2)
    80004c18:	fffff097          	auipc	ra,0xfffff
    80004c1c:	29e080e7          	jalr	670(ra) # 80003eb6 <writei>
    80004c20:	84aa                	mv	s1,a0
    80004c22:	00a05763          	blez	a0,80004c30 <filewrite+0xc0>
        f->off += r;
    80004c26:	02092783          	lw	a5,32(s2)
    80004c2a:	9fa9                	addw	a5,a5,a0
    80004c2c:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004c30:	01893503          	ld	a0,24(s2)
    80004c34:	fffff097          	auipc	ra,0xfffff
    80004c38:	f98080e7          	jalr	-104(ra) # 80003bcc <iunlock>
      end_op();
    80004c3c:	00000097          	auipc	ra,0x0
    80004c40:	8ee080e7          	jalr	-1810(ra) # 8000452a <end_op>

      if(r != n1){
    80004c44:	009a9f63          	bne	s5,s1,80004c62 <filewrite+0xf2>
        // error from writei
        break;
      }
      i += r;
    80004c48:	013489bb          	addw	s3,s1,s3
    while(i < n){
    80004c4c:	0149db63          	bge	s3,s4,80004c62 <filewrite+0xf2>
      int n1 = n - i;
    80004c50:	413a04bb          	subw	s1,s4,s3
      if(n1 > max)
    80004c54:	0004879b          	sext.w	a5,s1
    80004c58:	f8fbdce3          	bge	s7,a5,80004bf0 <filewrite+0x80>
    80004c5c:	84e2                	mv	s1,s8
    80004c5e:	bf49                	j	80004bf0 <filewrite+0x80>
    int i = 0;
    80004c60:	4981                	li	s3,0
    }
    ret = (i == n ? n : -1);
    80004c62:	033a1d63          	bne	s4,s3,80004c9c <filewrite+0x12c>
    80004c66:	8552                	mv	a0,s4
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004c68:	60a6                	ld	ra,72(sp)
    80004c6a:	6406                	ld	s0,64(sp)
    80004c6c:	74e2                	ld	s1,56(sp)
    80004c6e:	7942                	ld	s2,48(sp)
    80004c70:	79a2                	ld	s3,40(sp)
    80004c72:	7a02                	ld	s4,32(sp)
    80004c74:	6ae2                	ld	s5,24(sp)
    80004c76:	6b42                	ld	s6,16(sp)
    80004c78:	6ba2                	ld	s7,8(sp)
    80004c7a:	6c02                	ld	s8,0(sp)
    80004c7c:	6161                	add	sp,sp,80
    80004c7e:	8082                	ret
    panic("filewrite");
    80004c80:	00004517          	auipc	a0,0x4
    80004c84:	a6850513          	add	a0,a0,-1432 # 800086e8 <syscalls+0x288>
    80004c88:	ffffc097          	auipc	ra,0xffffc
    80004c8c:	8b4080e7          	jalr	-1868(ra) # 8000053c <panic>
    return -1;
    80004c90:	557d                	li	a0,-1
}
    80004c92:	8082                	ret
      return -1;
    80004c94:	557d                	li	a0,-1
    80004c96:	bfc9                	j	80004c68 <filewrite+0xf8>
    80004c98:	557d                	li	a0,-1
    80004c9a:	b7f9                	j	80004c68 <filewrite+0xf8>
    ret = (i == n ? n : -1);
    80004c9c:	557d                	li	a0,-1
    80004c9e:	b7e9                	j	80004c68 <filewrite+0xf8>

0000000080004ca0 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80004ca0:	7179                	add	sp,sp,-48
    80004ca2:	f406                	sd	ra,40(sp)
    80004ca4:	f022                	sd	s0,32(sp)
    80004ca6:	ec26                	sd	s1,24(sp)
    80004ca8:	e84a                	sd	s2,16(sp)
    80004caa:	e44e                	sd	s3,8(sp)
    80004cac:	e052                	sd	s4,0(sp)
    80004cae:	1800                	add	s0,sp,48
    80004cb0:	84aa                	mv	s1,a0
    80004cb2:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80004cb4:	0005b023          	sd	zero,0(a1)
    80004cb8:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004cbc:	00000097          	auipc	ra,0x0
    80004cc0:	bfc080e7          	jalr	-1028(ra) # 800048b8 <filealloc>
    80004cc4:	e088                	sd	a0,0(s1)
    80004cc6:	c551                	beqz	a0,80004d52 <pipealloc+0xb2>
    80004cc8:	00000097          	auipc	ra,0x0
    80004ccc:	bf0080e7          	jalr	-1040(ra) # 800048b8 <filealloc>
    80004cd0:	00aa3023          	sd	a0,0(s4)
    80004cd4:	c92d                	beqz	a0,80004d46 <pipealloc+0xa6>
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    80004cd6:	ffffc097          	auipc	ra,0xffffc
    80004cda:	e0c080e7          	jalr	-500(ra) # 80000ae2 <kalloc>
    80004cde:	892a                	mv	s2,a0
    80004ce0:	c125                	beqz	a0,80004d40 <pipealloc+0xa0>
    goto bad;
  pi->readopen = 1;
    80004ce2:	4985                	li	s3,1
    80004ce4:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004ce8:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80004cec:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004cf0:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004cf4:	00004597          	auipc	a1,0x4
    80004cf8:	a0458593          	add	a1,a1,-1532 # 800086f8 <syscalls+0x298>
    80004cfc:	ffffc097          	auipc	ra,0xffffc
    80004d00:	e46080e7          	jalr	-442(ra) # 80000b42 <initlock>
  (*f0)->type = FD_PIPE;
    80004d04:	609c                	ld	a5,0(s1)
    80004d06:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004d0a:	609c                	ld	a5,0(s1)
    80004d0c:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004d10:	609c                	ld	a5,0(s1)
    80004d12:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004d16:	609c                	ld	a5,0(s1)
    80004d18:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004d1c:	000a3783          	ld	a5,0(s4)
    80004d20:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004d24:	000a3783          	ld	a5,0(s4)
    80004d28:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004d2c:	000a3783          	ld	a5,0(s4)
    80004d30:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004d34:	000a3783          	ld	a5,0(s4)
    80004d38:	0127b823          	sd	s2,16(a5)
  return 0;
    80004d3c:	4501                	li	a0,0
    80004d3e:	a025                	j	80004d66 <pipealloc+0xc6>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    80004d40:	6088                	ld	a0,0(s1)
    80004d42:	e501                	bnez	a0,80004d4a <pipealloc+0xaa>
    80004d44:	a039                	j	80004d52 <pipealloc+0xb2>
    80004d46:	6088                	ld	a0,0(s1)
    80004d48:	c51d                	beqz	a0,80004d76 <pipealloc+0xd6>
    fileclose(*f0);
    80004d4a:	00000097          	auipc	ra,0x0
    80004d4e:	c2a080e7          	jalr	-982(ra) # 80004974 <fileclose>
  if(*f1)
    80004d52:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004d56:	557d                	li	a0,-1
  if(*f1)
    80004d58:	c799                	beqz	a5,80004d66 <pipealloc+0xc6>
    fileclose(*f1);
    80004d5a:	853e                	mv	a0,a5
    80004d5c:	00000097          	auipc	ra,0x0
    80004d60:	c18080e7          	jalr	-1000(ra) # 80004974 <fileclose>
  return -1;
    80004d64:	557d                	li	a0,-1
}
    80004d66:	70a2                	ld	ra,40(sp)
    80004d68:	7402                	ld	s0,32(sp)
    80004d6a:	64e2                	ld	s1,24(sp)
    80004d6c:	6942                	ld	s2,16(sp)
    80004d6e:	69a2                	ld	s3,8(sp)
    80004d70:	6a02                	ld	s4,0(sp)
    80004d72:	6145                	add	sp,sp,48
    80004d74:	8082                	ret
  return -1;
    80004d76:	557d                	li	a0,-1
    80004d78:	b7fd                	j	80004d66 <pipealloc+0xc6>

0000000080004d7a <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004d7a:	1101                	add	sp,sp,-32
    80004d7c:	ec06                	sd	ra,24(sp)
    80004d7e:	e822                	sd	s0,16(sp)
    80004d80:	e426                	sd	s1,8(sp)
    80004d82:	e04a                	sd	s2,0(sp)
    80004d84:	1000                	add	s0,sp,32
    80004d86:	84aa                	mv	s1,a0
    80004d88:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004d8a:	ffffc097          	auipc	ra,0xffffc
    80004d8e:	e48080e7          	jalr	-440(ra) # 80000bd2 <acquire>
  if(writable){
    80004d92:	02090d63          	beqz	s2,80004dcc <pipeclose+0x52>
    pi->writeopen = 0;
    80004d96:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004d9a:	21848513          	add	a0,s1,536
    80004d9e:	ffffd097          	auipc	ra,0xffffd
    80004da2:	390080e7          	jalr	912(ra) # 8000212e <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    80004da6:	2204b783          	ld	a5,544(s1)
    80004daa:	eb95                	bnez	a5,80004dde <pipeclose+0x64>
    release(&pi->lock);
    80004dac:	8526                	mv	a0,s1
    80004dae:	ffffc097          	auipc	ra,0xffffc
    80004db2:	ed8080e7          	jalr	-296(ra) # 80000c86 <release>
    kfree((char*)pi);
    80004db6:	8526                	mv	a0,s1
    80004db8:	ffffc097          	auipc	ra,0xffffc
    80004dbc:	c2c080e7          	jalr	-980(ra) # 800009e4 <kfree>
  } else
    release(&pi->lock);
}
    80004dc0:	60e2                	ld	ra,24(sp)
    80004dc2:	6442                	ld	s0,16(sp)
    80004dc4:	64a2                	ld	s1,8(sp)
    80004dc6:	6902                	ld	s2,0(sp)
    80004dc8:	6105                	add	sp,sp,32
    80004dca:	8082                	ret
    pi->readopen = 0;
    80004dcc:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80004dd0:	21c48513          	add	a0,s1,540
    80004dd4:	ffffd097          	auipc	ra,0xffffd
    80004dd8:	35a080e7          	jalr	858(ra) # 8000212e <wakeup>
    80004ddc:	b7e9                	j	80004da6 <pipeclose+0x2c>
    release(&pi->lock);
    80004dde:	8526                	mv	a0,s1
    80004de0:	ffffc097          	auipc	ra,0xffffc
    80004de4:	ea6080e7          	jalr	-346(ra) # 80000c86 <release>
}
    80004de8:	bfe1                	j	80004dc0 <pipeclose+0x46>

0000000080004dea <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004dea:	711d                	add	sp,sp,-96
    80004dec:	ec86                	sd	ra,88(sp)
    80004dee:	e8a2                	sd	s0,80(sp)
    80004df0:	e4a6                	sd	s1,72(sp)
    80004df2:	e0ca                	sd	s2,64(sp)
    80004df4:	fc4e                	sd	s3,56(sp)
    80004df6:	f852                	sd	s4,48(sp)
    80004df8:	f456                	sd	s5,40(sp)
    80004dfa:	f05a                	sd	s6,32(sp)
    80004dfc:	ec5e                	sd	s7,24(sp)
    80004dfe:	e862                	sd	s8,16(sp)
    80004e00:	1080                	add	s0,sp,96
    80004e02:	84aa                	mv	s1,a0
    80004e04:	8aae                	mv	s5,a1
    80004e06:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004e08:	ffffd097          	auipc	ra,0xffffd
    80004e0c:	ba6080e7          	jalr	-1114(ra) # 800019ae <myproc>
    80004e10:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004e12:	8526                	mv	a0,s1
    80004e14:	ffffc097          	auipc	ra,0xffffc
    80004e18:	dbe080e7          	jalr	-578(ra) # 80000bd2 <acquire>
  while(i < n){
    80004e1c:	0b405663          	blez	s4,80004ec8 <pipewrite+0xde>
  int i = 0;
    80004e20:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004e22:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004e24:	21848c13          	add	s8,s1,536
      sleep(&pi->nwrite, &pi->lock);
    80004e28:	21c48b93          	add	s7,s1,540
    80004e2c:	a089                	j	80004e6e <pipewrite+0x84>
      release(&pi->lock);
    80004e2e:	8526                	mv	a0,s1
    80004e30:	ffffc097          	auipc	ra,0xffffc
    80004e34:	e56080e7          	jalr	-426(ra) # 80000c86 <release>
      return -1;
    80004e38:	597d                	li	s2,-1
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004e3a:	854a                	mv	a0,s2
    80004e3c:	60e6                	ld	ra,88(sp)
    80004e3e:	6446                	ld	s0,80(sp)
    80004e40:	64a6                	ld	s1,72(sp)
    80004e42:	6906                	ld	s2,64(sp)
    80004e44:	79e2                	ld	s3,56(sp)
    80004e46:	7a42                	ld	s4,48(sp)
    80004e48:	7aa2                	ld	s5,40(sp)
    80004e4a:	7b02                	ld	s6,32(sp)
    80004e4c:	6be2                	ld	s7,24(sp)
    80004e4e:	6c42                	ld	s8,16(sp)
    80004e50:	6125                	add	sp,sp,96
    80004e52:	8082                	ret
      wakeup(&pi->nread);
    80004e54:	8562                	mv	a0,s8
    80004e56:	ffffd097          	auipc	ra,0xffffd
    80004e5a:	2d8080e7          	jalr	728(ra) # 8000212e <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80004e5e:	85a6                	mv	a1,s1
    80004e60:	855e                	mv	a0,s7
    80004e62:	ffffd097          	auipc	ra,0xffffd
    80004e66:	268080e7          	jalr	616(ra) # 800020ca <sleep>
  while(i < n){
    80004e6a:	07495063          	bge	s2,s4,80004eca <pipewrite+0xe0>
    if(pi->readopen == 0 || killed(pr)){
    80004e6e:	2204a783          	lw	a5,544(s1)
    80004e72:	dfd5                	beqz	a5,80004e2e <pipewrite+0x44>
    80004e74:	854e                	mv	a0,s3
    80004e76:	ffffd097          	auipc	ra,0xffffd
    80004e7a:	508080e7          	jalr	1288(ra) # 8000237e <killed>
    80004e7e:	f945                	bnez	a0,80004e2e <pipewrite+0x44>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    80004e80:	2184a783          	lw	a5,536(s1)
    80004e84:	21c4a703          	lw	a4,540(s1)
    80004e88:	2007879b          	addw	a5,a5,512
    80004e8c:	fcf704e3          	beq	a4,a5,80004e54 <pipewrite+0x6a>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004e90:	4685                	li	a3,1
    80004e92:	01590633          	add	a2,s2,s5
    80004e96:	faf40593          	add	a1,s0,-81
    80004e9a:	0509b503          	ld	a0,80(s3)
    80004e9e:	ffffd097          	auipc	ra,0xffffd
    80004ea2:	85c080e7          	jalr	-1956(ra) # 800016fa <copyin>
    80004ea6:	03650263          	beq	a0,s6,80004eca <pipewrite+0xe0>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004eaa:	21c4a783          	lw	a5,540(s1)
    80004eae:	0017871b          	addw	a4,a5,1
    80004eb2:	20e4ae23          	sw	a4,540(s1)
    80004eb6:	1ff7f793          	and	a5,a5,511
    80004eba:	97a6                	add	a5,a5,s1
    80004ebc:	faf44703          	lbu	a4,-81(s0)
    80004ec0:	00e78c23          	sb	a4,24(a5)
      i++;
    80004ec4:	2905                	addw	s2,s2,1
    80004ec6:	b755                	j	80004e6a <pipewrite+0x80>
  int i = 0;
    80004ec8:	4901                	li	s2,0
  wakeup(&pi->nread);
    80004eca:	21848513          	add	a0,s1,536
    80004ece:	ffffd097          	auipc	ra,0xffffd
    80004ed2:	260080e7          	jalr	608(ra) # 8000212e <wakeup>
  release(&pi->lock);
    80004ed6:	8526                	mv	a0,s1
    80004ed8:	ffffc097          	auipc	ra,0xffffc
    80004edc:	dae080e7          	jalr	-594(ra) # 80000c86 <release>
  return i;
    80004ee0:	bfa9                	j	80004e3a <pipewrite+0x50>

0000000080004ee2 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004ee2:	715d                	add	sp,sp,-80
    80004ee4:	e486                	sd	ra,72(sp)
    80004ee6:	e0a2                	sd	s0,64(sp)
    80004ee8:	fc26                	sd	s1,56(sp)
    80004eea:	f84a                	sd	s2,48(sp)
    80004eec:	f44e                	sd	s3,40(sp)
    80004eee:	f052                	sd	s4,32(sp)
    80004ef0:	ec56                	sd	s5,24(sp)
    80004ef2:	e85a                	sd	s6,16(sp)
    80004ef4:	0880                	add	s0,sp,80
    80004ef6:	84aa                	mv	s1,a0
    80004ef8:	892e                	mv	s2,a1
    80004efa:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004efc:	ffffd097          	auipc	ra,0xffffd
    80004f00:	ab2080e7          	jalr	-1358(ra) # 800019ae <myproc>
    80004f04:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    80004f06:	8526                	mv	a0,s1
    80004f08:	ffffc097          	auipc	ra,0xffffc
    80004f0c:	cca080e7          	jalr	-822(ra) # 80000bd2 <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004f10:	2184a703          	lw	a4,536(s1)
    80004f14:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004f18:	21848993          	add	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004f1c:	02f71763          	bne	a4,a5,80004f4a <piperead+0x68>
    80004f20:	2244a783          	lw	a5,548(s1)
    80004f24:	c39d                	beqz	a5,80004f4a <piperead+0x68>
    if(killed(pr)){
    80004f26:	8552                	mv	a0,s4
    80004f28:	ffffd097          	auipc	ra,0xffffd
    80004f2c:	456080e7          	jalr	1110(ra) # 8000237e <killed>
    80004f30:	e949                	bnez	a0,80004fc2 <piperead+0xe0>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004f32:	85a6                	mv	a1,s1
    80004f34:	854e                	mv	a0,s3
    80004f36:	ffffd097          	auipc	ra,0xffffd
    80004f3a:	194080e7          	jalr	404(ra) # 800020ca <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004f3e:	2184a703          	lw	a4,536(s1)
    80004f42:	21c4a783          	lw	a5,540(s1)
    80004f46:	fcf70de3          	beq	a4,a5,80004f20 <piperead+0x3e>
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004f4a:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004f4c:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004f4e:	05505463          	blez	s5,80004f96 <piperead+0xb4>
    if(pi->nread == pi->nwrite)
    80004f52:	2184a783          	lw	a5,536(s1)
    80004f56:	21c4a703          	lw	a4,540(s1)
    80004f5a:	02f70e63          	beq	a4,a5,80004f96 <piperead+0xb4>
    ch = pi->data[pi->nread++ % PIPESIZE];
    80004f5e:	0017871b          	addw	a4,a5,1
    80004f62:	20e4ac23          	sw	a4,536(s1)
    80004f66:	1ff7f793          	and	a5,a5,511
    80004f6a:	97a6                	add	a5,a5,s1
    80004f6c:	0187c783          	lbu	a5,24(a5)
    80004f70:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004f74:	4685                	li	a3,1
    80004f76:	fbf40613          	add	a2,s0,-65
    80004f7a:	85ca                	mv	a1,s2
    80004f7c:	050a3503          	ld	a0,80(s4)
    80004f80:	ffffc097          	auipc	ra,0xffffc
    80004f84:	6ee080e7          	jalr	1774(ra) # 8000166e <copyout>
    80004f88:	01650763          	beq	a0,s6,80004f96 <piperead+0xb4>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004f8c:	2985                	addw	s3,s3,1
    80004f8e:	0905                	add	s2,s2,1
    80004f90:	fd3a91e3          	bne	s5,s3,80004f52 <piperead+0x70>
    80004f94:	89d6                	mv	s3,s5
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    80004f96:	21c48513          	add	a0,s1,540
    80004f9a:	ffffd097          	auipc	ra,0xffffd
    80004f9e:	194080e7          	jalr	404(ra) # 8000212e <wakeup>
  release(&pi->lock);
    80004fa2:	8526                	mv	a0,s1
    80004fa4:	ffffc097          	auipc	ra,0xffffc
    80004fa8:	ce2080e7          	jalr	-798(ra) # 80000c86 <release>
  return i;
}
    80004fac:	854e                	mv	a0,s3
    80004fae:	60a6                	ld	ra,72(sp)
    80004fb0:	6406                	ld	s0,64(sp)
    80004fb2:	74e2                	ld	s1,56(sp)
    80004fb4:	7942                	ld	s2,48(sp)
    80004fb6:	79a2                	ld	s3,40(sp)
    80004fb8:	7a02                	ld	s4,32(sp)
    80004fba:	6ae2                	ld	s5,24(sp)
    80004fbc:	6b42                	ld	s6,16(sp)
    80004fbe:	6161                	add	sp,sp,80
    80004fc0:	8082                	ret
      release(&pi->lock);
    80004fc2:	8526                	mv	a0,s1
    80004fc4:	ffffc097          	auipc	ra,0xffffc
    80004fc8:	cc2080e7          	jalr	-830(ra) # 80000c86 <release>
      return -1;
    80004fcc:	59fd                	li	s3,-1
    80004fce:	bff9                	j	80004fac <piperead+0xca>

0000000080004fd0 <flags2perm>:
#include "elf.h"

static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

int flags2perm(int flags)
{
    80004fd0:	1141                	add	sp,sp,-16
    80004fd2:	e422                	sd	s0,8(sp)
    80004fd4:	0800                	add	s0,sp,16
    80004fd6:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    80004fd8:	8905                	and	a0,a0,1
    80004fda:	050e                	sll	a0,a0,0x3
      perm = PTE_X;
    if(flags & 0x2)
    80004fdc:	8b89                	and	a5,a5,2
    80004fde:	c399                	beqz	a5,80004fe4 <flags2perm+0x14>
      perm |= PTE_W;
    80004fe0:	00456513          	or	a0,a0,4
    return perm;
}
    80004fe4:	6422                	ld	s0,8(sp)
    80004fe6:	0141                	add	sp,sp,16
    80004fe8:	8082                	ret

0000000080004fea <exec>:

int
exec(char *path, char **argv)
{
    80004fea:	df010113          	add	sp,sp,-528
    80004fee:	20113423          	sd	ra,520(sp)
    80004ff2:	20813023          	sd	s0,512(sp)
    80004ff6:	ffa6                	sd	s1,504(sp)
    80004ff8:	fbca                	sd	s2,496(sp)
    80004ffa:	f7ce                	sd	s3,488(sp)
    80004ffc:	f3d2                	sd	s4,480(sp)
    80004ffe:	efd6                	sd	s5,472(sp)
    80005000:	ebda                	sd	s6,464(sp)
    80005002:	e7de                	sd	s7,456(sp)
    80005004:	e3e2                	sd	s8,448(sp)
    80005006:	ff66                	sd	s9,440(sp)
    80005008:	fb6a                	sd	s10,432(sp)
    8000500a:	f76e                	sd	s11,424(sp)
    8000500c:	0c00                	add	s0,sp,528
    8000500e:	892a                	mv	s2,a0
    80005010:	dea43c23          	sd	a0,-520(s0)
    80005014:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80005018:	ffffd097          	auipc	ra,0xffffd
    8000501c:	996080e7          	jalr	-1642(ra) # 800019ae <myproc>
    80005020:	84aa                	mv	s1,a0

  begin_op();
    80005022:	fffff097          	auipc	ra,0xfffff
    80005026:	48e080e7          	jalr	1166(ra) # 800044b0 <begin_op>

  if((ip = namei(path)) == 0){
    8000502a:	854a                	mv	a0,s2
    8000502c:	fffff097          	auipc	ra,0xfffff
    80005030:	284080e7          	jalr	644(ra) # 800042b0 <namei>
    80005034:	c92d                	beqz	a0,800050a6 <exec+0xbc>
    80005036:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80005038:	fffff097          	auipc	ra,0xfffff
    8000503c:	ad2080e7          	jalr	-1326(ra) # 80003b0a <ilock>

  // Check ELF header
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80005040:	04000713          	li	a4,64
    80005044:	4681                	li	a3,0
    80005046:	e5040613          	add	a2,s0,-432
    8000504a:	4581                	li	a1,0
    8000504c:	8552                	mv	a0,s4
    8000504e:	fffff097          	auipc	ra,0xfffff
    80005052:	d70080e7          	jalr	-656(ra) # 80003dbe <readi>
    80005056:	04000793          	li	a5,64
    8000505a:	00f51a63          	bne	a0,a5,8000506e <exec+0x84>
    goto bad;

  if(elf.magic != ELF_MAGIC)
    8000505e:	e5042703          	lw	a4,-432(s0)
    80005062:	464c47b7          	lui	a5,0x464c4
    80005066:	57f78793          	add	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    8000506a:	04f70463          	beq	a4,a5,800050b2 <exec+0xc8>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    8000506e:	8552                	mv	a0,s4
    80005070:	fffff097          	auipc	ra,0xfffff
    80005074:	cfc080e7          	jalr	-772(ra) # 80003d6c <iunlockput>
    end_op();
    80005078:	fffff097          	auipc	ra,0xfffff
    8000507c:	4b2080e7          	jalr	1202(ra) # 8000452a <end_op>
  }
  return -1;
    80005080:	557d                	li	a0,-1
}
    80005082:	20813083          	ld	ra,520(sp)
    80005086:	20013403          	ld	s0,512(sp)
    8000508a:	74fe                	ld	s1,504(sp)
    8000508c:	795e                	ld	s2,496(sp)
    8000508e:	79be                	ld	s3,488(sp)
    80005090:	7a1e                	ld	s4,480(sp)
    80005092:	6afe                	ld	s5,472(sp)
    80005094:	6b5e                	ld	s6,464(sp)
    80005096:	6bbe                	ld	s7,456(sp)
    80005098:	6c1e                	ld	s8,448(sp)
    8000509a:	7cfa                	ld	s9,440(sp)
    8000509c:	7d5a                	ld	s10,432(sp)
    8000509e:	7dba                	ld	s11,424(sp)
    800050a0:	21010113          	add	sp,sp,528
    800050a4:	8082                	ret
    end_op();
    800050a6:	fffff097          	auipc	ra,0xfffff
    800050aa:	484080e7          	jalr	1156(ra) # 8000452a <end_op>
    return -1;
    800050ae:	557d                	li	a0,-1
    800050b0:	bfc9                	j	80005082 <exec+0x98>
  if((pagetable = proc_pagetable(p)) == 0)
    800050b2:	8526                	mv	a0,s1
    800050b4:	ffffd097          	auipc	ra,0xffffd
    800050b8:	9be080e7          	jalr	-1602(ra) # 80001a72 <proc_pagetable>
    800050bc:	8b2a                	mv	s6,a0
    800050be:	d945                	beqz	a0,8000506e <exec+0x84>
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800050c0:	e7042d03          	lw	s10,-400(s0)
    800050c4:	e8845783          	lhu	a5,-376(s0)
    800050c8:	10078463          	beqz	a5,800051d0 <exec+0x1e6>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800050cc:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800050ce:	4d81                	li	s11,0
    if(ph.vaddr % PGSIZE != 0)
    800050d0:	6c85                	lui	s9,0x1
    800050d2:	fffc8793          	add	a5,s9,-1 # fff <_entry-0x7ffff001>
    800050d6:	def43823          	sd	a5,-528(s0)

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    if(sz - i < PGSIZE)
    800050da:	6a85                	lui	s5,0x1
    800050dc:	a0b5                	j	80005148 <exec+0x15e>
      panic("loadseg: address should exist");
    800050de:	00003517          	auipc	a0,0x3
    800050e2:	62250513          	add	a0,a0,1570 # 80008700 <syscalls+0x2a0>
    800050e6:	ffffb097          	auipc	ra,0xffffb
    800050ea:	456080e7          	jalr	1110(ra) # 8000053c <panic>
    if(sz - i < PGSIZE)
    800050ee:	2481                	sext.w	s1,s1
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    800050f0:	8726                	mv	a4,s1
    800050f2:	012c06bb          	addw	a3,s8,s2
    800050f6:	4581                	li	a1,0
    800050f8:	8552                	mv	a0,s4
    800050fa:	fffff097          	auipc	ra,0xfffff
    800050fe:	cc4080e7          	jalr	-828(ra) # 80003dbe <readi>
    80005102:	2501                	sext.w	a0,a0
    80005104:	24a49863          	bne	s1,a0,80005354 <exec+0x36a>
  for(i = 0; i < sz; i += PGSIZE){
    80005108:	012a893b          	addw	s2,s5,s2
    8000510c:	03397563          	bgeu	s2,s3,80005136 <exec+0x14c>
    pa = walkaddr(pagetable, va + i);
    80005110:	02091593          	sll	a1,s2,0x20
    80005114:	9181                	srl	a1,a1,0x20
    80005116:	95de                	add	a1,a1,s7
    80005118:	855a                	mv	a0,s6
    8000511a:	ffffc097          	auipc	ra,0xffffc
    8000511e:	f44080e7          	jalr	-188(ra) # 8000105e <walkaddr>
    80005122:	862a                	mv	a2,a0
    if(pa == 0)
    80005124:	dd4d                	beqz	a0,800050de <exec+0xf4>
    if(sz - i < PGSIZE)
    80005126:	412984bb          	subw	s1,s3,s2
    8000512a:	0004879b          	sext.w	a5,s1
    8000512e:	fcfcf0e3          	bgeu	s9,a5,800050ee <exec+0x104>
    80005132:	84d6                	mv	s1,s5
    80005134:	bf6d                	j	800050ee <exec+0x104>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    80005136:	e0843903          	ld	s2,-504(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000513a:	2d85                	addw	s11,s11,1
    8000513c:	038d0d1b          	addw	s10,s10,56
    80005140:	e8845783          	lhu	a5,-376(s0)
    80005144:	08fdd763          	bge	s11,a5,800051d2 <exec+0x1e8>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80005148:	2d01                	sext.w	s10,s10
    8000514a:	03800713          	li	a4,56
    8000514e:	86ea                	mv	a3,s10
    80005150:	e1840613          	add	a2,s0,-488
    80005154:	4581                	li	a1,0
    80005156:	8552                	mv	a0,s4
    80005158:	fffff097          	auipc	ra,0xfffff
    8000515c:	c66080e7          	jalr	-922(ra) # 80003dbe <readi>
    80005160:	03800793          	li	a5,56
    80005164:	1ef51663          	bne	a0,a5,80005350 <exec+0x366>
    if(ph.type != ELF_PROG_LOAD)
    80005168:	e1842783          	lw	a5,-488(s0)
    8000516c:	4705                	li	a4,1
    8000516e:	fce796e3          	bne	a5,a4,8000513a <exec+0x150>
    if(ph.memsz < ph.filesz)
    80005172:	e4043483          	ld	s1,-448(s0)
    80005176:	e3843783          	ld	a5,-456(s0)
    8000517a:	1ef4e863          	bltu	s1,a5,8000536a <exec+0x380>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    8000517e:	e2843783          	ld	a5,-472(s0)
    80005182:	94be                	add	s1,s1,a5
    80005184:	1ef4e663          	bltu	s1,a5,80005370 <exec+0x386>
    if(ph.vaddr % PGSIZE != 0)
    80005188:	df043703          	ld	a4,-528(s0)
    8000518c:	8ff9                	and	a5,a5,a4
    8000518e:	1e079463          	bnez	a5,80005376 <exec+0x38c>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    80005192:	e1c42503          	lw	a0,-484(s0)
    80005196:	00000097          	auipc	ra,0x0
    8000519a:	e3a080e7          	jalr	-454(ra) # 80004fd0 <flags2perm>
    8000519e:	86aa                	mv	a3,a0
    800051a0:	8626                	mv	a2,s1
    800051a2:	85ca                	mv	a1,s2
    800051a4:	855a                	mv	a0,s6
    800051a6:	ffffc097          	auipc	ra,0xffffc
    800051aa:	26c080e7          	jalr	620(ra) # 80001412 <uvmalloc>
    800051ae:	e0a43423          	sd	a0,-504(s0)
    800051b2:	1c050563          	beqz	a0,8000537c <exec+0x392>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    800051b6:	e2843b83          	ld	s7,-472(s0)
    800051ba:	e2042c03          	lw	s8,-480(s0)
    800051be:	e3842983          	lw	s3,-456(s0)
  for(i = 0; i < sz; i += PGSIZE){
    800051c2:	00098463          	beqz	s3,800051ca <exec+0x1e0>
    800051c6:	4901                	li	s2,0
    800051c8:	b7a1                	j	80005110 <exec+0x126>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    800051ca:	e0843903          	ld	s2,-504(s0)
    800051ce:	b7b5                	j	8000513a <exec+0x150>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800051d0:	4901                	li	s2,0
  iunlockput(ip);
    800051d2:	8552                	mv	a0,s4
    800051d4:	fffff097          	auipc	ra,0xfffff
    800051d8:	b98080e7          	jalr	-1128(ra) # 80003d6c <iunlockput>
  end_op();
    800051dc:	fffff097          	auipc	ra,0xfffff
    800051e0:	34e080e7          	jalr	846(ra) # 8000452a <end_op>
  p = myproc();
    800051e4:	ffffc097          	auipc	ra,0xffffc
    800051e8:	7ca080e7          	jalr	1994(ra) # 800019ae <myproc>
    800051ec:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    800051ee:	04853c83          	ld	s9,72(a0)
  sz = PGROUNDUP(sz);
    800051f2:	6985                	lui	s3,0x1
    800051f4:	19fd                	add	s3,s3,-1 # fff <_entry-0x7ffff001>
    800051f6:	99ca                	add	s3,s3,s2
    800051f8:	77fd                	lui	a5,0xfffff
    800051fa:	00f9f9b3          	and	s3,s3,a5
  if((sz1 = uvmalloc(pagetable, sz, sz + 2*PGSIZE, PTE_W)) == 0)
    800051fe:	4691                	li	a3,4
    80005200:	6609                	lui	a2,0x2
    80005202:	964e                	add	a2,a2,s3
    80005204:	85ce                	mv	a1,s3
    80005206:	855a                	mv	a0,s6
    80005208:	ffffc097          	auipc	ra,0xffffc
    8000520c:	20a080e7          	jalr	522(ra) # 80001412 <uvmalloc>
    80005210:	892a                	mv	s2,a0
    80005212:	e0a43423          	sd	a0,-504(s0)
    80005216:	e509                	bnez	a0,80005220 <exec+0x236>
  if(pagetable)
    80005218:	e1343423          	sd	s3,-504(s0)
    8000521c:	4a01                	li	s4,0
    8000521e:	aa1d                	j	80005354 <exec+0x36a>
  uvmclear(pagetable, sz-2*PGSIZE);
    80005220:	75f9                	lui	a1,0xffffe
    80005222:	95aa                	add	a1,a1,a0
    80005224:	855a                	mv	a0,s6
    80005226:	ffffc097          	auipc	ra,0xffffc
    8000522a:	416080e7          	jalr	1046(ra) # 8000163c <uvmclear>
  stackbase = sp - PGSIZE;
    8000522e:	7bfd                	lui	s7,0xfffff
    80005230:	9bca                	add	s7,s7,s2
  for(argc = 0; argv[argc]; argc++) {
    80005232:	e0043783          	ld	a5,-512(s0)
    80005236:	6388                	ld	a0,0(a5)
    80005238:	c52d                	beqz	a0,800052a2 <exec+0x2b8>
    8000523a:	e9040993          	add	s3,s0,-368
    8000523e:	f9040c13          	add	s8,s0,-112
    80005242:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    80005244:	ffffc097          	auipc	ra,0xffffc
    80005248:	c04080e7          	jalr	-1020(ra) # 80000e48 <strlen>
    8000524c:	0015079b          	addw	a5,a0,1
    80005250:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80005254:	ff07f913          	and	s2,a5,-16
    if(sp < stackbase)
    80005258:	13796563          	bltu	s2,s7,80005382 <exec+0x398>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    8000525c:	e0043d03          	ld	s10,-512(s0)
    80005260:	000d3a03          	ld	s4,0(s10)
    80005264:	8552                	mv	a0,s4
    80005266:	ffffc097          	auipc	ra,0xffffc
    8000526a:	be2080e7          	jalr	-1054(ra) # 80000e48 <strlen>
    8000526e:	0015069b          	addw	a3,a0,1
    80005272:	8652                	mv	a2,s4
    80005274:	85ca                	mv	a1,s2
    80005276:	855a                	mv	a0,s6
    80005278:	ffffc097          	auipc	ra,0xffffc
    8000527c:	3f6080e7          	jalr	1014(ra) # 8000166e <copyout>
    80005280:	10054363          	bltz	a0,80005386 <exec+0x39c>
    ustack[argc] = sp;
    80005284:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    80005288:	0485                	add	s1,s1,1
    8000528a:	008d0793          	add	a5,s10,8
    8000528e:	e0f43023          	sd	a5,-512(s0)
    80005292:	008d3503          	ld	a0,8(s10)
    80005296:	c909                	beqz	a0,800052a8 <exec+0x2be>
    if(argc >= MAXARG)
    80005298:	09a1                	add	s3,s3,8
    8000529a:	fb8995e3          	bne	s3,s8,80005244 <exec+0x25a>
  ip = 0;
    8000529e:	4a01                	li	s4,0
    800052a0:	a855                	j	80005354 <exec+0x36a>
  sp = sz;
    800052a2:	e0843903          	ld	s2,-504(s0)
  for(argc = 0; argv[argc]; argc++) {
    800052a6:	4481                	li	s1,0
  ustack[argc] = 0;
    800052a8:	00349793          	sll	a5,s1,0x3
    800052ac:	f9078793          	add	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7ffdc000>
    800052b0:	97a2                	add	a5,a5,s0
    800052b2:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    800052b6:	00148693          	add	a3,s1,1
    800052ba:	068e                	sll	a3,a3,0x3
    800052bc:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    800052c0:	ff097913          	and	s2,s2,-16
  sz = sz1;
    800052c4:	e0843983          	ld	s3,-504(s0)
  if(sp < stackbase)
    800052c8:	f57968e3          	bltu	s2,s7,80005218 <exec+0x22e>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    800052cc:	e9040613          	add	a2,s0,-368
    800052d0:	85ca                	mv	a1,s2
    800052d2:	855a                	mv	a0,s6
    800052d4:	ffffc097          	auipc	ra,0xffffc
    800052d8:	39a080e7          	jalr	922(ra) # 8000166e <copyout>
    800052dc:	0a054763          	bltz	a0,8000538a <exec+0x3a0>
  p->trapframe->a1 = sp;
    800052e0:	058ab783          	ld	a5,88(s5) # 1058 <_entry-0x7fffefa8>
    800052e4:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    800052e8:	df843783          	ld	a5,-520(s0)
    800052ec:	0007c703          	lbu	a4,0(a5)
    800052f0:	cf11                	beqz	a4,8000530c <exec+0x322>
    800052f2:	0785                	add	a5,a5,1
    if(*s == '/')
    800052f4:	02f00693          	li	a3,47
    800052f8:	a039                	j	80005306 <exec+0x31c>
      last = s+1;
    800052fa:	def43c23          	sd	a5,-520(s0)
  for(last=s=path; *s; s++)
    800052fe:	0785                	add	a5,a5,1
    80005300:	fff7c703          	lbu	a4,-1(a5)
    80005304:	c701                	beqz	a4,8000530c <exec+0x322>
    if(*s == '/')
    80005306:	fed71ce3          	bne	a4,a3,800052fe <exec+0x314>
    8000530a:	bfc5                	j	800052fa <exec+0x310>
  safestrcpy(p->name, last, sizeof(p->name));
    8000530c:	4641                	li	a2,16
    8000530e:	df843583          	ld	a1,-520(s0)
    80005312:	158a8513          	add	a0,s5,344
    80005316:	ffffc097          	auipc	ra,0xffffc
    8000531a:	b00080e7          	jalr	-1280(ra) # 80000e16 <safestrcpy>
  oldpagetable = p->pagetable;
    8000531e:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    80005322:	056ab823          	sd	s6,80(s5)
  p->sz = sz;
    80005326:	e0843783          	ld	a5,-504(s0)
    8000532a:	04fab423          	sd	a5,72(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = main
    8000532e:	058ab783          	ld	a5,88(s5)
    80005332:	e6843703          	ld	a4,-408(s0)
    80005336:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80005338:	058ab783          	ld	a5,88(s5)
    8000533c:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80005340:	85e6                	mv	a1,s9
    80005342:	ffffc097          	auipc	ra,0xffffc
    80005346:	7cc080e7          	jalr	1996(ra) # 80001b0e <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    8000534a:	0004851b          	sext.w	a0,s1
    8000534e:	bb15                	j	80005082 <exec+0x98>
    80005350:	e1243423          	sd	s2,-504(s0)
    proc_freepagetable(pagetable, sz);
    80005354:	e0843583          	ld	a1,-504(s0)
    80005358:	855a                	mv	a0,s6
    8000535a:	ffffc097          	auipc	ra,0xffffc
    8000535e:	7b4080e7          	jalr	1972(ra) # 80001b0e <proc_freepagetable>
  return -1;
    80005362:	557d                	li	a0,-1
  if(ip){
    80005364:	d00a0fe3          	beqz	s4,80005082 <exec+0x98>
    80005368:	b319                	j	8000506e <exec+0x84>
    8000536a:	e1243423          	sd	s2,-504(s0)
    8000536e:	b7dd                	j	80005354 <exec+0x36a>
    80005370:	e1243423          	sd	s2,-504(s0)
    80005374:	b7c5                	j	80005354 <exec+0x36a>
    80005376:	e1243423          	sd	s2,-504(s0)
    8000537a:	bfe9                	j	80005354 <exec+0x36a>
    8000537c:	e1243423          	sd	s2,-504(s0)
    80005380:	bfd1                	j	80005354 <exec+0x36a>
  ip = 0;
    80005382:	4a01                	li	s4,0
    80005384:	bfc1                	j	80005354 <exec+0x36a>
    80005386:	4a01                	li	s4,0
  if(pagetable)
    80005388:	b7f1                	j	80005354 <exec+0x36a>
  sz = sz1;
    8000538a:	e0843983          	ld	s3,-504(s0)
    8000538e:	b569                	j	80005218 <exec+0x22e>

0000000080005390 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80005390:	7179                	add	sp,sp,-48
    80005392:	f406                	sd	ra,40(sp)
    80005394:	f022                	sd	s0,32(sp)
    80005396:	ec26                	sd	s1,24(sp)
    80005398:	e84a                	sd	s2,16(sp)
    8000539a:	1800                	add	s0,sp,48
    8000539c:	892e                	mv	s2,a1
    8000539e:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    800053a0:	fdc40593          	add	a1,s0,-36
    800053a4:	ffffe097          	auipc	ra,0xffffe
    800053a8:	a48080e7          	jalr	-1464(ra) # 80002dec <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    800053ac:	fdc42703          	lw	a4,-36(s0)
    800053b0:	47bd                	li	a5,15
    800053b2:	02e7eb63          	bltu	a5,a4,800053e8 <argfd+0x58>
    800053b6:	ffffc097          	auipc	ra,0xffffc
    800053ba:	5f8080e7          	jalr	1528(ra) # 800019ae <myproc>
    800053be:	fdc42703          	lw	a4,-36(s0)
    800053c2:	01a70793          	add	a5,a4,26
    800053c6:	078e                	sll	a5,a5,0x3
    800053c8:	953e                	add	a0,a0,a5
    800053ca:	611c                	ld	a5,0(a0)
    800053cc:	c385                	beqz	a5,800053ec <argfd+0x5c>
    return -1;
  if(pfd)
    800053ce:	00090463          	beqz	s2,800053d6 <argfd+0x46>
    *pfd = fd;
    800053d2:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    800053d6:	4501                	li	a0,0
  if(pf)
    800053d8:	c091                	beqz	s1,800053dc <argfd+0x4c>
    *pf = f;
    800053da:	e09c                	sd	a5,0(s1)
}
    800053dc:	70a2                	ld	ra,40(sp)
    800053de:	7402                	ld	s0,32(sp)
    800053e0:	64e2                	ld	s1,24(sp)
    800053e2:	6942                	ld	s2,16(sp)
    800053e4:	6145                	add	sp,sp,48
    800053e6:	8082                	ret
    return -1;
    800053e8:	557d                	li	a0,-1
    800053ea:	bfcd                	j	800053dc <argfd+0x4c>
    800053ec:	557d                	li	a0,-1
    800053ee:	b7fd                	j	800053dc <argfd+0x4c>

00000000800053f0 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    800053f0:	1101                	add	sp,sp,-32
    800053f2:	ec06                	sd	ra,24(sp)
    800053f4:	e822                	sd	s0,16(sp)
    800053f6:	e426                	sd	s1,8(sp)
    800053f8:	1000                	add	s0,sp,32
    800053fa:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    800053fc:	ffffc097          	auipc	ra,0xffffc
    80005400:	5b2080e7          	jalr	1458(ra) # 800019ae <myproc>
    80005404:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80005406:	0d050793          	add	a5,a0,208
    8000540a:	4501                	li	a0,0
    8000540c:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    8000540e:	6398                	ld	a4,0(a5)
    80005410:	cb19                	beqz	a4,80005426 <fdalloc+0x36>
  for(fd = 0; fd < NOFILE; fd++){
    80005412:	2505                	addw	a0,a0,1
    80005414:	07a1                	add	a5,a5,8
    80005416:	fed51ce3          	bne	a0,a3,8000540e <fdalloc+0x1e>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    8000541a:	557d                	li	a0,-1
}
    8000541c:	60e2                	ld	ra,24(sp)
    8000541e:	6442                	ld	s0,16(sp)
    80005420:	64a2                	ld	s1,8(sp)
    80005422:	6105                	add	sp,sp,32
    80005424:	8082                	ret
      p->ofile[fd] = f;
    80005426:	01a50793          	add	a5,a0,26
    8000542a:	078e                	sll	a5,a5,0x3
    8000542c:	963e                	add	a2,a2,a5
    8000542e:	e204                	sd	s1,0(a2)
      return fd;
    80005430:	b7f5                	j	8000541c <fdalloc+0x2c>

0000000080005432 <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    80005432:	715d                	add	sp,sp,-80
    80005434:	e486                	sd	ra,72(sp)
    80005436:	e0a2                	sd	s0,64(sp)
    80005438:	fc26                	sd	s1,56(sp)
    8000543a:	f84a                	sd	s2,48(sp)
    8000543c:	f44e                	sd	s3,40(sp)
    8000543e:	f052                	sd	s4,32(sp)
    80005440:	ec56                	sd	s5,24(sp)
    80005442:	e85a                	sd	s6,16(sp)
    80005444:	0880                	add	s0,sp,80
    80005446:	8b2e                	mv	s6,a1
    80005448:	89b2                	mv	s3,a2
    8000544a:	8936                	mv	s2,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    8000544c:	fb040593          	add	a1,s0,-80
    80005450:	fffff097          	auipc	ra,0xfffff
    80005454:	e7e080e7          	jalr	-386(ra) # 800042ce <nameiparent>
    80005458:	84aa                	mv	s1,a0
    8000545a:	14050b63          	beqz	a0,800055b0 <create+0x17e>
    return 0;

  ilock(dp);
    8000545e:	ffffe097          	auipc	ra,0xffffe
    80005462:	6ac080e7          	jalr	1708(ra) # 80003b0a <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80005466:	4601                	li	a2,0
    80005468:	fb040593          	add	a1,s0,-80
    8000546c:	8526                	mv	a0,s1
    8000546e:	fffff097          	auipc	ra,0xfffff
    80005472:	b80080e7          	jalr	-1152(ra) # 80003fee <dirlookup>
    80005476:	8aaa                	mv	s5,a0
    80005478:	c921                	beqz	a0,800054c8 <create+0x96>
    iunlockput(dp);
    8000547a:	8526                	mv	a0,s1
    8000547c:	fffff097          	auipc	ra,0xfffff
    80005480:	8f0080e7          	jalr	-1808(ra) # 80003d6c <iunlockput>
    ilock(ip);
    80005484:	8556                	mv	a0,s5
    80005486:	ffffe097          	auipc	ra,0xffffe
    8000548a:	684080e7          	jalr	1668(ra) # 80003b0a <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    8000548e:	4789                	li	a5,2
    80005490:	02fb1563          	bne	s6,a5,800054ba <create+0x88>
    80005494:	044ad783          	lhu	a5,68(s5)
    80005498:	37f9                	addw	a5,a5,-2
    8000549a:	17c2                	sll	a5,a5,0x30
    8000549c:	93c1                	srl	a5,a5,0x30
    8000549e:	4705                	li	a4,1
    800054a0:	00f76d63          	bltu	a4,a5,800054ba <create+0x88>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    800054a4:	8556                	mv	a0,s5
    800054a6:	60a6                	ld	ra,72(sp)
    800054a8:	6406                	ld	s0,64(sp)
    800054aa:	74e2                	ld	s1,56(sp)
    800054ac:	7942                	ld	s2,48(sp)
    800054ae:	79a2                	ld	s3,40(sp)
    800054b0:	7a02                	ld	s4,32(sp)
    800054b2:	6ae2                	ld	s5,24(sp)
    800054b4:	6b42                	ld	s6,16(sp)
    800054b6:	6161                	add	sp,sp,80
    800054b8:	8082                	ret
    iunlockput(ip);
    800054ba:	8556                	mv	a0,s5
    800054bc:	fffff097          	auipc	ra,0xfffff
    800054c0:	8b0080e7          	jalr	-1872(ra) # 80003d6c <iunlockput>
    return 0;
    800054c4:	4a81                	li	s5,0
    800054c6:	bff9                	j	800054a4 <create+0x72>
  if((ip = ialloc(dp->dev, type)) == 0){
    800054c8:	85da                	mv	a1,s6
    800054ca:	4088                	lw	a0,0(s1)
    800054cc:	ffffe097          	auipc	ra,0xffffe
    800054d0:	4a6080e7          	jalr	1190(ra) # 80003972 <ialloc>
    800054d4:	8a2a                	mv	s4,a0
    800054d6:	c529                	beqz	a0,80005520 <create+0xee>
  ilock(ip);
    800054d8:	ffffe097          	auipc	ra,0xffffe
    800054dc:	632080e7          	jalr	1586(ra) # 80003b0a <ilock>
  ip->major = major;
    800054e0:	053a1323          	sh	s3,70(s4)
  ip->minor = minor;
    800054e4:	052a1423          	sh	s2,72(s4)
  ip->nlink = 1;
    800054e8:	4905                	li	s2,1
    800054ea:	052a1523          	sh	s2,74(s4)
  iupdate(ip);
    800054ee:	8552                	mv	a0,s4
    800054f0:	ffffe097          	auipc	ra,0xffffe
    800054f4:	54e080e7          	jalr	1358(ra) # 80003a3e <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    800054f8:	032b0b63          	beq	s6,s2,8000552e <create+0xfc>
  if(dirlink(dp, name, ip->inum) < 0)
    800054fc:	004a2603          	lw	a2,4(s4)
    80005500:	fb040593          	add	a1,s0,-80
    80005504:	8526                	mv	a0,s1
    80005506:	fffff097          	auipc	ra,0xfffff
    8000550a:	cf8080e7          	jalr	-776(ra) # 800041fe <dirlink>
    8000550e:	06054f63          	bltz	a0,8000558c <create+0x15a>
  iunlockput(dp);
    80005512:	8526                	mv	a0,s1
    80005514:	fffff097          	auipc	ra,0xfffff
    80005518:	858080e7          	jalr	-1960(ra) # 80003d6c <iunlockput>
  return ip;
    8000551c:	8ad2                	mv	s5,s4
    8000551e:	b759                	j	800054a4 <create+0x72>
    iunlockput(dp);
    80005520:	8526                	mv	a0,s1
    80005522:	fffff097          	auipc	ra,0xfffff
    80005526:	84a080e7          	jalr	-1974(ra) # 80003d6c <iunlockput>
    return 0;
    8000552a:	8ad2                	mv	s5,s4
    8000552c:	bfa5                	j	800054a4 <create+0x72>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    8000552e:	004a2603          	lw	a2,4(s4)
    80005532:	00003597          	auipc	a1,0x3
    80005536:	1ee58593          	add	a1,a1,494 # 80008720 <syscalls+0x2c0>
    8000553a:	8552                	mv	a0,s4
    8000553c:	fffff097          	auipc	ra,0xfffff
    80005540:	cc2080e7          	jalr	-830(ra) # 800041fe <dirlink>
    80005544:	04054463          	bltz	a0,8000558c <create+0x15a>
    80005548:	40d0                	lw	a2,4(s1)
    8000554a:	00003597          	auipc	a1,0x3
    8000554e:	1de58593          	add	a1,a1,478 # 80008728 <syscalls+0x2c8>
    80005552:	8552                	mv	a0,s4
    80005554:	fffff097          	auipc	ra,0xfffff
    80005558:	caa080e7          	jalr	-854(ra) # 800041fe <dirlink>
    8000555c:	02054863          	bltz	a0,8000558c <create+0x15a>
  if(dirlink(dp, name, ip->inum) < 0)
    80005560:	004a2603          	lw	a2,4(s4)
    80005564:	fb040593          	add	a1,s0,-80
    80005568:	8526                	mv	a0,s1
    8000556a:	fffff097          	auipc	ra,0xfffff
    8000556e:	c94080e7          	jalr	-876(ra) # 800041fe <dirlink>
    80005572:	00054d63          	bltz	a0,8000558c <create+0x15a>
    dp->nlink++;  // for ".."
    80005576:	04a4d783          	lhu	a5,74(s1)
    8000557a:	2785                	addw	a5,a5,1
    8000557c:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005580:	8526                	mv	a0,s1
    80005582:	ffffe097          	auipc	ra,0xffffe
    80005586:	4bc080e7          	jalr	1212(ra) # 80003a3e <iupdate>
    8000558a:	b761                	j	80005512 <create+0xe0>
  ip->nlink = 0;
    8000558c:	040a1523          	sh	zero,74(s4)
  iupdate(ip);
    80005590:	8552                	mv	a0,s4
    80005592:	ffffe097          	auipc	ra,0xffffe
    80005596:	4ac080e7          	jalr	1196(ra) # 80003a3e <iupdate>
  iunlockput(ip);
    8000559a:	8552                	mv	a0,s4
    8000559c:	ffffe097          	auipc	ra,0xffffe
    800055a0:	7d0080e7          	jalr	2000(ra) # 80003d6c <iunlockput>
  iunlockput(dp);
    800055a4:	8526                	mv	a0,s1
    800055a6:	ffffe097          	auipc	ra,0xffffe
    800055aa:	7c6080e7          	jalr	1990(ra) # 80003d6c <iunlockput>
  return 0;
    800055ae:	bddd                	j	800054a4 <create+0x72>
    return 0;
    800055b0:	8aaa                	mv	s5,a0
    800055b2:	bdcd                	j	800054a4 <create+0x72>

00000000800055b4 <sys_dup>:
{
    800055b4:	7179                	add	sp,sp,-48
    800055b6:	f406                	sd	ra,40(sp)
    800055b8:	f022                	sd	s0,32(sp)
    800055ba:	ec26                	sd	s1,24(sp)
    800055bc:	e84a                	sd	s2,16(sp)
    800055be:	1800                	add	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    800055c0:	fd840613          	add	a2,s0,-40
    800055c4:	4581                	li	a1,0
    800055c6:	4501                	li	a0,0
    800055c8:	00000097          	auipc	ra,0x0
    800055cc:	dc8080e7          	jalr	-568(ra) # 80005390 <argfd>
    return -1;
    800055d0:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    800055d2:	02054363          	bltz	a0,800055f8 <sys_dup+0x44>
  if((fd=fdalloc(f)) < 0)
    800055d6:	fd843903          	ld	s2,-40(s0)
    800055da:	854a                	mv	a0,s2
    800055dc:	00000097          	auipc	ra,0x0
    800055e0:	e14080e7          	jalr	-492(ra) # 800053f0 <fdalloc>
    800055e4:	84aa                	mv	s1,a0
    return -1;
    800055e6:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    800055e8:	00054863          	bltz	a0,800055f8 <sys_dup+0x44>
  filedup(f);
    800055ec:	854a                	mv	a0,s2
    800055ee:	fffff097          	auipc	ra,0xfffff
    800055f2:	334080e7          	jalr	820(ra) # 80004922 <filedup>
  return fd;
    800055f6:	87a6                	mv	a5,s1
}
    800055f8:	853e                	mv	a0,a5
    800055fa:	70a2                	ld	ra,40(sp)
    800055fc:	7402                	ld	s0,32(sp)
    800055fe:	64e2                	ld	s1,24(sp)
    80005600:	6942                	ld	s2,16(sp)
    80005602:	6145                	add	sp,sp,48
    80005604:	8082                	ret

0000000080005606 <sys_read>:
{
    80005606:	7179                	add	sp,sp,-48
    80005608:	f406                	sd	ra,40(sp)
    8000560a:	f022                	sd	s0,32(sp)
    8000560c:	1800                	add	s0,sp,48
  argaddr(1, &p);
    8000560e:	fd840593          	add	a1,s0,-40
    80005612:	4505                	li	a0,1
    80005614:	ffffd097          	auipc	ra,0xffffd
    80005618:	7f8080e7          	jalr	2040(ra) # 80002e0c <argaddr>
  argint(2, &n);
    8000561c:	fe440593          	add	a1,s0,-28
    80005620:	4509                	li	a0,2
    80005622:	ffffd097          	auipc	ra,0xffffd
    80005626:	7ca080e7          	jalr	1994(ra) # 80002dec <argint>
  if(argfd(0, 0, &f) < 0)
    8000562a:	fe840613          	add	a2,s0,-24
    8000562e:	4581                	li	a1,0
    80005630:	4501                	li	a0,0
    80005632:	00000097          	auipc	ra,0x0
    80005636:	d5e080e7          	jalr	-674(ra) # 80005390 <argfd>
    8000563a:	87aa                	mv	a5,a0
    return -1;
    8000563c:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    8000563e:	0007cc63          	bltz	a5,80005656 <sys_read+0x50>
  return fileread(f, p, n);
    80005642:	fe442603          	lw	a2,-28(s0)
    80005646:	fd843583          	ld	a1,-40(s0)
    8000564a:	fe843503          	ld	a0,-24(s0)
    8000564e:	fffff097          	auipc	ra,0xfffff
    80005652:	460080e7          	jalr	1120(ra) # 80004aae <fileread>
}
    80005656:	70a2                	ld	ra,40(sp)
    80005658:	7402                	ld	s0,32(sp)
    8000565a:	6145                	add	sp,sp,48
    8000565c:	8082                	ret

000000008000565e <sys_write>:
{
    8000565e:	7179                	add	sp,sp,-48
    80005660:	f406                	sd	ra,40(sp)
    80005662:	f022                	sd	s0,32(sp)
    80005664:	1800                	add	s0,sp,48
  argaddr(1, &p);
    80005666:	fd840593          	add	a1,s0,-40
    8000566a:	4505                	li	a0,1
    8000566c:	ffffd097          	auipc	ra,0xffffd
    80005670:	7a0080e7          	jalr	1952(ra) # 80002e0c <argaddr>
  argint(2, &n);
    80005674:	fe440593          	add	a1,s0,-28
    80005678:	4509                	li	a0,2
    8000567a:	ffffd097          	auipc	ra,0xffffd
    8000567e:	772080e7          	jalr	1906(ra) # 80002dec <argint>
  if(argfd(0, 0, &f) < 0)
    80005682:	fe840613          	add	a2,s0,-24
    80005686:	4581                	li	a1,0
    80005688:	4501                	li	a0,0
    8000568a:	00000097          	auipc	ra,0x0
    8000568e:	d06080e7          	jalr	-762(ra) # 80005390 <argfd>
    80005692:	87aa                	mv	a5,a0
    return -1;
    80005694:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80005696:	0007cc63          	bltz	a5,800056ae <sys_write+0x50>
  return filewrite(f, p, n);
    8000569a:	fe442603          	lw	a2,-28(s0)
    8000569e:	fd843583          	ld	a1,-40(s0)
    800056a2:	fe843503          	ld	a0,-24(s0)
    800056a6:	fffff097          	auipc	ra,0xfffff
    800056aa:	4ca080e7          	jalr	1226(ra) # 80004b70 <filewrite>
}
    800056ae:	70a2                	ld	ra,40(sp)
    800056b0:	7402                	ld	s0,32(sp)
    800056b2:	6145                	add	sp,sp,48
    800056b4:	8082                	ret

00000000800056b6 <sys_close>:
{
    800056b6:	1101                	add	sp,sp,-32
    800056b8:	ec06                	sd	ra,24(sp)
    800056ba:	e822                	sd	s0,16(sp)
    800056bc:	1000                	add	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    800056be:	fe040613          	add	a2,s0,-32
    800056c2:	fec40593          	add	a1,s0,-20
    800056c6:	4501                	li	a0,0
    800056c8:	00000097          	auipc	ra,0x0
    800056cc:	cc8080e7          	jalr	-824(ra) # 80005390 <argfd>
    return -1;
    800056d0:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    800056d2:	02054463          	bltz	a0,800056fa <sys_close+0x44>
  myproc()->ofile[fd] = 0;
    800056d6:	ffffc097          	auipc	ra,0xffffc
    800056da:	2d8080e7          	jalr	728(ra) # 800019ae <myproc>
    800056de:	fec42783          	lw	a5,-20(s0)
    800056e2:	07e9                	add	a5,a5,26
    800056e4:	078e                	sll	a5,a5,0x3
    800056e6:	953e                	add	a0,a0,a5
    800056e8:	00053023          	sd	zero,0(a0)
  fileclose(f);
    800056ec:	fe043503          	ld	a0,-32(s0)
    800056f0:	fffff097          	auipc	ra,0xfffff
    800056f4:	284080e7          	jalr	644(ra) # 80004974 <fileclose>
  return 0;
    800056f8:	4781                	li	a5,0
}
    800056fa:	853e                	mv	a0,a5
    800056fc:	60e2                	ld	ra,24(sp)
    800056fe:	6442                	ld	s0,16(sp)
    80005700:	6105                	add	sp,sp,32
    80005702:	8082                	ret

0000000080005704 <sys_fstat>:
{
    80005704:	1101                	add	sp,sp,-32
    80005706:	ec06                	sd	ra,24(sp)
    80005708:	e822                	sd	s0,16(sp)
    8000570a:	1000                	add	s0,sp,32
  argaddr(1, &st);
    8000570c:	fe040593          	add	a1,s0,-32
    80005710:	4505                	li	a0,1
    80005712:	ffffd097          	auipc	ra,0xffffd
    80005716:	6fa080e7          	jalr	1786(ra) # 80002e0c <argaddr>
  if(argfd(0, 0, &f) < 0)
    8000571a:	fe840613          	add	a2,s0,-24
    8000571e:	4581                	li	a1,0
    80005720:	4501                	li	a0,0
    80005722:	00000097          	auipc	ra,0x0
    80005726:	c6e080e7          	jalr	-914(ra) # 80005390 <argfd>
    8000572a:	87aa                	mv	a5,a0
    return -1;
    8000572c:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    8000572e:	0007ca63          	bltz	a5,80005742 <sys_fstat+0x3e>
  return filestat(f, st);
    80005732:	fe043583          	ld	a1,-32(s0)
    80005736:	fe843503          	ld	a0,-24(s0)
    8000573a:	fffff097          	auipc	ra,0xfffff
    8000573e:	302080e7          	jalr	770(ra) # 80004a3c <filestat>
}
    80005742:	60e2                	ld	ra,24(sp)
    80005744:	6442                	ld	s0,16(sp)
    80005746:	6105                	add	sp,sp,32
    80005748:	8082                	ret

000000008000574a <sys_link>:
{
    8000574a:	7169                	add	sp,sp,-304
    8000574c:	f606                	sd	ra,296(sp)
    8000574e:	f222                	sd	s0,288(sp)
    80005750:	ee26                	sd	s1,280(sp)
    80005752:	ea4a                	sd	s2,272(sp)
    80005754:	1a00                	add	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005756:	08000613          	li	a2,128
    8000575a:	ed040593          	add	a1,s0,-304
    8000575e:	4501                	li	a0,0
    80005760:	ffffd097          	auipc	ra,0xffffd
    80005764:	6cc080e7          	jalr	1740(ra) # 80002e2c <argstr>
    return -1;
    80005768:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000576a:	10054e63          	bltz	a0,80005886 <sys_link+0x13c>
    8000576e:	08000613          	li	a2,128
    80005772:	f5040593          	add	a1,s0,-176
    80005776:	4505                	li	a0,1
    80005778:	ffffd097          	auipc	ra,0xffffd
    8000577c:	6b4080e7          	jalr	1716(ra) # 80002e2c <argstr>
    return -1;
    80005780:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005782:	10054263          	bltz	a0,80005886 <sys_link+0x13c>
  begin_op();
    80005786:	fffff097          	auipc	ra,0xfffff
    8000578a:	d2a080e7          	jalr	-726(ra) # 800044b0 <begin_op>
  if((ip = namei(old)) == 0){
    8000578e:	ed040513          	add	a0,s0,-304
    80005792:	fffff097          	auipc	ra,0xfffff
    80005796:	b1e080e7          	jalr	-1250(ra) # 800042b0 <namei>
    8000579a:	84aa                	mv	s1,a0
    8000579c:	c551                	beqz	a0,80005828 <sys_link+0xde>
  ilock(ip);
    8000579e:	ffffe097          	auipc	ra,0xffffe
    800057a2:	36c080e7          	jalr	876(ra) # 80003b0a <ilock>
  if(ip->type == T_DIR){
    800057a6:	04449703          	lh	a4,68(s1)
    800057aa:	4785                	li	a5,1
    800057ac:	08f70463          	beq	a4,a5,80005834 <sys_link+0xea>
  ip->nlink++;
    800057b0:	04a4d783          	lhu	a5,74(s1)
    800057b4:	2785                	addw	a5,a5,1
    800057b6:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800057ba:	8526                	mv	a0,s1
    800057bc:	ffffe097          	auipc	ra,0xffffe
    800057c0:	282080e7          	jalr	642(ra) # 80003a3e <iupdate>
  iunlock(ip);
    800057c4:	8526                	mv	a0,s1
    800057c6:	ffffe097          	auipc	ra,0xffffe
    800057ca:	406080e7          	jalr	1030(ra) # 80003bcc <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    800057ce:	fd040593          	add	a1,s0,-48
    800057d2:	f5040513          	add	a0,s0,-176
    800057d6:	fffff097          	auipc	ra,0xfffff
    800057da:	af8080e7          	jalr	-1288(ra) # 800042ce <nameiparent>
    800057de:	892a                	mv	s2,a0
    800057e0:	c935                	beqz	a0,80005854 <sys_link+0x10a>
  ilock(dp);
    800057e2:	ffffe097          	auipc	ra,0xffffe
    800057e6:	328080e7          	jalr	808(ra) # 80003b0a <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    800057ea:	00092703          	lw	a4,0(s2)
    800057ee:	409c                	lw	a5,0(s1)
    800057f0:	04f71d63          	bne	a4,a5,8000584a <sys_link+0x100>
    800057f4:	40d0                	lw	a2,4(s1)
    800057f6:	fd040593          	add	a1,s0,-48
    800057fa:	854a                	mv	a0,s2
    800057fc:	fffff097          	auipc	ra,0xfffff
    80005800:	a02080e7          	jalr	-1534(ra) # 800041fe <dirlink>
    80005804:	04054363          	bltz	a0,8000584a <sys_link+0x100>
  iunlockput(dp);
    80005808:	854a                	mv	a0,s2
    8000580a:	ffffe097          	auipc	ra,0xffffe
    8000580e:	562080e7          	jalr	1378(ra) # 80003d6c <iunlockput>
  iput(ip);
    80005812:	8526                	mv	a0,s1
    80005814:	ffffe097          	auipc	ra,0xffffe
    80005818:	4b0080e7          	jalr	1200(ra) # 80003cc4 <iput>
  end_op();
    8000581c:	fffff097          	auipc	ra,0xfffff
    80005820:	d0e080e7          	jalr	-754(ra) # 8000452a <end_op>
  return 0;
    80005824:	4781                	li	a5,0
    80005826:	a085                	j	80005886 <sys_link+0x13c>
    end_op();
    80005828:	fffff097          	auipc	ra,0xfffff
    8000582c:	d02080e7          	jalr	-766(ra) # 8000452a <end_op>
    return -1;
    80005830:	57fd                	li	a5,-1
    80005832:	a891                	j	80005886 <sys_link+0x13c>
    iunlockput(ip);
    80005834:	8526                	mv	a0,s1
    80005836:	ffffe097          	auipc	ra,0xffffe
    8000583a:	536080e7          	jalr	1334(ra) # 80003d6c <iunlockput>
    end_op();
    8000583e:	fffff097          	auipc	ra,0xfffff
    80005842:	cec080e7          	jalr	-788(ra) # 8000452a <end_op>
    return -1;
    80005846:	57fd                	li	a5,-1
    80005848:	a83d                	j	80005886 <sys_link+0x13c>
    iunlockput(dp);
    8000584a:	854a                	mv	a0,s2
    8000584c:	ffffe097          	auipc	ra,0xffffe
    80005850:	520080e7          	jalr	1312(ra) # 80003d6c <iunlockput>
  ilock(ip);
    80005854:	8526                	mv	a0,s1
    80005856:	ffffe097          	auipc	ra,0xffffe
    8000585a:	2b4080e7          	jalr	692(ra) # 80003b0a <ilock>
  ip->nlink--;
    8000585e:	04a4d783          	lhu	a5,74(s1)
    80005862:	37fd                	addw	a5,a5,-1
    80005864:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005868:	8526                	mv	a0,s1
    8000586a:	ffffe097          	auipc	ra,0xffffe
    8000586e:	1d4080e7          	jalr	468(ra) # 80003a3e <iupdate>
  iunlockput(ip);
    80005872:	8526                	mv	a0,s1
    80005874:	ffffe097          	auipc	ra,0xffffe
    80005878:	4f8080e7          	jalr	1272(ra) # 80003d6c <iunlockput>
  end_op();
    8000587c:	fffff097          	auipc	ra,0xfffff
    80005880:	cae080e7          	jalr	-850(ra) # 8000452a <end_op>
  return -1;
    80005884:	57fd                	li	a5,-1
}
    80005886:	853e                	mv	a0,a5
    80005888:	70b2                	ld	ra,296(sp)
    8000588a:	7412                	ld	s0,288(sp)
    8000588c:	64f2                	ld	s1,280(sp)
    8000588e:	6952                	ld	s2,272(sp)
    80005890:	6155                	add	sp,sp,304
    80005892:	8082                	ret

0000000080005894 <sys_unlink>:
{
    80005894:	7151                	add	sp,sp,-240
    80005896:	f586                	sd	ra,232(sp)
    80005898:	f1a2                	sd	s0,224(sp)
    8000589a:	eda6                	sd	s1,216(sp)
    8000589c:	e9ca                	sd	s2,208(sp)
    8000589e:	e5ce                	sd	s3,200(sp)
    800058a0:	1980                	add	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    800058a2:	08000613          	li	a2,128
    800058a6:	f3040593          	add	a1,s0,-208
    800058aa:	4501                	li	a0,0
    800058ac:	ffffd097          	auipc	ra,0xffffd
    800058b0:	580080e7          	jalr	1408(ra) # 80002e2c <argstr>
    800058b4:	18054163          	bltz	a0,80005a36 <sys_unlink+0x1a2>
  begin_op();
    800058b8:	fffff097          	auipc	ra,0xfffff
    800058bc:	bf8080e7          	jalr	-1032(ra) # 800044b0 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    800058c0:	fb040593          	add	a1,s0,-80
    800058c4:	f3040513          	add	a0,s0,-208
    800058c8:	fffff097          	auipc	ra,0xfffff
    800058cc:	a06080e7          	jalr	-1530(ra) # 800042ce <nameiparent>
    800058d0:	84aa                	mv	s1,a0
    800058d2:	c979                	beqz	a0,800059a8 <sys_unlink+0x114>
  ilock(dp);
    800058d4:	ffffe097          	auipc	ra,0xffffe
    800058d8:	236080e7          	jalr	566(ra) # 80003b0a <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    800058dc:	00003597          	auipc	a1,0x3
    800058e0:	e4458593          	add	a1,a1,-444 # 80008720 <syscalls+0x2c0>
    800058e4:	fb040513          	add	a0,s0,-80
    800058e8:	ffffe097          	auipc	ra,0xffffe
    800058ec:	6ec080e7          	jalr	1772(ra) # 80003fd4 <namecmp>
    800058f0:	14050a63          	beqz	a0,80005a44 <sys_unlink+0x1b0>
    800058f4:	00003597          	auipc	a1,0x3
    800058f8:	e3458593          	add	a1,a1,-460 # 80008728 <syscalls+0x2c8>
    800058fc:	fb040513          	add	a0,s0,-80
    80005900:	ffffe097          	auipc	ra,0xffffe
    80005904:	6d4080e7          	jalr	1748(ra) # 80003fd4 <namecmp>
    80005908:	12050e63          	beqz	a0,80005a44 <sys_unlink+0x1b0>
  if((ip = dirlookup(dp, name, &off)) == 0)
    8000590c:	f2c40613          	add	a2,s0,-212
    80005910:	fb040593          	add	a1,s0,-80
    80005914:	8526                	mv	a0,s1
    80005916:	ffffe097          	auipc	ra,0xffffe
    8000591a:	6d8080e7          	jalr	1752(ra) # 80003fee <dirlookup>
    8000591e:	892a                	mv	s2,a0
    80005920:	12050263          	beqz	a0,80005a44 <sys_unlink+0x1b0>
  ilock(ip);
    80005924:	ffffe097          	auipc	ra,0xffffe
    80005928:	1e6080e7          	jalr	486(ra) # 80003b0a <ilock>
  if(ip->nlink < 1)
    8000592c:	04a91783          	lh	a5,74(s2)
    80005930:	08f05263          	blez	a5,800059b4 <sys_unlink+0x120>
  if(ip->type == T_DIR && !isdirempty(ip)){
    80005934:	04491703          	lh	a4,68(s2)
    80005938:	4785                	li	a5,1
    8000593a:	08f70563          	beq	a4,a5,800059c4 <sys_unlink+0x130>
  memset(&de, 0, sizeof(de));
    8000593e:	4641                	li	a2,16
    80005940:	4581                	li	a1,0
    80005942:	fc040513          	add	a0,s0,-64
    80005946:	ffffb097          	auipc	ra,0xffffb
    8000594a:	388080e7          	jalr	904(ra) # 80000cce <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000594e:	4741                	li	a4,16
    80005950:	f2c42683          	lw	a3,-212(s0)
    80005954:	fc040613          	add	a2,s0,-64
    80005958:	4581                	li	a1,0
    8000595a:	8526                	mv	a0,s1
    8000595c:	ffffe097          	auipc	ra,0xffffe
    80005960:	55a080e7          	jalr	1370(ra) # 80003eb6 <writei>
    80005964:	47c1                	li	a5,16
    80005966:	0af51563          	bne	a0,a5,80005a10 <sys_unlink+0x17c>
  if(ip->type == T_DIR){
    8000596a:	04491703          	lh	a4,68(s2)
    8000596e:	4785                	li	a5,1
    80005970:	0af70863          	beq	a4,a5,80005a20 <sys_unlink+0x18c>
  iunlockput(dp);
    80005974:	8526                	mv	a0,s1
    80005976:	ffffe097          	auipc	ra,0xffffe
    8000597a:	3f6080e7          	jalr	1014(ra) # 80003d6c <iunlockput>
  ip->nlink--;
    8000597e:	04a95783          	lhu	a5,74(s2)
    80005982:	37fd                	addw	a5,a5,-1
    80005984:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80005988:	854a                	mv	a0,s2
    8000598a:	ffffe097          	auipc	ra,0xffffe
    8000598e:	0b4080e7          	jalr	180(ra) # 80003a3e <iupdate>
  iunlockput(ip);
    80005992:	854a                	mv	a0,s2
    80005994:	ffffe097          	auipc	ra,0xffffe
    80005998:	3d8080e7          	jalr	984(ra) # 80003d6c <iunlockput>
  end_op();
    8000599c:	fffff097          	auipc	ra,0xfffff
    800059a0:	b8e080e7          	jalr	-1138(ra) # 8000452a <end_op>
  return 0;
    800059a4:	4501                	li	a0,0
    800059a6:	a84d                	j	80005a58 <sys_unlink+0x1c4>
    end_op();
    800059a8:	fffff097          	auipc	ra,0xfffff
    800059ac:	b82080e7          	jalr	-1150(ra) # 8000452a <end_op>
    return -1;
    800059b0:	557d                	li	a0,-1
    800059b2:	a05d                	j	80005a58 <sys_unlink+0x1c4>
    panic("unlink: nlink < 1");
    800059b4:	00003517          	auipc	a0,0x3
    800059b8:	d7c50513          	add	a0,a0,-644 # 80008730 <syscalls+0x2d0>
    800059bc:	ffffb097          	auipc	ra,0xffffb
    800059c0:	b80080e7          	jalr	-1152(ra) # 8000053c <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    800059c4:	04c92703          	lw	a4,76(s2)
    800059c8:	02000793          	li	a5,32
    800059cc:	f6e7f9e3          	bgeu	a5,a4,8000593e <sys_unlink+0xaa>
    800059d0:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800059d4:	4741                	li	a4,16
    800059d6:	86ce                	mv	a3,s3
    800059d8:	f1840613          	add	a2,s0,-232
    800059dc:	4581                	li	a1,0
    800059de:	854a                	mv	a0,s2
    800059e0:	ffffe097          	auipc	ra,0xffffe
    800059e4:	3de080e7          	jalr	990(ra) # 80003dbe <readi>
    800059e8:	47c1                	li	a5,16
    800059ea:	00f51b63          	bne	a0,a5,80005a00 <sys_unlink+0x16c>
    if(de.inum != 0)
    800059ee:	f1845783          	lhu	a5,-232(s0)
    800059f2:	e7a1                	bnez	a5,80005a3a <sys_unlink+0x1a6>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    800059f4:	29c1                	addw	s3,s3,16
    800059f6:	04c92783          	lw	a5,76(s2)
    800059fa:	fcf9ede3          	bltu	s3,a5,800059d4 <sys_unlink+0x140>
    800059fe:	b781                	j	8000593e <sys_unlink+0xaa>
      panic("isdirempty: readi");
    80005a00:	00003517          	auipc	a0,0x3
    80005a04:	d4850513          	add	a0,a0,-696 # 80008748 <syscalls+0x2e8>
    80005a08:	ffffb097          	auipc	ra,0xffffb
    80005a0c:	b34080e7          	jalr	-1228(ra) # 8000053c <panic>
    panic("unlink: writei");
    80005a10:	00003517          	auipc	a0,0x3
    80005a14:	d5050513          	add	a0,a0,-688 # 80008760 <syscalls+0x300>
    80005a18:	ffffb097          	auipc	ra,0xffffb
    80005a1c:	b24080e7          	jalr	-1244(ra) # 8000053c <panic>
    dp->nlink--;
    80005a20:	04a4d783          	lhu	a5,74(s1)
    80005a24:	37fd                	addw	a5,a5,-1
    80005a26:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005a2a:	8526                	mv	a0,s1
    80005a2c:	ffffe097          	auipc	ra,0xffffe
    80005a30:	012080e7          	jalr	18(ra) # 80003a3e <iupdate>
    80005a34:	b781                	j	80005974 <sys_unlink+0xe0>
    return -1;
    80005a36:	557d                	li	a0,-1
    80005a38:	a005                	j	80005a58 <sys_unlink+0x1c4>
    iunlockput(ip);
    80005a3a:	854a                	mv	a0,s2
    80005a3c:	ffffe097          	auipc	ra,0xffffe
    80005a40:	330080e7          	jalr	816(ra) # 80003d6c <iunlockput>
  iunlockput(dp);
    80005a44:	8526                	mv	a0,s1
    80005a46:	ffffe097          	auipc	ra,0xffffe
    80005a4a:	326080e7          	jalr	806(ra) # 80003d6c <iunlockput>
  end_op();
    80005a4e:	fffff097          	auipc	ra,0xfffff
    80005a52:	adc080e7          	jalr	-1316(ra) # 8000452a <end_op>
  return -1;
    80005a56:	557d                	li	a0,-1
}
    80005a58:	70ae                	ld	ra,232(sp)
    80005a5a:	740e                	ld	s0,224(sp)
    80005a5c:	64ee                	ld	s1,216(sp)
    80005a5e:	694e                	ld	s2,208(sp)
    80005a60:	69ae                	ld	s3,200(sp)
    80005a62:	616d                	add	sp,sp,240
    80005a64:	8082                	ret

0000000080005a66 <sys_open>:

uint64
sys_open(void)
{
    80005a66:	7131                	add	sp,sp,-192
    80005a68:	fd06                	sd	ra,184(sp)
    80005a6a:	f922                	sd	s0,176(sp)
    80005a6c:	f526                	sd	s1,168(sp)
    80005a6e:	f14a                	sd	s2,160(sp)
    80005a70:	ed4e                	sd	s3,152(sp)
    80005a72:	0180                	add	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    80005a74:	f4c40593          	add	a1,s0,-180
    80005a78:	4505                	li	a0,1
    80005a7a:	ffffd097          	auipc	ra,0xffffd
    80005a7e:	372080e7          	jalr	882(ra) # 80002dec <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    80005a82:	08000613          	li	a2,128
    80005a86:	f5040593          	add	a1,s0,-176
    80005a8a:	4501                	li	a0,0
    80005a8c:	ffffd097          	auipc	ra,0xffffd
    80005a90:	3a0080e7          	jalr	928(ra) # 80002e2c <argstr>
    80005a94:	87aa                	mv	a5,a0
    return -1;
    80005a96:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    80005a98:	0a07c863          	bltz	a5,80005b48 <sys_open+0xe2>

  begin_op();
    80005a9c:	fffff097          	auipc	ra,0xfffff
    80005aa0:	a14080e7          	jalr	-1516(ra) # 800044b0 <begin_op>

  if(omode & O_CREATE){
    80005aa4:	f4c42783          	lw	a5,-180(s0)
    80005aa8:	2007f793          	and	a5,a5,512
    80005aac:	cbdd                	beqz	a5,80005b62 <sys_open+0xfc>
    ip = create(path, T_FILE, 0, 0);
    80005aae:	4681                	li	a3,0
    80005ab0:	4601                	li	a2,0
    80005ab2:	4589                	li	a1,2
    80005ab4:	f5040513          	add	a0,s0,-176
    80005ab8:	00000097          	auipc	ra,0x0
    80005abc:	97a080e7          	jalr	-1670(ra) # 80005432 <create>
    80005ac0:	84aa                	mv	s1,a0
    if(ip == 0){
    80005ac2:	c951                	beqz	a0,80005b56 <sys_open+0xf0>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    80005ac4:	04449703          	lh	a4,68(s1)
    80005ac8:	478d                	li	a5,3
    80005aca:	00f71763          	bne	a4,a5,80005ad8 <sys_open+0x72>
    80005ace:	0464d703          	lhu	a4,70(s1)
    80005ad2:	47a5                	li	a5,9
    80005ad4:	0ce7ec63          	bltu	a5,a4,80005bac <sys_open+0x146>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    80005ad8:	fffff097          	auipc	ra,0xfffff
    80005adc:	de0080e7          	jalr	-544(ra) # 800048b8 <filealloc>
    80005ae0:	892a                	mv	s2,a0
    80005ae2:	c56d                	beqz	a0,80005bcc <sys_open+0x166>
    80005ae4:	00000097          	auipc	ra,0x0
    80005ae8:	90c080e7          	jalr	-1780(ra) # 800053f0 <fdalloc>
    80005aec:	89aa                	mv	s3,a0
    80005aee:	0c054a63          	bltz	a0,80005bc2 <sys_open+0x15c>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80005af2:	04449703          	lh	a4,68(s1)
    80005af6:	478d                	li	a5,3
    80005af8:	0ef70563          	beq	a4,a5,80005be2 <sys_open+0x17c>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80005afc:	4789                	li	a5,2
    80005afe:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80005b02:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005b06:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80005b0a:	f4c42783          	lw	a5,-180(s0)
    80005b0e:	0017c713          	xor	a4,a5,1
    80005b12:	8b05                	and	a4,a4,1
    80005b14:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80005b18:	0037f713          	and	a4,a5,3
    80005b1c:	00e03733          	snez	a4,a4
    80005b20:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80005b24:	4007f793          	and	a5,a5,1024
    80005b28:	c791                	beqz	a5,80005b34 <sys_open+0xce>
    80005b2a:	04449703          	lh	a4,68(s1)
    80005b2e:	4789                	li	a5,2
    80005b30:	0cf70063          	beq	a4,a5,80005bf0 <sys_open+0x18a>
    itrunc(ip);
  }

  iunlock(ip);
    80005b34:	8526                	mv	a0,s1
    80005b36:	ffffe097          	auipc	ra,0xffffe
    80005b3a:	096080e7          	jalr	150(ra) # 80003bcc <iunlock>
  end_op();
    80005b3e:	fffff097          	auipc	ra,0xfffff
    80005b42:	9ec080e7          	jalr	-1556(ra) # 8000452a <end_op>

  return fd;
    80005b46:	854e                	mv	a0,s3
}
    80005b48:	70ea                	ld	ra,184(sp)
    80005b4a:	744a                	ld	s0,176(sp)
    80005b4c:	74aa                	ld	s1,168(sp)
    80005b4e:	790a                	ld	s2,160(sp)
    80005b50:	69ea                	ld	s3,152(sp)
    80005b52:	6129                	add	sp,sp,192
    80005b54:	8082                	ret
      end_op();
    80005b56:	fffff097          	auipc	ra,0xfffff
    80005b5a:	9d4080e7          	jalr	-1580(ra) # 8000452a <end_op>
      return -1;
    80005b5e:	557d                	li	a0,-1
    80005b60:	b7e5                	j	80005b48 <sys_open+0xe2>
    if((ip = namei(path)) == 0){
    80005b62:	f5040513          	add	a0,s0,-176
    80005b66:	ffffe097          	auipc	ra,0xffffe
    80005b6a:	74a080e7          	jalr	1866(ra) # 800042b0 <namei>
    80005b6e:	84aa                	mv	s1,a0
    80005b70:	c905                	beqz	a0,80005ba0 <sys_open+0x13a>
    ilock(ip);
    80005b72:	ffffe097          	auipc	ra,0xffffe
    80005b76:	f98080e7          	jalr	-104(ra) # 80003b0a <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    80005b7a:	04449703          	lh	a4,68(s1)
    80005b7e:	4785                	li	a5,1
    80005b80:	f4f712e3          	bne	a4,a5,80005ac4 <sys_open+0x5e>
    80005b84:	f4c42783          	lw	a5,-180(s0)
    80005b88:	dba1                	beqz	a5,80005ad8 <sys_open+0x72>
      iunlockput(ip);
    80005b8a:	8526                	mv	a0,s1
    80005b8c:	ffffe097          	auipc	ra,0xffffe
    80005b90:	1e0080e7          	jalr	480(ra) # 80003d6c <iunlockput>
      end_op();
    80005b94:	fffff097          	auipc	ra,0xfffff
    80005b98:	996080e7          	jalr	-1642(ra) # 8000452a <end_op>
      return -1;
    80005b9c:	557d                	li	a0,-1
    80005b9e:	b76d                	j	80005b48 <sys_open+0xe2>
      end_op();
    80005ba0:	fffff097          	auipc	ra,0xfffff
    80005ba4:	98a080e7          	jalr	-1654(ra) # 8000452a <end_op>
      return -1;
    80005ba8:	557d                	li	a0,-1
    80005baa:	bf79                	j	80005b48 <sys_open+0xe2>
    iunlockput(ip);
    80005bac:	8526                	mv	a0,s1
    80005bae:	ffffe097          	auipc	ra,0xffffe
    80005bb2:	1be080e7          	jalr	446(ra) # 80003d6c <iunlockput>
    end_op();
    80005bb6:	fffff097          	auipc	ra,0xfffff
    80005bba:	974080e7          	jalr	-1676(ra) # 8000452a <end_op>
    return -1;
    80005bbe:	557d                	li	a0,-1
    80005bc0:	b761                	j	80005b48 <sys_open+0xe2>
      fileclose(f);
    80005bc2:	854a                	mv	a0,s2
    80005bc4:	fffff097          	auipc	ra,0xfffff
    80005bc8:	db0080e7          	jalr	-592(ra) # 80004974 <fileclose>
    iunlockput(ip);
    80005bcc:	8526                	mv	a0,s1
    80005bce:	ffffe097          	auipc	ra,0xffffe
    80005bd2:	19e080e7          	jalr	414(ra) # 80003d6c <iunlockput>
    end_op();
    80005bd6:	fffff097          	auipc	ra,0xfffff
    80005bda:	954080e7          	jalr	-1708(ra) # 8000452a <end_op>
    return -1;
    80005bde:	557d                	li	a0,-1
    80005be0:	b7a5                	j	80005b48 <sys_open+0xe2>
    f->type = FD_DEVICE;
    80005be2:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    80005be6:	04649783          	lh	a5,70(s1)
    80005bea:	02f91223          	sh	a5,36(s2)
    80005bee:	bf21                	j	80005b06 <sys_open+0xa0>
    itrunc(ip);
    80005bf0:	8526                	mv	a0,s1
    80005bf2:	ffffe097          	auipc	ra,0xffffe
    80005bf6:	026080e7          	jalr	38(ra) # 80003c18 <itrunc>
    80005bfa:	bf2d                	j	80005b34 <sys_open+0xce>

0000000080005bfc <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005bfc:	7175                	add	sp,sp,-144
    80005bfe:	e506                	sd	ra,136(sp)
    80005c00:	e122                	sd	s0,128(sp)
    80005c02:	0900                	add	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80005c04:	fffff097          	auipc	ra,0xfffff
    80005c08:	8ac080e7          	jalr	-1876(ra) # 800044b0 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    80005c0c:	08000613          	li	a2,128
    80005c10:	f7040593          	add	a1,s0,-144
    80005c14:	4501                	li	a0,0
    80005c16:	ffffd097          	auipc	ra,0xffffd
    80005c1a:	216080e7          	jalr	534(ra) # 80002e2c <argstr>
    80005c1e:	02054963          	bltz	a0,80005c50 <sys_mkdir+0x54>
    80005c22:	4681                	li	a3,0
    80005c24:	4601                	li	a2,0
    80005c26:	4585                	li	a1,1
    80005c28:	f7040513          	add	a0,s0,-144
    80005c2c:	00000097          	auipc	ra,0x0
    80005c30:	806080e7          	jalr	-2042(ra) # 80005432 <create>
    80005c34:	cd11                	beqz	a0,80005c50 <sys_mkdir+0x54>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005c36:	ffffe097          	auipc	ra,0xffffe
    80005c3a:	136080e7          	jalr	310(ra) # 80003d6c <iunlockput>
  end_op();
    80005c3e:	fffff097          	auipc	ra,0xfffff
    80005c42:	8ec080e7          	jalr	-1812(ra) # 8000452a <end_op>
  return 0;
    80005c46:	4501                	li	a0,0
}
    80005c48:	60aa                	ld	ra,136(sp)
    80005c4a:	640a                	ld	s0,128(sp)
    80005c4c:	6149                	add	sp,sp,144
    80005c4e:	8082                	ret
    end_op();
    80005c50:	fffff097          	auipc	ra,0xfffff
    80005c54:	8da080e7          	jalr	-1830(ra) # 8000452a <end_op>
    return -1;
    80005c58:	557d                	li	a0,-1
    80005c5a:	b7fd                	j	80005c48 <sys_mkdir+0x4c>

0000000080005c5c <sys_mknod>:

uint64
sys_mknod(void)
{
    80005c5c:	7135                	add	sp,sp,-160
    80005c5e:	ed06                	sd	ra,152(sp)
    80005c60:	e922                	sd	s0,144(sp)
    80005c62:	1100                	add	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005c64:	fffff097          	auipc	ra,0xfffff
    80005c68:	84c080e7          	jalr	-1972(ra) # 800044b0 <begin_op>
  argint(1, &major);
    80005c6c:	f6c40593          	add	a1,s0,-148
    80005c70:	4505                	li	a0,1
    80005c72:	ffffd097          	auipc	ra,0xffffd
    80005c76:	17a080e7          	jalr	378(ra) # 80002dec <argint>
  argint(2, &minor);
    80005c7a:	f6840593          	add	a1,s0,-152
    80005c7e:	4509                	li	a0,2
    80005c80:	ffffd097          	auipc	ra,0xffffd
    80005c84:	16c080e7          	jalr	364(ra) # 80002dec <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80005c88:	08000613          	li	a2,128
    80005c8c:	f7040593          	add	a1,s0,-144
    80005c90:	4501                	li	a0,0
    80005c92:	ffffd097          	auipc	ra,0xffffd
    80005c96:	19a080e7          	jalr	410(ra) # 80002e2c <argstr>
    80005c9a:	02054b63          	bltz	a0,80005cd0 <sys_mknod+0x74>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    80005c9e:	f6841683          	lh	a3,-152(s0)
    80005ca2:	f6c41603          	lh	a2,-148(s0)
    80005ca6:	458d                	li	a1,3
    80005ca8:	f7040513          	add	a0,s0,-144
    80005cac:	fffff097          	auipc	ra,0xfffff
    80005cb0:	786080e7          	jalr	1926(ra) # 80005432 <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80005cb4:	cd11                	beqz	a0,80005cd0 <sys_mknod+0x74>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005cb6:	ffffe097          	auipc	ra,0xffffe
    80005cba:	0b6080e7          	jalr	182(ra) # 80003d6c <iunlockput>
  end_op();
    80005cbe:	fffff097          	auipc	ra,0xfffff
    80005cc2:	86c080e7          	jalr	-1940(ra) # 8000452a <end_op>
  return 0;
    80005cc6:	4501                	li	a0,0
}
    80005cc8:	60ea                	ld	ra,152(sp)
    80005cca:	644a                	ld	s0,144(sp)
    80005ccc:	610d                	add	sp,sp,160
    80005cce:	8082                	ret
    end_op();
    80005cd0:	fffff097          	auipc	ra,0xfffff
    80005cd4:	85a080e7          	jalr	-1958(ra) # 8000452a <end_op>
    return -1;
    80005cd8:	557d                	li	a0,-1
    80005cda:	b7fd                	j	80005cc8 <sys_mknod+0x6c>

0000000080005cdc <sys_chdir>:

uint64
sys_chdir(void)
{
    80005cdc:	7135                	add	sp,sp,-160
    80005cde:	ed06                	sd	ra,152(sp)
    80005ce0:	e922                	sd	s0,144(sp)
    80005ce2:	e526                	sd	s1,136(sp)
    80005ce4:	e14a                	sd	s2,128(sp)
    80005ce6:	1100                	add	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80005ce8:	ffffc097          	auipc	ra,0xffffc
    80005cec:	cc6080e7          	jalr	-826(ra) # 800019ae <myproc>
    80005cf0:	892a                	mv	s2,a0
  
  begin_op();
    80005cf2:	ffffe097          	auipc	ra,0xffffe
    80005cf6:	7be080e7          	jalr	1982(ra) # 800044b0 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    80005cfa:	08000613          	li	a2,128
    80005cfe:	f6040593          	add	a1,s0,-160
    80005d02:	4501                	li	a0,0
    80005d04:	ffffd097          	auipc	ra,0xffffd
    80005d08:	128080e7          	jalr	296(ra) # 80002e2c <argstr>
    80005d0c:	04054b63          	bltz	a0,80005d62 <sys_chdir+0x86>
    80005d10:	f6040513          	add	a0,s0,-160
    80005d14:	ffffe097          	auipc	ra,0xffffe
    80005d18:	59c080e7          	jalr	1436(ra) # 800042b0 <namei>
    80005d1c:	84aa                	mv	s1,a0
    80005d1e:	c131                	beqz	a0,80005d62 <sys_chdir+0x86>
    end_op();
    return -1;
  }
  ilock(ip);
    80005d20:	ffffe097          	auipc	ra,0xffffe
    80005d24:	dea080e7          	jalr	-534(ra) # 80003b0a <ilock>
  if(ip->type != T_DIR){
    80005d28:	04449703          	lh	a4,68(s1)
    80005d2c:	4785                	li	a5,1
    80005d2e:	04f71063          	bne	a4,a5,80005d6e <sys_chdir+0x92>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005d32:	8526                	mv	a0,s1
    80005d34:	ffffe097          	auipc	ra,0xffffe
    80005d38:	e98080e7          	jalr	-360(ra) # 80003bcc <iunlock>
  iput(p->cwd);
    80005d3c:	15093503          	ld	a0,336(s2)
    80005d40:	ffffe097          	auipc	ra,0xffffe
    80005d44:	f84080e7          	jalr	-124(ra) # 80003cc4 <iput>
  end_op();
    80005d48:	ffffe097          	auipc	ra,0xffffe
    80005d4c:	7e2080e7          	jalr	2018(ra) # 8000452a <end_op>
  p->cwd = ip;
    80005d50:	14993823          	sd	s1,336(s2)
  return 0;
    80005d54:	4501                	li	a0,0
}
    80005d56:	60ea                	ld	ra,152(sp)
    80005d58:	644a                	ld	s0,144(sp)
    80005d5a:	64aa                	ld	s1,136(sp)
    80005d5c:	690a                	ld	s2,128(sp)
    80005d5e:	610d                	add	sp,sp,160
    80005d60:	8082                	ret
    end_op();
    80005d62:	ffffe097          	auipc	ra,0xffffe
    80005d66:	7c8080e7          	jalr	1992(ra) # 8000452a <end_op>
    return -1;
    80005d6a:	557d                	li	a0,-1
    80005d6c:	b7ed                	j	80005d56 <sys_chdir+0x7a>
    iunlockput(ip);
    80005d6e:	8526                	mv	a0,s1
    80005d70:	ffffe097          	auipc	ra,0xffffe
    80005d74:	ffc080e7          	jalr	-4(ra) # 80003d6c <iunlockput>
    end_op();
    80005d78:	ffffe097          	auipc	ra,0xffffe
    80005d7c:	7b2080e7          	jalr	1970(ra) # 8000452a <end_op>
    return -1;
    80005d80:	557d                	li	a0,-1
    80005d82:	bfd1                	j	80005d56 <sys_chdir+0x7a>

0000000080005d84 <sys_exec>:

uint64
sys_exec(void)
{
    80005d84:	7121                	add	sp,sp,-448
    80005d86:	ff06                	sd	ra,440(sp)
    80005d88:	fb22                	sd	s0,432(sp)
    80005d8a:	f726                	sd	s1,424(sp)
    80005d8c:	f34a                	sd	s2,416(sp)
    80005d8e:	ef4e                	sd	s3,408(sp)
    80005d90:	eb52                	sd	s4,400(sp)
    80005d92:	0380                	add	s0,sp,448
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005d94:	e4840593          	add	a1,s0,-440
    80005d98:	4505                	li	a0,1
    80005d9a:	ffffd097          	auipc	ra,0xffffd
    80005d9e:	072080e7          	jalr	114(ra) # 80002e0c <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    80005da2:	08000613          	li	a2,128
    80005da6:	f5040593          	add	a1,s0,-176
    80005daa:	4501                	li	a0,0
    80005dac:	ffffd097          	auipc	ra,0xffffd
    80005db0:	080080e7          	jalr	128(ra) # 80002e2c <argstr>
    80005db4:	87aa                	mv	a5,a0
    return -1;
    80005db6:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    80005db8:	0c07c263          	bltz	a5,80005e7c <sys_exec+0xf8>
  }
  memset(argv, 0, sizeof(argv));
    80005dbc:	10000613          	li	a2,256
    80005dc0:	4581                	li	a1,0
    80005dc2:	e5040513          	add	a0,s0,-432
    80005dc6:	ffffb097          	auipc	ra,0xffffb
    80005dca:	f08080e7          	jalr	-248(ra) # 80000cce <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    80005dce:	e5040493          	add	s1,s0,-432
  memset(argv, 0, sizeof(argv));
    80005dd2:	89a6                	mv	s3,s1
    80005dd4:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    80005dd6:	02000a13          	li	s4,32
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80005dda:	00391513          	sll	a0,s2,0x3
    80005dde:	e4040593          	add	a1,s0,-448
    80005de2:	e4843783          	ld	a5,-440(s0)
    80005de6:	953e                	add	a0,a0,a5
    80005de8:	ffffd097          	auipc	ra,0xffffd
    80005dec:	f66080e7          	jalr	-154(ra) # 80002d4e <fetchaddr>
    80005df0:	02054a63          	bltz	a0,80005e24 <sys_exec+0xa0>
      goto bad;
    }
    if(uarg == 0){
    80005df4:	e4043783          	ld	a5,-448(s0)
    80005df8:	c3b9                	beqz	a5,80005e3e <sys_exec+0xba>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    80005dfa:	ffffb097          	auipc	ra,0xffffb
    80005dfe:	ce8080e7          	jalr	-792(ra) # 80000ae2 <kalloc>
    80005e02:	85aa                	mv	a1,a0
    80005e04:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    80005e08:	cd11                	beqz	a0,80005e24 <sys_exec+0xa0>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005e0a:	6605                	lui	a2,0x1
    80005e0c:	e4043503          	ld	a0,-448(s0)
    80005e10:	ffffd097          	auipc	ra,0xffffd
    80005e14:	f90080e7          	jalr	-112(ra) # 80002da0 <fetchstr>
    80005e18:	00054663          	bltz	a0,80005e24 <sys_exec+0xa0>
    if(i >= NELEM(argv)){
    80005e1c:	0905                	add	s2,s2,1
    80005e1e:	09a1                	add	s3,s3,8
    80005e20:	fb491de3          	bne	s2,s4,80005dda <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005e24:	f5040913          	add	s2,s0,-176
    80005e28:	6088                	ld	a0,0(s1)
    80005e2a:	c921                	beqz	a0,80005e7a <sys_exec+0xf6>
    kfree(argv[i]);
    80005e2c:	ffffb097          	auipc	ra,0xffffb
    80005e30:	bb8080e7          	jalr	-1096(ra) # 800009e4 <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005e34:	04a1                	add	s1,s1,8
    80005e36:	ff2499e3          	bne	s1,s2,80005e28 <sys_exec+0xa4>
  return -1;
    80005e3a:	557d                	li	a0,-1
    80005e3c:	a081                	j	80005e7c <sys_exec+0xf8>
      argv[i] = 0;
    80005e3e:	0009079b          	sext.w	a5,s2
    80005e42:	078e                	sll	a5,a5,0x3
    80005e44:	fd078793          	add	a5,a5,-48
    80005e48:	97a2                	add	a5,a5,s0
    80005e4a:	e807b023          	sd	zero,-384(a5)
  int ret = exec(path, argv);
    80005e4e:	e5040593          	add	a1,s0,-432
    80005e52:	f5040513          	add	a0,s0,-176
    80005e56:	fffff097          	auipc	ra,0xfffff
    80005e5a:	194080e7          	jalr	404(ra) # 80004fea <exec>
    80005e5e:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005e60:	f5040993          	add	s3,s0,-176
    80005e64:	6088                	ld	a0,0(s1)
    80005e66:	c901                	beqz	a0,80005e76 <sys_exec+0xf2>
    kfree(argv[i]);
    80005e68:	ffffb097          	auipc	ra,0xffffb
    80005e6c:	b7c080e7          	jalr	-1156(ra) # 800009e4 <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005e70:	04a1                	add	s1,s1,8
    80005e72:	ff3499e3          	bne	s1,s3,80005e64 <sys_exec+0xe0>
  return ret;
    80005e76:	854a                	mv	a0,s2
    80005e78:	a011                	j	80005e7c <sys_exec+0xf8>
  return -1;
    80005e7a:	557d                	li	a0,-1
}
    80005e7c:	70fa                	ld	ra,440(sp)
    80005e7e:	745a                	ld	s0,432(sp)
    80005e80:	74ba                	ld	s1,424(sp)
    80005e82:	791a                	ld	s2,416(sp)
    80005e84:	69fa                	ld	s3,408(sp)
    80005e86:	6a5a                	ld	s4,400(sp)
    80005e88:	6139                	add	sp,sp,448
    80005e8a:	8082                	ret

0000000080005e8c <sys_pipe>:

uint64
sys_pipe(void)
{
    80005e8c:	7139                	add	sp,sp,-64
    80005e8e:	fc06                	sd	ra,56(sp)
    80005e90:	f822                	sd	s0,48(sp)
    80005e92:	f426                	sd	s1,40(sp)
    80005e94:	0080                	add	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005e96:	ffffc097          	auipc	ra,0xffffc
    80005e9a:	b18080e7          	jalr	-1256(ra) # 800019ae <myproc>
    80005e9e:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005ea0:	fd840593          	add	a1,s0,-40
    80005ea4:	4501                	li	a0,0
    80005ea6:	ffffd097          	auipc	ra,0xffffd
    80005eaa:	f66080e7          	jalr	-154(ra) # 80002e0c <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    80005eae:	fc840593          	add	a1,s0,-56
    80005eb2:	fd040513          	add	a0,s0,-48
    80005eb6:	fffff097          	auipc	ra,0xfffff
    80005eba:	dea080e7          	jalr	-534(ra) # 80004ca0 <pipealloc>
    return -1;
    80005ebe:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    80005ec0:	0c054463          	bltz	a0,80005f88 <sys_pipe+0xfc>
  fd0 = -1;
    80005ec4:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    80005ec8:	fd043503          	ld	a0,-48(s0)
    80005ecc:	fffff097          	auipc	ra,0xfffff
    80005ed0:	524080e7          	jalr	1316(ra) # 800053f0 <fdalloc>
    80005ed4:	fca42223          	sw	a0,-60(s0)
    80005ed8:	08054b63          	bltz	a0,80005f6e <sys_pipe+0xe2>
    80005edc:	fc843503          	ld	a0,-56(s0)
    80005ee0:	fffff097          	auipc	ra,0xfffff
    80005ee4:	510080e7          	jalr	1296(ra) # 800053f0 <fdalloc>
    80005ee8:	fca42023          	sw	a0,-64(s0)
    80005eec:	06054863          	bltz	a0,80005f5c <sys_pipe+0xd0>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005ef0:	4691                	li	a3,4
    80005ef2:	fc440613          	add	a2,s0,-60
    80005ef6:	fd843583          	ld	a1,-40(s0)
    80005efa:	68a8                	ld	a0,80(s1)
    80005efc:	ffffb097          	auipc	ra,0xffffb
    80005f00:	772080e7          	jalr	1906(ra) # 8000166e <copyout>
    80005f04:	02054063          	bltz	a0,80005f24 <sys_pipe+0x98>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    80005f08:	4691                	li	a3,4
    80005f0a:	fc040613          	add	a2,s0,-64
    80005f0e:	fd843583          	ld	a1,-40(s0)
    80005f12:	0591                	add	a1,a1,4
    80005f14:	68a8                	ld	a0,80(s1)
    80005f16:	ffffb097          	auipc	ra,0xffffb
    80005f1a:	758080e7          	jalr	1880(ra) # 8000166e <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005f1e:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005f20:	06055463          	bgez	a0,80005f88 <sys_pipe+0xfc>
    p->ofile[fd0] = 0;
    80005f24:	fc442783          	lw	a5,-60(s0)
    80005f28:	07e9                	add	a5,a5,26
    80005f2a:	078e                	sll	a5,a5,0x3
    80005f2c:	97a6                	add	a5,a5,s1
    80005f2e:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005f32:	fc042783          	lw	a5,-64(s0)
    80005f36:	07e9                	add	a5,a5,26
    80005f38:	078e                	sll	a5,a5,0x3
    80005f3a:	94be                	add	s1,s1,a5
    80005f3c:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    80005f40:	fd043503          	ld	a0,-48(s0)
    80005f44:	fffff097          	auipc	ra,0xfffff
    80005f48:	a30080e7          	jalr	-1488(ra) # 80004974 <fileclose>
    fileclose(wf);
    80005f4c:	fc843503          	ld	a0,-56(s0)
    80005f50:	fffff097          	auipc	ra,0xfffff
    80005f54:	a24080e7          	jalr	-1500(ra) # 80004974 <fileclose>
    return -1;
    80005f58:	57fd                	li	a5,-1
    80005f5a:	a03d                	j	80005f88 <sys_pipe+0xfc>
    if(fd0 >= 0)
    80005f5c:	fc442783          	lw	a5,-60(s0)
    80005f60:	0007c763          	bltz	a5,80005f6e <sys_pipe+0xe2>
      p->ofile[fd0] = 0;
    80005f64:	07e9                	add	a5,a5,26
    80005f66:	078e                	sll	a5,a5,0x3
    80005f68:	97a6                	add	a5,a5,s1
    80005f6a:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005f6e:	fd043503          	ld	a0,-48(s0)
    80005f72:	fffff097          	auipc	ra,0xfffff
    80005f76:	a02080e7          	jalr	-1534(ra) # 80004974 <fileclose>
    fileclose(wf);
    80005f7a:	fc843503          	ld	a0,-56(s0)
    80005f7e:	fffff097          	auipc	ra,0xfffff
    80005f82:	9f6080e7          	jalr	-1546(ra) # 80004974 <fileclose>
    return -1;
    80005f86:	57fd                	li	a5,-1
}
    80005f88:	853e                	mv	a0,a5
    80005f8a:	70e2                	ld	ra,56(sp)
    80005f8c:	7442                	ld	s0,48(sp)
    80005f8e:	74a2                	ld	s1,40(sp)
    80005f90:	6121                	add	sp,sp,64
    80005f92:	8082                	ret
	...

0000000080005fa0 <kernelvec>:
    80005fa0:	7111                	add	sp,sp,-256
    80005fa2:	e006                	sd	ra,0(sp)
    80005fa4:	e40a                	sd	sp,8(sp)
    80005fa6:	e80e                	sd	gp,16(sp)
    80005fa8:	ec12                	sd	tp,24(sp)
    80005faa:	f016                	sd	t0,32(sp)
    80005fac:	f41a                	sd	t1,40(sp)
    80005fae:	f81e                	sd	t2,48(sp)
    80005fb0:	fc22                	sd	s0,56(sp)
    80005fb2:	e0a6                	sd	s1,64(sp)
    80005fb4:	e4aa                	sd	a0,72(sp)
    80005fb6:	e8ae                	sd	a1,80(sp)
    80005fb8:	ecb2                	sd	a2,88(sp)
    80005fba:	f0b6                	sd	a3,96(sp)
    80005fbc:	f4ba                	sd	a4,104(sp)
    80005fbe:	f8be                	sd	a5,112(sp)
    80005fc0:	fcc2                	sd	a6,120(sp)
    80005fc2:	e146                	sd	a7,128(sp)
    80005fc4:	e54a                	sd	s2,136(sp)
    80005fc6:	e94e                	sd	s3,144(sp)
    80005fc8:	ed52                	sd	s4,152(sp)
    80005fca:	f156                	sd	s5,160(sp)
    80005fcc:	f55a                	sd	s6,168(sp)
    80005fce:	f95e                	sd	s7,176(sp)
    80005fd0:	fd62                	sd	s8,184(sp)
    80005fd2:	e1e6                	sd	s9,192(sp)
    80005fd4:	e5ea                	sd	s10,200(sp)
    80005fd6:	e9ee                	sd	s11,208(sp)
    80005fd8:	edf2                	sd	t3,216(sp)
    80005fda:	f1f6                	sd	t4,224(sp)
    80005fdc:	f5fa                	sd	t5,232(sp)
    80005fde:	f9fe                	sd	t6,240(sp)
    80005fe0:	c3bfc0ef          	jal	80002c1a <kerneltrap>
    80005fe4:	6082                	ld	ra,0(sp)
    80005fe6:	6122                	ld	sp,8(sp)
    80005fe8:	61c2                	ld	gp,16(sp)
    80005fea:	7282                	ld	t0,32(sp)
    80005fec:	7322                	ld	t1,40(sp)
    80005fee:	73c2                	ld	t2,48(sp)
    80005ff0:	7462                	ld	s0,56(sp)
    80005ff2:	6486                	ld	s1,64(sp)
    80005ff4:	6526                	ld	a0,72(sp)
    80005ff6:	65c6                	ld	a1,80(sp)
    80005ff8:	6666                	ld	a2,88(sp)
    80005ffa:	7686                	ld	a3,96(sp)
    80005ffc:	7726                	ld	a4,104(sp)
    80005ffe:	77c6                	ld	a5,112(sp)
    80006000:	7866                	ld	a6,120(sp)
    80006002:	688a                	ld	a7,128(sp)
    80006004:	692a                	ld	s2,136(sp)
    80006006:	69ca                	ld	s3,144(sp)
    80006008:	6a6a                	ld	s4,152(sp)
    8000600a:	7a8a                	ld	s5,160(sp)
    8000600c:	7b2a                	ld	s6,168(sp)
    8000600e:	7bca                	ld	s7,176(sp)
    80006010:	7c6a                	ld	s8,184(sp)
    80006012:	6c8e                	ld	s9,192(sp)
    80006014:	6d2e                	ld	s10,200(sp)
    80006016:	6dce                	ld	s11,208(sp)
    80006018:	6e6e                	ld	t3,216(sp)
    8000601a:	7e8e                	ld	t4,224(sp)
    8000601c:	7f2e                	ld	t5,232(sp)
    8000601e:	7fce                	ld	t6,240(sp)
    80006020:	6111                	add	sp,sp,256
    80006022:	10200073          	sret
    80006026:	00000013          	nop
    8000602a:	00000013          	nop
    8000602e:	0001                	nop

0000000080006030 <timervec>:
    80006030:	34051573          	csrrw	a0,mscratch,a0
    80006034:	e10c                	sd	a1,0(a0)
    80006036:	e510                	sd	a2,8(a0)
    80006038:	e914                	sd	a3,16(a0)
    8000603a:	6d0c                	ld	a1,24(a0)
    8000603c:	7110                	ld	a2,32(a0)
    8000603e:	6194                	ld	a3,0(a1)
    80006040:	96b2                	add	a3,a3,a2
    80006042:	e194                	sd	a3,0(a1)
    80006044:	4589                	li	a1,2
    80006046:	14459073          	csrw	sip,a1
    8000604a:	6914                	ld	a3,16(a0)
    8000604c:	6510                	ld	a2,8(a0)
    8000604e:	610c                	ld	a1,0(a0)
    80006050:	34051573          	csrrw	a0,mscratch,a0
    80006054:	30200073          	mret
	...

000000008000605a <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    8000605a:	1141                	add	sp,sp,-16
    8000605c:	e422                	sd	s0,8(sp)
    8000605e:	0800                	add	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    80006060:	0c0007b7          	lui	a5,0xc000
    80006064:	4705                	li	a4,1
    80006066:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    80006068:	c3d8                	sw	a4,4(a5)
}
    8000606a:	6422                	ld	s0,8(sp)
    8000606c:	0141                	add	sp,sp,16
    8000606e:	8082                	ret

0000000080006070 <plicinithart>:

void
plicinithart(void)
{
    80006070:	1141                	add	sp,sp,-16
    80006072:	e406                	sd	ra,8(sp)
    80006074:	e022                	sd	s0,0(sp)
    80006076:	0800                	add	s0,sp,16
  int hart = cpuid();
    80006078:	ffffc097          	auipc	ra,0xffffc
    8000607c:	90a080e7          	jalr	-1782(ra) # 80001982 <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80006080:	0085171b          	sllw	a4,a0,0x8
    80006084:	0c0027b7          	lui	a5,0xc002
    80006088:	97ba                	add	a5,a5,a4
    8000608a:	40200713          	li	a4,1026
    8000608e:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    80006092:	00d5151b          	sllw	a0,a0,0xd
    80006096:	0c2017b7          	lui	a5,0xc201
    8000609a:	97aa                	add	a5,a5,a0
    8000609c:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    800060a0:	60a2                	ld	ra,8(sp)
    800060a2:	6402                	ld	s0,0(sp)
    800060a4:	0141                	add	sp,sp,16
    800060a6:	8082                	ret

00000000800060a8 <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    800060a8:	1141                	add	sp,sp,-16
    800060aa:	e406                	sd	ra,8(sp)
    800060ac:	e022                	sd	s0,0(sp)
    800060ae:	0800                	add	s0,sp,16
  int hart = cpuid();
    800060b0:	ffffc097          	auipc	ra,0xffffc
    800060b4:	8d2080e7          	jalr	-1838(ra) # 80001982 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    800060b8:	00d5151b          	sllw	a0,a0,0xd
    800060bc:	0c2017b7          	lui	a5,0xc201
    800060c0:	97aa                	add	a5,a5,a0
  return irq;
}
    800060c2:	43c8                	lw	a0,4(a5)
    800060c4:	60a2                	ld	ra,8(sp)
    800060c6:	6402                	ld	s0,0(sp)
    800060c8:	0141                	add	sp,sp,16
    800060ca:	8082                	ret

00000000800060cc <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    800060cc:	1101                	add	sp,sp,-32
    800060ce:	ec06                	sd	ra,24(sp)
    800060d0:	e822                	sd	s0,16(sp)
    800060d2:	e426                	sd	s1,8(sp)
    800060d4:	1000                	add	s0,sp,32
    800060d6:	84aa                	mv	s1,a0
  int hart = cpuid();
    800060d8:	ffffc097          	auipc	ra,0xffffc
    800060dc:	8aa080e7          	jalr	-1878(ra) # 80001982 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    800060e0:	00d5151b          	sllw	a0,a0,0xd
    800060e4:	0c2017b7          	lui	a5,0xc201
    800060e8:	97aa                	add	a5,a5,a0
    800060ea:	c3c4                	sw	s1,4(a5)
}
    800060ec:	60e2                	ld	ra,24(sp)
    800060ee:	6442                	ld	s0,16(sp)
    800060f0:	64a2                	ld	s1,8(sp)
    800060f2:	6105                	add	sp,sp,32
    800060f4:	8082                	ret

00000000800060f6 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    800060f6:	1141                	add	sp,sp,-16
    800060f8:	e406                	sd	ra,8(sp)
    800060fa:	e022                	sd	s0,0(sp)
    800060fc:	0800                	add	s0,sp,16
  if(i >= NUM)
    800060fe:	479d                	li	a5,7
    80006100:	04a7cc63          	blt	a5,a0,80006158 <free_desc+0x62>
    panic("free_desc 1");
  if(disk.free[i])
    80006104:	0001d797          	auipc	a5,0x1d
    80006108:	d4c78793          	add	a5,a5,-692 # 80022e50 <disk>
    8000610c:	97aa                	add	a5,a5,a0
    8000610e:	0187c783          	lbu	a5,24(a5)
    80006112:	ebb9                	bnez	a5,80006168 <free_desc+0x72>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80006114:	00451693          	sll	a3,a0,0x4
    80006118:	0001d797          	auipc	a5,0x1d
    8000611c:	d3878793          	add	a5,a5,-712 # 80022e50 <disk>
    80006120:	6398                	ld	a4,0(a5)
    80006122:	9736                	add	a4,a4,a3
    80006124:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    80006128:	6398                	ld	a4,0(a5)
    8000612a:	9736                	add	a4,a4,a3
    8000612c:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80006130:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80006134:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80006138:	97aa                	add	a5,a5,a0
    8000613a:	4705                	li	a4,1
    8000613c:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80006140:	0001d517          	auipc	a0,0x1d
    80006144:	d2850513          	add	a0,a0,-728 # 80022e68 <disk+0x18>
    80006148:	ffffc097          	auipc	ra,0xffffc
    8000614c:	fe6080e7          	jalr	-26(ra) # 8000212e <wakeup>
}
    80006150:	60a2                	ld	ra,8(sp)
    80006152:	6402                	ld	s0,0(sp)
    80006154:	0141                	add	sp,sp,16
    80006156:	8082                	ret
    panic("free_desc 1");
    80006158:	00002517          	auipc	a0,0x2
    8000615c:	61850513          	add	a0,a0,1560 # 80008770 <syscalls+0x310>
    80006160:	ffffa097          	auipc	ra,0xffffa
    80006164:	3dc080e7          	jalr	988(ra) # 8000053c <panic>
    panic("free_desc 2");
    80006168:	00002517          	auipc	a0,0x2
    8000616c:	61850513          	add	a0,a0,1560 # 80008780 <syscalls+0x320>
    80006170:	ffffa097          	auipc	ra,0xffffa
    80006174:	3cc080e7          	jalr	972(ra) # 8000053c <panic>

0000000080006178 <virtio_disk_init>:
{
    80006178:	1101                	add	sp,sp,-32
    8000617a:	ec06                	sd	ra,24(sp)
    8000617c:	e822                	sd	s0,16(sp)
    8000617e:	e426                	sd	s1,8(sp)
    80006180:	e04a                	sd	s2,0(sp)
    80006182:	1000                	add	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80006184:	00002597          	auipc	a1,0x2
    80006188:	60c58593          	add	a1,a1,1548 # 80008790 <syscalls+0x330>
    8000618c:	0001d517          	auipc	a0,0x1d
    80006190:	dec50513          	add	a0,a0,-532 # 80022f78 <disk+0x128>
    80006194:	ffffb097          	auipc	ra,0xffffb
    80006198:	9ae080e7          	jalr	-1618(ra) # 80000b42 <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    8000619c:	100017b7          	lui	a5,0x10001
    800061a0:	4398                	lw	a4,0(a5)
    800061a2:	2701                	sext.w	a4,a4
    800061a4:	747277b7          	lui	a5,0x74727
    800061a8:	97678793          	add	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    800061ac:	14f71b63          	bne	a4,a5,80006302 <virtio_disk_init+0x18a>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    800061b0:	100017b7          	lui	a5,0x10001
    800061b4:	43dc                	lw	a5,4(a5)
    800061b6:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800061b8:	4709                	li	a4,2
    800061ba:	14e79463          	bne	a5,a4,80006302 <virtio_disk_init+0x18a>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800061be:	100017b7          	lui	a5,0x10001
    800061c2:	479c                	lw	a5,8(a5)
    800061c4:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    800061c6:	12e79e63          	bne	a5,a4,80006302 <virtio_disk_init+0x18a>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    800061ca:	100017b7          	lui	a5,0x10001
    800061ce:	47d8                	lw	a4,12(a5)
    800061d0:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800061d2:	554d47b7          	lui	a5,0x554d4
    800061d6:	55178793          	add	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    800061da:	12f71463          	bne	a4,a5,80006302 <virtio_disk_init+0x18a>
  *R(VIRTIO_MMIO_STATUS) = status;
    800061de:	100017b7          	lui	a5,0x10001
    800061e2:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    800061e6:	4705                	li	a4,1
    800061e8:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800061ea:	470d                	li	a4,3
    800061ec:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    800061ee:	4b98                	lw	a4,16(a5)
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    800061f0:	c7ffe6b7          	lui	a3,0xc7ffe
    800061f4:	75f68693          	add	a3,a3,1887 # ffffffffc7ffe75f <end+0xffffffff47fdb7cf>
    800061f8:	8f75                	and	a4,a4,a3
    800061fa:	d398                	sw	a4,32(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800061fc:	472d                	li	a4,11
    800061fe:	dbb8                	sw	a4,112(a5)
  status = *R(VIRTIO_MMIO_STATUS);
    80006200:	5bbc                	lw	a5,112(a5)
    80006202:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80006206:	8ba1                	and	a5,a5,8
    80006208:	10078563          	beqz	a5,80006312 <virtio_disk_init+0x19a>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    8000620c:	100017b7          	lui	a5,0x10001
    80006210:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    80006214:	43fc                	lw	a5,68(a5)
    80006216:	2781                	sext.w	a5,a5
    80006218:	10079563          	bnez	a5,80006322 <virtio_disk_init+0x1aa>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    8000621c:	100017b7          	lui	a5,0x10001
    80006220:	5bdc                	lw	a5,52(a5)
    80006222:	2781                	sext.w	a5,a5
  if(max == 0)
    80006224:	10078763          	beqz	a5,80006332 <virtio_disk_init+0x1ba>
  if(max < NUM)
    80006228:	471d                	li	a4,7
    8000622a:	10f77c63          	bgeu	a4,a5,80006342 <virtio_disk_init+0x1ca>
  disk.desc = kalloc();
    8000622e:	ffffb097          	auipc	ra,0xffffb
    80006232:	8b4080e7          	jalr	-1868(ra) # 80000ae2 <kalloc>
    80006236:	0001d497          	auipc	s1,0x1d
    8000623a:	c1a48493          	add	s1,s1,-998 # 80022e50 <disk>
    8000623e:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80006240:	ffffb097          	auipc	ra,0xffffb
    80006244:	8a2080e7          	jalr	-1886(ra) # 80000ae2 <kalloc>
    80006248:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    8000624a:	ffffb097          	auipc	ra,0xffffb
    8000624e:	898080e7          	jalr	-1896(ra) # 80000ae2 <kalloc>
    80006252:	87aa                	mv	a5,a0
    80006254:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    80006256:	6088                	ld	a0,0(s1)
    80006258:	cd6d                	beqz	a0,80006352 <virtio_disk_init+0x1da>
    8000625a:	0001d717          	auipc	a4,0x1d
    8000625e:	bfe73703          	ld	a4,-1026(a4) # 80022e58 <disk+0x8>
    80006262:	cb65                	beqz	a4,80006352 <virtio_disk_init+0x1da>
    80006264:	c7fd                	beqz	a5,80006352 <virtio_disk_init+0x1da>
  memset(disk.desc, 0, PGSIZE);
    80006266:	6605                	lui	a2,0x1
    80006268:	4581                	li	a1,0
    8000626a:	ffffb097          	auipc	ra,0xffffb
    8000626e:	a64080e7          	jalr	-1436(ra) # 80000cce <memset>
  memset(disk.avail, 0, PGSIZE);
    80006272:	0001d497          	auipc	s1,0x1d
    80006276:	bde48493          	add	s1,s1,-1058 # 80022e50 <disk>
    8000627a:	6605                	lui	a2,0x1
    8000627c:	4581                	li	a1,0
    8000627e:	6488                	ld	a0,8(s1)
    80006280:	ffffb097          	auipc	ra,0xffffb
    80006284:	a4e080e7          	jalr	-1458(ra) # 80000cce <memset>
  memset(disk.used, 0, PGSIZE);
    80006288:	6605                	lui	a2,0x1
    8000628a:	4581                	li	a1,0
    8000628c:	6888                	ld	a0,16(s1)
    8000628e:	ffffb097          	auipc	ra,0xffffb
    80006292:	a40080e7          	jalr	-1472(ra) # 80000cce <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80006296:	100017b7          	lui	a5,0x10001
    8000629a:	4721                	li	a4,8
    8000629c:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    8000629e:	4098                	lw	a4,0(s1)
    800062a0:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    800062a4:	40d8                	lw	a4,4(s1)
    800062a6:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    800062aa:	6498                	ld	a4,8(s1)
    800062ac:	0007069b          	sext.w	a3,a4
    800062b0:	08d7a823          	sw	a3,144(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    800062b4:	9701                	sra	a4,a4,0x20
    800062b6:	08e7aa23          	sw	a4,148(a5)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    800062ba:	6898                	ld	a4,16(s1)
    800062bc:	0007069b          	sext.w	a3,a4
    800062c0:	0ad7a023          	sw	a3,160(a5)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    800062c4:	9701                	sra	a4,a4,0x20
    800062c6:	0ae7a223          	sw	a4,164(a5)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    800062ca:	4705                	li	a4,1
    800062cc:	c3f8                	sw	a4,68(a5)
    disk.free[i] = 1;
    800062ce:	00e48c23          	sb	a4,24(s1)
    800062d2:	00e48ca3          	sb	a4,25(s1)
    800062d6:	00e48d23          	sb	a4,26(s1)
    800062da:	00e48da3          	sb	a4,27(s1)
    800062de:	00e48e23          	sb	a4,28(s1)
    800062e2:	00e48ea3          	sb	a4,29(s1)
    800062e6:	00e48f23          	sb	a4,30(s1)
    800062ea:	00e48fa3          	sb	a4,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    800062ee:	00496913          	or	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    800062f2:	0727a823          	sw	s2,112(a5)
}
    800062f6:	60e2                	ld	ra,24(sp)
    800062f8:	6442                	ld	s0,16(sp)
    800062fa:	64a2                	ld	s1,8(sp)
    800062fc:	6902                	ld	s2,0(sp)
    800062fe:	6105                	add	sp,sp,32
    80006300:	8082                	ret
    panic("could not find virtio disk");
    80006302:	00002517          	auipc	a0,0x2
    80006306:	49e50513          	add	a0,a0,1182 # 800087a0 <syscalls+0x340>
    8000630a:	ffffa097          	auipc	ra,0xffffa
    8000630e:	232080e7          	jalr	562(ra) # 8000053c <panic>
    panic("virtio disk FEATURES_OK unset");
    80006312:	00002517          	auipc	a0,0x2
    80006316:	4ae50513          	add	a0,a0,1198 # 800087c0 <syscalls+0x360>
    8000631a:	ffffa097          	auipc	ra,0xffffa
    8000631e:	222080e7          	jalr	546(ra) # 8000053c <panic>
    panic("virtio disk should not be ready");
    80006322:	00002517          	auipc	a0,0x2
    80006326:	4be50513          	add	a0,a0,1214 # 800087e0 <syscalls+0x380>
    8000632a:	ffffa097          	auipc	ra,0xffffa
    8000632e:	212080e7          	jalr	530(ra) # 8000053c <panic>
    panic("virtio disk has no queue 0");
    80006332:	00002517          	auipc	a0,0x2
    80006336:	4ce50513          	add	a0,a0,1230 # 80008800 <syscalls+0x3a0>
    8000633a:	ffffa097          	auipc	ra,0xffffa
    8000633e:	202080e7          	jalr	514(ra) # 8000053c <panic>
    panic("virtio disk max queue too short");
    80006342:	00002517          	auipc	a0,0x2
    80006346:	4de50513          	add	a0,a0,1246 # 80008820 <syscalls+0x3c0>
    8000634a:	ffffa097          	auipc	ra,0xffffa
    8000634e:	1f2080e7          	jalr	498(ra) # 8000053c <panic>
    panic("virtio disk kalloc");
    80006352:	00002517          	auipc	a0,0x2
    80006356:	4ee50513          	add	a0,a0,1262 # 80008840 <syscalls+0x3e0>
    8000635a:	ffffa097          	auipc	ra,0xffffa
    8000635e:	1e2080e7          	jalr	482(ra) # 8000053c <panic>

0000000080006362 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80006362:	7159                	add	sp,sp,-112
    80006364:	f486                	sd	ra,104(sp)
    80006366:	f0a2                	sd	s0,96(sp)
    80006368:	eca6                	sd	s1,88(sp)
    8000636a:	e8ca                	sd	s2,80(sp)
    8000636c:	e4ce                	sd	s3,72(sp)
    8000636e:	e0d2                	sd	s4,64(sp)
    80006370:	fc56                	sd	s5,56(sp)
    80006372:	f85a                	sd	s6,48(sp)
    80006374:	f45e                	sd	s7,40(sp)
    80006376:	f062                	sd	s8,32(sp)
    80006378:	ec66                	sd	s9,24(sp)
    8000637a:	e86a                	sd	s10,16(sp)
    8000637c:	1880                	add	s0,sp,112
    8000637e:	8a2a                	mv	s4,a0
    80006380:	8bae                	mv	s7,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80006382:	00c52c83          	lw	s9,12(a0)
    80006386:	001c9c9b          	sllw	s9,s9,0x1
    8000638a:	1c82                	sll	s9,s9,0x20
    8000638c:	020cdc93          	srl	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    80006390:	0001d517          	auipc	a0,0x1d
    80006394:	be850513          	add	a0,a0,-1048 # 80022f78 <disk+0x128>
    80006398:	ffffb097          	auipc	ra,0xffffb
    8000639c:	83a080e7          	jalr	-1990(ra) # 80000bd2 <acquire>
  for(int i = 0; i < 3; i++){
    800063a0:	4901                	li	s2,0
  for(int i = 0; i < NUM; i++){
    800063a2:	44a1                	li	s1,8
      disk.free[i] = 0;
    800063a4:	0001db17          	auipc	s6,0x1d
    800063a8:	aacb0b13          	add	s6,s6,-1364 # 80022e50 <disk>
  for(int i = 0; i < 3; i++){
    800063ac:	4a8d                	li	s5,3
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    800063ae:	0001dc17          	auipc	s8,0x1d
    800063b2:	bcac0c13          	add	s8,s8,-1078 # 80022f78 <disk+0x128>
    800063b6:	a095                	j	8000641a <virtio_disk_rw+0xb8>
      disk.free[i] = 0;
    800063b8:	00fb0733          	add	a4,s6,a5
    800063bc:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    800063c0:	c11c                	sw	a5,0(a0)
    if(idx[i] < 0){
    800063c2:	0207c563          	bltz	a5,800063ec <virtio_disk_rw+0x8a>
  for(int i = 0; i < 3; i++){
    800063c6:	2605                	addw	a2,a2,1 # 1001 <_entry-0x7fffefff>
    800063c8:	0591                	add	a1,a1,4
    800063ca:	05560d63          	beq	a2,s5,80006424 <virtio_disk_rw+0xc2>
    idx[i] = alloc_desc();
    800063ce:	852e                	mv	a0,a1
  for(int i = 0; i < NUM; i++){
    800063d0:	0001d717          	auipc	a4,0x1d
    800063d4:	a8070713          	add	a4,a4,-1408 # 80022e50 <disk>
    800063d8:	87ca                	mv	a5,s2
    if(disk.free[i]){
    800063da:	01874683          	lbu	a3,24(a4)
    800063de:	fee9                	bnez	a3,800063b8 <virtio_disk_rw+0x56>
  for(int i = 0; i < NUM; i++){
    800063e0:	2785                	addw	a5,a5,1
    800063e2:	0705                	add	a4,a4,1
    800063e4:	fe979be3          	bne	a5,s1,800063da <virtio_disk_rw+0x78>
    idx[i] = alloc_desc();
    800063e8:	57fd                	li	a5,-1
    800063ea:	c11c                	sw	a5,0(a0)
      for(int j = 0; j < i; j++)
    800063ec:	00c05e63          	blez	a2,80006408 <virtio_disk_rw+0xa6>
    800063f0:	060a                	sll	a2,a2,0x2
    800063f2:	01360d33          	add	s10,a2,s3
        free_desc(idx[j]);
    800063f6:	0009a503          	lw	a0,0(s3)
    800063fa:	00000097          	auipc	ra,0x0
    800063fe:	cfc080e7          	jalr	-772(ra) # 800060f6 <free_desc>
      for(int j = 0; j < i; j++)
    80006402:	0991                	add	s3,s3,4
    80006404:	ffa999e3          	bne	s3,s10,800063f6 <virtio_disk_rw+0x94>
    sleep(&disk.free[0], &disk.vdisk_lock);
    80006408:	85e2                	mv	a1,s8
    8000640a:	0001d517          	auipc	a0,0x1d
    8000640e:	a5e50513          	add	a0,a0,-1442 # 80022e68 <disk+0x18>
    80006412:	ffffc097          	auipc	ra,0xffffc
    80006416:	cb8080e7          	jalr	-840(ra) # 800020ca <sleep>
  for(int i = 0; i < 3; i++){
    8000641a:	f9040993          	add	s3,s0,-112
{
    8000641e:	85ce                	mv	a1,s3
  for(int i = 0; i < 3; i++){
    80006420:	864a                	mv	a2,s2
    80006422:	b775                	j	800063ce <virtio_disk_rw+0x6c>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80006424:	f9042503          	lw	a0,-112(s0)
    80006428:	00a50713          	add	a4,a0,10
    8000642c:	0712                	sll	a4,a4,0x4

  if(write)
    8000642e:	0001d797          	auipc	a5,0x1d
    80006432:	a2278793          	add	a5,a5,-1502 # 80022e50 <disk>
    80006436:	00e786b3          	add	a3,a5,a4
    8000643a:	01703633          	snez	a2,s7
    8000643e:	c690                	sw	a2,8(a3)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80006440:	0006a623          	sw	zero,12(a3)
  buf0->sector = sector;
    80006444:	0196b823          	sd	s9,16(a3)

  disk.desc[idx[0]].addr = (uint64) buf0;
    80006448:	f6070613          	add	a2,a4,-160
    8000644c:	6394                	ld	a3,0(a5)
    8000644e:	96b2                	add	a3,a3,a2
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80006450:	00870593          	add	a1,a4,8
    80006454:	95be                	add	a1,a1,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    80006456:	e28c                	sd	a1,0(a3)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80006458:	0007b803          	ld	a6,0(a5)
    8000645c:	9642                	add	a2,a2,a6
    8000645e:	46c1                	li	a3,16
    80006460:	c614                	sw	a3,8(a2)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80006462:	4585                	li	a1,1
    80006464:	00b61623          	sh	a1,12(a2)
  disk.desc[idx[0]].next = idx[1];
    80006468:	f9442683          	lw	a3,-108(s0)
    8000646c:	00d61723          	sh	a3,14(a2)

  disk.desc[idx[1]].addr = (uint64) b->data;
    80006470:	0692                	sll	a3,a3,0x4
    80006472:	9836                	add	a6,a6,a3
    80006474:	058a0613          	add	a2,s4,88
    80006478:	00c83023          	sd	a2,0(a6)
  disk.desc[idx[1]].len = BSIZE;
    8000647c:	0007b803          	ld	a6,0(a5)
    80006480:	96c2                	add	a3,a3,a6
    80006482:	40000613          	li	a2,1024
    80006486:	c690                	sw	a2,8(a3)
  if(write)
    80006488:	001bb613          	seqz	a2,s7
    8000648c:	0016161b          	sllw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80006490:	00166613          	or	a2,a2,1
    80006494:	00c69623          	sh	a2,12(a3)
  disk.desc[idx[1]].next = idx[2];
    80006498:	f9842603          	lw	a2,-104(s0)
    8000649c:	00c69723          	sh	a2,14(a3)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    800064a0:	00250693          	add	a3,a0,2
    800064a4:	0692                	sll	a3,a3,0x4
    800064a6:	96be                	add	a3,a3,a5
    800064a8:	58fd                	li	a7,-1
    800064aa:	01168823          	sb	a7,16(a3)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    800064ae:	0612                	sll	a2,a2,0x4
    800064b0:	9832                	add	a6,a6,a2
    800064b2:	f9070713          	add	a4,a4,-112
    800064b6:	973e                	add	a4,a4,a5
    800064b8:	00e83023          	sd	a4,0(a6)
  disk.desc[idx[2]].len = 1;
    800064bc:	6398                	ld	a4,0(a5)
    800064be:	9732                	add	a4,a4,a2
    800064c0:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    800064c2:	4609                	li	a2,2
    800064c4:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[2]].next = 0;
    800064c8:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    800064cc:	00ba2223          	sw	a1,4(s4)
  disk.info[idx[0]].b = b;
    800064d0:	0146b423          	sd	s4,8(a3)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    800064d4:	6794                	ld	a3,8(a5)
    800064d6:	0026d703          	lhu	a4,2(a3)
    800064da:	8b1d                	and	a4,a4,7
    800064dc:	0706                	sll	a4,a4,0x1
    800064de:	96ba                	add	a3,a3,a4
    800064e0:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    800064e4:	0ff0000f          	fence

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    800064e8:	6798                	ld	a4,8(a5)
    800064ea:	00275783          	lhu	a5,2(a4)
    800064ee:	2785                	addw	a5,a5,1
    800064f0:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    800064f4:	0ff0000f          	fence

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    800064f8:	100017b7          	lui	a5,0x10001
    800064fc:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    80006500:	004a2783          	lw	a5,4(s4)
    sleep(b, &disk.vdisk_lock);
    80006504:	0001d917          	auipc	s2,0x1d
    80006508:	a7490913          	add	s2,s2,-1420 # 80022f78 <disk+0x128>
  while(b->disk == 1) {
    8000650c:	4485                	li	s1,1
    8000650e:	00b79c63          	bne	a5,a1,80006526 <virtio_disk_rw+0x1c4>
    sleep(b, &disk.vdisk_lock);
    80006512:	85ca                	mv	a1,s2
    80006514:	8552                	mv	a0,s4
    80006516:	ffffc097          	auipc	ra,0xffffc
    8000651a:	bb4080e7          	jalr	-1100(ra) # 800020ca <sleep>
  while(b->disk == 1) {
    8000651e:	004a2783          	lw	a5,4(s4)
    80006522:	fe9788e3          	beq	a5,s1,80006512 <virtio_disk_rw+0x1b0>
  }

  disk.info[idx[0]].b = 0;
    80006526:	f9042903          	lw	s2,-112(s0)
    8000652a:	00290713          	add	a4,s2,2
    8000652e:	0712                	sll	a4,a4,0x4
    80006530:	0001d797          	auipc	a5,0x1d
    80006534:	92078793          	add	a5,a5,-1760 # 80022e50 <disk>
    80006538:	97ba                	add	a5,a5,a4
    8000653a:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    8000653e:	0001d997          	auipc	s3,0x1d
    80006542:	91298993          	add	s3,s3,-1774 # 80022e50 <disk>
    80006546:	00491713          	sll	a4,s2,0x4
    8000654a:	0009b783          	ld	a5,0(s3)
    8000654e:	97ba                	add	a5,a5,a4
    80006550:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80006554:	854a                	mv	a0,s2
    80006556:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    8000655a:	00000097          	auipc	ra,0x0
    8000655e:	b9c080e7          	jalr	-1124(ra) # 800060f6 <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    80006562:	8885                	and	s1,s1,1
    80006564:	f0ed                	bnez	s1,80006546 <virtio_disk_rw+0x1e4>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80006566:	0001d517          	auipc	a0,0x1d
    8000656a:	a1250513          	add	a0,a0,-1518 # 80022f78 <disk+0x128>
    8000656e:	ffffa097          	auipc	ra,0xffffa
    80006572:	718080e7          	jalr	1816(ra) # 80000c86 <release>
}
    80006576:	70a6                	ld	ra,104(sp)
    80006578:	7406                	ld	s0,96(sp)
    8000657a:	64e6                	ld	s1,88(sp)
    8000657c:	6946                	ld	s2,80(sp)
    8000657e:	69a6                	ld	s3,72(sp)
    80006580:	6a06                	ld	s4,64(sp)
    80006582:	7ae2                	ld	s5,56(sp)
    80006584:	7b42                	ld	s6,48(sp)
    80006586:	7ba2                	ld	s7,40(sp)
    80006588:	7c02                	ld	s8,32(sp)
    8000658a:	6ce2                	ld	s9,24(sp)
    8000658c:	6d42                	ld	s10,16(sp)
    8000658e:	6165                	add	sp,sp,112
    80006590:	8082                	ret

0000000080006592 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80006592:	1101                	add	sp,sp,-32
    80006594:	ec06                	sd	ra,24(sp)
    80006596:	e822                	sd	s0,16(sp)
    80006598:	e426                	sd	s1,8(sp)
    8000659a:	1000                	add	s0,sp,32
  acquire(&disk.vdisk_lock);
    8000659c:	0001d497          	auipc	s1,0x1d
    800065a0:	8b448493          	add	s1,s1,-1868 # 80022e50 <disk>
    800065a4:	0001d517          	auipc	a0,0x1d
    800065a8:	9d450513          	add	a0,a0,-1580 # 80022f78 <disk+0x128>
    800065ac:	ffffa097          	auipc	ra,0xffffa
    800065b0:	626080e7          	jalr	1574(ra) # 80000bd2 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    800065b4:	10001737          	lui	a4,0x10001
    800065b8:	533c                	lw	a5,96(a4)
    800065ba:	8b8d                	and	a5,a5,3
    800065bc:	d37c                	sw	a5,100(a4)

  __sync_synchronize();
    800065be:	0ff0000f          	fence

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    800065c2:	689c                	ld	a5,16(s1)
    800065c4:	0204d703          	lhu	a4,32(s1)
    800065c8:	0027d783          	lhu	a5,2(a5)
    800065cc:	04f70863          	beq	a4,a5,8000661c <virtio_disk_intr+0x8a>
    __sync_synchronize();
    800065d0:	0ff0000f          	fence
    int id = disk.used->ring[disk.used_idx % NUM].id;
    800065d4:	6898                	ld	a4,16(s1)
    800065d6:	0204d783          	lhu	a5,32(s1)
    800065da:	8b9d                	and	a5,a5,7
    800065dc:	078e                	sll	a5,a5,0x3
    800065de:	97ba                	add	a5,a5,a4
    800065e0:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    800065e2:	00278713          	add	a4,a5,2
    800065e6:	0712                	sll	a4,a4,0x4
    800065e8:	9726                	add	a4,a4,s1
    800065ea:	01074703          	lbu	a4,16(a4) # 10001010 <_entry-0x6fffeff0>
    800065ee:	e721                	bnez	a4,80006636 <virtio_disk_intr+0xa4>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    800065f0:	0789                	add	a5,a5,2
    800065f2:	0792                	sll	a5,a5,0x4
    800065f4:	97a6                	add	a5,a5,s1
    800065f6:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    800065f8:	00052223          	sw	zero,4(a0)
    wakeup(b);
    800065fc:	ffffc097          	auipc	ra,0xffffc
    80006600:	b32080e7          	jalr	-1230(ra) # 8000212e <wakeup>

    disk.used_idx += 1;
    80006604:	0204d783          	lhu	a5,32(s1)
    80006608:	2785                	addw	a5,a5,1
    8000660a:	17c2                	sll	a5,a5,0x30
    8000660c:	93c1                	srl	a5,a5,0x30
    8000660e:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    80006612:	6898                	ld	a4,16(s1)
    80006614:	00275703          	lhu	a4,2(a4)
    80006618:	faf71ce3          	bne	a4,a5,800065d0 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    8000661c:	0001d517          	auipc	a0,0x1d
    80006620:	95c50513          	add	a0,a0,-1700 # 80022f78 <disk+0x128>
    80006624:	ffffa097          	auipc	ra,0xffffa
    80006628:	662080e7          	jalr	1634(ra) # 80000c86 <release>
}
    8000662c:	60e2                	ld	ra,24(sp)
    8000662e:	6442                	ld	s0,16(sp)
    80006630:	64a2                	ld	s1,8(sp)
    80006632:	6105                	add	sp,sp,32
    80006634:	8082                	ret
      panic("virtio_disk_intr status");
    80006636:	00002517          	auipc	a0,0x2
    8000663a:	22250513          	add	a0,a0,546 # 80008858 <syscalls+0x3f8>
    8000663e:	ffffa097          	auipc	ra,0xffffa
    80006642:	efe080e7          	jalr	-258(ra) # 8000053c <panic>
	...

0000000080007000 <_trampoline>:
    80007000:	14051073          	csrw	sscratch,a0
    80007004:	02000537          	lui	a0,0x2000
    80007008:	357d                	addw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000700a:	0536                	sll	a0,a0,0xd
    8000700c:	02153423          	sd	ra,40(a0)
    80007010:	02253823          	sd	sp,48(a0)
    80007014:	02353c23          	sd	gp,56(a0)
    80007018:	04453023          	sd	tp,64(a0)
    8000701c:	04553423          	sd	t0,72(a0)
    80007020:	04653823          	sd	t1,80(a0)
    80007024:	04753c23          	sd	t2,88(a0)
    80007028:	f120                	sd	s0,96(a0)
    8000702a:	f524                	sd	s1,104(a0)
    8000702c:	fd2c                	sd	a1,120(a0)
    8000702e:	e150                	sd	a2,128(a0)
    80007030:	e554                	sd	a3,136(a0)
    80007032:	e958                	sd	a4,144(a0)
    80007034:	ed5c                	sd	a5,152(a0)
    80007036:	0b053023          	sd	a6,160(a0)
    8000703a:	0b153423          	sd	a7,168(a0)
    8000703e:	0b253823          	sd	s2,176(a0)
    80007042:	0b353c23          	sd	s3,184(a0)
    80007046:	0d453023          	sd	s4,192(a0)
    8000704a:	0d553423          	sd	s5,200(a0)
    8000704e:	0d653823          	sd	s6,208(a0)
    80007052:	0d753c23          	sd	s7,216(a0)
    80007056:	0f853023          	sd	s8,224(a0)
    8000705a:	0f953423          	sd	s9,232(a0)
    8000705e:	0fa53823          	sd	s10,240(a0)
    80007062:	0fb53c23          	sd	s11,248(a0)
    80007066:	11c53023          	sd	t3,256(a0)
    8000706a:	11d53423          	sd	t4,264(a0)
    8000706e:	11e53823          	sd	t5,272(a0)
    80007072:	11f53c23          	sd	t6,280(a0)
    80007076:	140022f3          	csrr	t0,sscratch
    8000707a:	06553823          	sd	t0,112(a0)
    8000707e:	00853103          	ld	sp,8(a0)
    80007082:	02053203          	ld	tp,32(a0)
    80007086:	01053283          	ld	t0,16(a0)
    8000708a:	00053303          	ld	t1,0(a0)
    8000708e:	12000073          	sfence.vma
    80007092:	18031073          	csrw	satp,t1
    80007096:	12000073          	sfence.vma
    8000709a:	8282                	jr	t0

000000008000709c <userret>:
    8000709c:	12000073          	sfence.vma
    800070a0:	18051073          	csrw	satp,a0
    800070a4:	12000073          	sfence.vma
    800070a8:	02000537          	lui	a0,0x2000
    800070ac:	357d                	addw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800070ae:	0536                	sll	a0,a0,0xd
    800070b0:	02853083          	ld	ra,40(a0)
    800070b4:	03053103          	ld	sp,48(a0)
    800070b8:	03853183          	ld	gp,56(a0)
    800070bc:	04053203          	ld	tp,64(a0)
    800070c0:	04853283          	ld	t0,72(a0)
    800070c4:	05053303          	ld	t1,80(a0)
    800070c8:	05853383          	ld	t2,88(a0)
    800070cc:	7120                	ld	s0,96(a0)
    800070ce:	7524                	ld	s1,104(a0)
    800070d0:	7d2c                	ld	a1,120(a0)
    800070d2:	6150                	ld	a2,128(a0)
    800070d4:	6554                	ld	a3,136(a0)
    800070d6:	6958                	ld	a4,144(a0)
    800070d8:	6d5c                	ld	a5,152(a0)
    800070da:	0a053803          	ld	a6,160(a0)
    800070de:	0a853883          	ld	a7,168(a0)
    800070e2:	0b053903          	ld	s2,176(a0)
    800070e6:	0b853983          	ld	s3,184(a0)
    800070ea:	0c053a03          	ld	s4,192(a0)
    800070ee:	0c853a83          	ld	s5,200(a0)
    800070f2:	0d053b03          	ld	s6,208(a0)
    800070f6:	0d853b83          	ld	s7,216(a0)
    800070fa:	0e053c03          	ld	s8,224(a0)
    800070fe:	0e853c83          	ld	s9,232(a0)
    80007102:	0f053d03          	ld	s10,240(a0)
    80007106:	0f853d83          	ld	s11,248(a0)
    8000710a:	10053e03          	ld	t3,256(a0)
    8000710e:	10853e83          	ld	t4,264(a0)
    80007112:	11053f03          	ld	t5,272(a0)
    80007116:	11853f83          	ld	t6,280(a0)
    8000711a:	7928                	ld	a0,112(a0)
    8000711c:	10200073          	sret
	...
