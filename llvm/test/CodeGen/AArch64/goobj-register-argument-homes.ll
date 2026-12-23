; REQUIRES: aarch64-registered-target
; RUN: llc -mtriple=aarch64-apple-darwin-goobj -verify-machineinstrs \
; RUN:   -stop-after=prolog-epilog < %s | FileCheck %s

declare goabiinternal void @"runtime.GC"()

define goabiinternal void @subword_homes(i8 %a, i16 %b)
    "frame-pointer"="non-leaf" {
entry:
  call goabiinternal void @"runtime.GC"()
  ret void
}

define goabiinternal i64 @large_home_offset(
    ptr byval([4096 x i64]) align 8 %stackarg.home, i64 %regarg)
    "frame-pointer"="non-leaf" {
entry:
  call goabiinternal void @"runtime.GC"()
  ret i64 %regarg
}

define goabiinternal i64 @large_home_boundary(
    ptr byval([4094 x i64]) align 8 %stackarg.home, i64 %regarg)
    "frame-pointer"="non-leaf" {
entry:
  call goabiinternal void @"runtime.GC"()
  ret i64 %regarg
}

; CHECK-LABEL: name: subword_homes
; CHECK: fixedStack:
; CHECK-DAG: offset: 10, size: 2
; CHECK-DAG: offset: 8, size: 1
; CHECK: STRBBui $w0, $sp, 8
; CHECK-NEXT: STRHHui $w1, $sp, 5
; CHECK: BL &"runtime.morestack_noctxt<ABI0>"
; CHECK: $w0 = LDRBBui $sp, 8
; CHECK-NEXT: $w1 = LDRHHui $sp, 5

; CHECK-LABEL: name: large_home_offset
; CHECK: offset: 32776, size: 8
; CHECK: $x27 = ADDXri $sp, 16, 0
; CHECK-NEXT: STRXui $x0, $x27, 4095
; CHECK: BL &"runtime.morestack_noctxt<ABI0>"
; CHECK: $x27 = ADDXri $sp, 16, 0
; CHECK-NEXT: $x0 = LDRXui $x27, 4095

; CHECK-LABEL: name: large_home_boundary
; CHECK: offset: 32760, size: 8
; CHECK: STRXui $x0, $sp, 4095
; CHECK: BL &"runtime.morestack_noctxt<ABI0>"
; CHECK: $x0 = LDRXui $sp, 4095

@vector_info = private constant [3 x i8] c"\08\20\FF"
!0 = !{ptr @vector_info, i64 40, i64 8, i64 0, i64 8, i64 8, i64 32}

define goabiinternal void @split_vector_home(
    ptr byval(i64) align 8 %stackarg.home, <32 x i8> %v)
    "frame-pointer"="non-leaf" !goobj.func.arginfo !0 {
entry:
  call goabiinternal void @"runtime.GC"()
  ret void
}

; CHECK-LABEL: name: split_vector_home
; CHECK: offset: 16, size: 32
; CHECK: STRQui $q0, $sp, 1
; CHECK-NEXT: STRQui $q1, $sp, 2
; CHECK: BL &"runtime.morestack_noctxt<ABI0>"
; CHECK: $q0 = LDRQui $sp, 1
; CHECK-NEXT: $q1 = LDRQui $sp, 2
