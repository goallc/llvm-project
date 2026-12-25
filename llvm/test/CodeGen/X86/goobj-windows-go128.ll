; RUN: llc -verify-machineinstrs %s -o - | FileCheck %s
; RUN: llc -verify-machineinstrs -filetype=obj %s -o %t.o
; RUN: %python %S/../../MC/GoObj/Inputs/dump-goobj.py %t.o | FileCheck %s --check-prefix=OBJ

target triple = "x86_64-pc-windows-goobj"
declare goabi0 void @"asmcallee<ABI0>"()
declare goabi0 void @"runtime.morestack_noctxt<builtin.249><ABI0>"()

; CHECK-LABEL: restore_g:
; CHECK: movl _tls_index(%rip), %r14d
; CHECK-NEXT: movq %gs:88, %r12
; CHECK-NEXT: movq (%r12,%r14,8), %r14
; CHECK-NEXT: movq runtime.tls_g(%rip), %r12
; CHECK-NEXT: movq (%r14,%r12), %r14
define goabiinternal void @restore_g() "frame-pointer"="all" "go-nosplit" {
  call goabi0 void @"asmcallee<ABI0>"()
  ret void
}

; OBJ-DAG: type=seh_unwind target=go:sehpdata.restore_g data=00000000{{([0-9a-f]{8})}}00000000
; OBJ-DAG: off=8 size=4 type=101 add=0 target=go:sehuw.

; A stack-split function also needs a leaf unwind record for the
; zero-depth range after the epilogue.
define goabiinternal void @split_frame() "frame-pointer"="all" {
  call goabi0 void @"asmcallee<ABI0>"()
  ret void
}

; OBJ-DAG: type=seh_unwind target=go:sehpdata.split_frame data=00000000{{([0-9a-f]{40})}}
; OBJ-DAG: off=20 size=4 type=101 add=0 target=go:sehuw.01000000

!goobj.config = !{!0}
!0 = !{!"", !"p", !"0", !"0", !"0123456789abcdef"}
!1 = !{}
!llvm.module.flags = !{!2}
!2 = !{i32 1, !"goobj.abi", !3}
!3 = !{!"goallc.goobj.go1.28", !"windows", !"amd64", !"go1.28rc1", !"GOAMD64", !"v1", !"0", !1}

; The hook saves and restores all 24 incoming register arguments before
; the frame pointer is pushed. Its prefix needs a separate unwind range.
declare goabiinternal void @hook()
define goabiinternal void @long_prefix(
    i64, i64, i64, i64, i64, i64, i64, i64, i64,
    double, double, double, double, double, double, double, double,
    double, double, double, double, double, double, double)
    "frame-pointer"="all" "go-maymorestack"="hook" {
  call goabi0 void @"asmcallee<ABI0>"()
  ret void
}
; OBJ-DAG: type=seh_unwind target=go:sehpdata.long_prefix data=00000000{{([0-9a-f]{64})}}
; OBJ-DAG: off=8 size=4 type=101 add=0 target=go:sehuw.01000000
; OBJ-DAG: off=20 size=4 type=101 add=0 target=go:sehuw.0104020504030150
