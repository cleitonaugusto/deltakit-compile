// RUN: deltakit_compile compile-passes %s -t -p rotate-repeat-trailing-gates -p remove-dead-gates -O %t && filecheck %s --input-file %t

// The two passes together, on the loop they were written for. The rotation moves
// the trailing H of the body to its start, directly before the reset, and the
// removal then drops it there. The body is left with no H, and the one H per
// iteration becomes one on each side of the loop.

builtin.module {
// CHECK:       builtin.module {
    %qa = qcore.alloc_qubit -> !qcore.qubit
// CHECK-NEXT:      %qa = qcore.alloc_qubit -> !qcore.qubit
    %oa = qstruct.circuit(%qa : !qcore.qubit) -> !qcore.qubit {
    ^bb0(%q : !qcore.qubit):
// CHECK-NEXT:      %oa = qstruct.circuit(%qa : !qcore.qubit) -> !qcore.qubit {
// CHECK-NEXT:      ^bb0(%q: !qcore.qubit):
        qstruct.repeat<3> () -> {
            qref.reset<Z> (%q)
            %m = qref.measure<Z>(%q) -> i1
            qref.gate<#qcore.gate.h> (%q)
            %d = qec.detector<[0.0, 0.0]> (%m)
            qstruct.yield
        }
// CHECK-NEXT:          qref.gate<#qcore.gate.h> (%q)
// CHECK-NEXT:          qstruct.repeat<3> () -> {
// CHECK-NEXT:              qref.reset<Z> (%q)
// CHECK-NEXT:              %m = qref.measure<Z> (%q) -> i1
// CHECK-NEXT:              %d = qec.detector<[0.0, 0.0]> (%m)
// CHECK-NEXT:              qstruct.yield
// CHECK-NEXT:          }
// CHECK-NEXT:          qref.gate<#qcore.gate.h> (%q)
        qstruct.yield %q : !qcore.qubit
// CHECK-NEXT:          qstruct.yield %q : !qcore.qubit
    }
// CHECK-NEXT:      }
}
// CHECK-NEXT:  }
