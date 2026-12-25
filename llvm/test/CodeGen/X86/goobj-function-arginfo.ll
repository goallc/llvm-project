; RUN: llc -mtriple=x86_64-unknown-linux-goobj -filetype=obj < %s -o %t.o
; RUN: %python %S/../../MC/GoObj/Inputs/dump-goobj.py %t.o | FileCheck %s
; RUN: llc -mtriple=aarch64-unknown-linux-goobj -filetype=obj < %s -o %t.arm64.o
; RUN: %python %S/../../MC/GoObj/Inputs/dump-goobj.py %t.arm64.o | FileCheck %s

@trace.arg.arginfo = weak constant [3 x i8] c"\00\08\ff", section ".rodata", align 1
@llvm.compiler.used = appending global [1 x ptr] [ptr @trace.arg.arginfo], section "llvm.metadata"

define goabiinternal void @trace.arg(ptr %p) !goobj.func.arginfo !0 {
  ret void
}

!0 = !{ptr @trace.arg.arginfo, i64 8, i64 0, i64 0, i64 8}

; CHECK: symdef 0: trace.arg
; CHECK: aux 0.0: type=funcinfo
; CHECK: aux 0.6: type=pcdata
; CHECK: aux 0.7: type=pcdata
; CHECK: aux 0.8: type=pcdata {{.*}}pc=[0-1:-1]
; CHECK: aux 0.9: type=pcdata {{.*}}pc=[0-1:1]
; CHECK-COUNT-3: type=funcdata
; CHECK: type=funcdata target=trace.arg.arginfo data=0008ff
; CHECK: type=funcdata {{.*}}data=0000

; A zero-argument wrapper has neither arginfo nor arglive.
@entry.wrapinfo = weak constant i32 42, section ".rodata", align 4
define goabiinternal void @wrapper() !goobj.func.wrapinfo !1 {
  ret void
}
!1 = !{ptr @entry.wrapinfo}

; CHECK: aux 1.{{[0-9]+}}: type=funcinfo
; CHECK-COUNT-7: type=funcdata
; CHECK-NEXT: {{.*}}type=funcdata target=entry.wrapinfo data=2a000000
