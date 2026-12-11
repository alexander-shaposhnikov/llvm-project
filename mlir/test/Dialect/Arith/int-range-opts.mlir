// RUN: mlir-opt -int-range-optimizations --split-input-file %s | FileCheck %s

// CHECK-LABEL: func @test
//       CHECK:   %[[C:.*]] = arith.constant false
//       CHECK:   return %[[C]]
func.func @test() -> i1 {
  %cst1 = arith.constant -1 : index
  %0 = test.with_bounds < umin = 0 : index, umax = 0x7fffffffffffffff : index, smin = 0 : index, smax = 0x7fffffffffffffff : index > : index
  %1 = arith.cmpi eq, %0, %cst1 : index
  return %1: i1
}

// -----

// CHECK-LABEL: func @test
//       CHECK:   %[[C:.*]] = arith.constant true
//       CHECK:   return %[[C]]
func.func @test() -> i1 {
  %cst1 = arith.constant -1 : index
  %0 = test.with_bounds < umin = 0 : index, umax = 0x7fffffffffffffff : index, smin = 0 : index, smax = 0x7fffffffffffffff : index > : index
  %1 = arith.cmpi ne, %0, %cst1 : index
  return %1: i1
}

// -----


// CHECK-LABEL: func @test
//       CHECK:   %[[C:.*]] = arith.constant true
//       CHECK:   return %[[C]]
func.func @test() -> i1 {
  %cst = arith.constant 0 : index
  %0 = test.with_bounds < umin = 0 : index, umax = 0x7fffffffffffffff : index, smin = 0 : index, smax = 0x7fffffffffffffff : index > : index
  %1 = arith.cmpi sge, %0, %cst : index
  return %1: i1
}

// -----

// CHECK-LABEL: func @test
//       CHECK:   %[[C:.*]] = arith.constant false
//       CHECK:   return %[[C]]
func.func @test() -> i1 {
  %cst = arith.constant 0 : index
  %0 = test.with_bounds < umin = 0 : index, umax = 0x7fffffffffffffff : index, smin = 0 : index, smax = 0x7fffffffffffffff : index > : index
  %1 = arith.cmpi slt, %0, %cst : index
  return %1: i1
}

// -----


// CHECK-LABEL: func @test
//       CHECK:   %[[C:.*]] = arith.constant true
//       CHECK:   return %[[C]]
func.func @test() -> i1 {
  %cst1 = arith.constant -1 : index
  %0 = test.with_bounds < umin = 0 : index, umax = 0x7fffffffffffffff : index, smin = 0 : index, smax = 0x7fffffffffffffff : index > : index
  %1 = arith.cmpi sgt, %0, %cst1 : index
  return %1: i1
}

// -----

// CHECK-LABEL: func @test
//       CHECK:   %[[C:.*]] = arith.constant false
//       CHECK:   return %[[C]]
func.func @test() -> i1 {
  %cst1 = arith.constant -1 : index
  %0 = test.with_bounds < umin = 0 : index, umax = 0x7fffffffffffffff : index, smin = 0 : index, smax = 0x7fffffffffffffff : index > : index
  %1 = arith.cmpi sle, %0, %cst1 : index
  return %1: i1
}

// -----

// CHECK-LABEL: func @test
// CHECK: test.reflect_bounds <umin = 0 : ui8, umax = 24 : ui8, smin = 0 : si8, smax = 24 : si8>
func.func @test() -> i8 {
  %cst1 = arith.constant 1 : i8
  %i8val = test.with_bounds < umin = 0 : i8, umax = 12 : i8, smin = 0 : i8, smax = 12 : i8 > : i8
  %shifted = arith.shli %i8val, %cst1 : i8
  %1 = test.reflect_bounds %shifted : i8
  return %1: i8
}

// -----

// CHECK-LABEL: func @test
// CHECK: test.reflect_bounds <umin = 0 : ui8, umax = 254 : ui8, smin = -128 : si8, smax = 127 : si8>
func.func @test() -> i8 {
  %cst1 = arith.constant 1 : i8
  %i8val = test.with_bounds < umin = 0 : i8, umax = 127 : i8, smin = 0 : i8, smax = 127 : i8 > : i8
  %shifted = arith.shli %i8val, %cst1 : i8
  %1 = test.reflect_bounds %shifted : i8
  return %1: i8
}

// -----

// CHECK-LABEL: func @trivial_rem
// CHECK: [[val:%.+]] = test.with_bounds
// CHECK: return [[val]]
func.func @trivial_rem() -> i8 {
  %c64 = arith.constant 64 : i8
  %val = test.with_bounds < umin = 0 : ui8, umax = 63 : ui8, smin = 0 : si8, smax = 63 : si8 > : i8
  %mod = arith.remsi %val, %c64 : i8
  return %mod : i8
}

// -----

// CHECK-LABEL: func @trivial_remui_sign_bit_set_modulus
// CHECK: [[val:%.+]] = test.with_bounds
// CHECK-NEXT: return [[val]]
func.func @trivial_remui_sign_bit_set_modulus() -> i8 {
  // The i8 bit pattern for -56 represents 200 when interpreted as unsigned.
  %c200 = arith.constant -56 : i8
  %val = test.with_bounds < umin = 0 : ui8, umax = 63 : ui8, smin = 0 : si8, smax = 63 : si8 > : i8
  %mod = arith.remui %val, %c200 : i8
  return %mod : i8
}

// -----

// CHECK-LABEL: func @trivial_remui_sign_bit_set_range
// CHECK: [[val:%.+]] = test.with_bounds
// CHECK-NEXT: return [[val]]
func.func @trivial_remui_sign_bit_set_range() -> i8 {
  %c200 = arith.constant -56 : i8
  %val = test.with_bounds < umin = 128 : ui8, umax = 199 : ui8, smin = -128 : si8, smax = -57 : si8 > : i8
  %mod = arith.remui %val, %c200 : i8
  return %mod : i8
}

// -----

// CHECK-LABEL: func @non_trivial_remui_index_sign_bit_set_modulus
// CHECK: arith.remui
func.func @non_trivial_remui_index_sign_bit_set_modulus(%arg: index) -> index {
  %mask = arith.constant 255 : index
  // This is 2^63 + 3 as an unsigned 64-bit value, but truncates to 3 when
  // index is lowered to 32 bits.
  %divisor = arith.constant -9223372036854775805 : index
  %val = arith.andi %arg, %mask : index
  %mod = arith.remui %val, %divisor : index
  return %mod : index
}

// -----

// CHECK-LABEL: func @non_const_rhs
// CHECK: [[mod:%.+]] = arith.remui
// CHECK: return [[mod]]
func.func @non_const_rhs() -> i8 {
  %c64 = arith.constant 64 : i8
  %val = test.with_bounds < umin = 0 : ui8, umax = 2 : ui8, smin = 0 : si8, smax = 2 : si8 > : i8
  %rhs = test.with_bounds < umin = 63 : ui8, umax = 64 : ui8, smin = 63 : si8, smax = 64 : si8 > : i8
  %mod = arith.remui %val, %rhs : i8
  return %mod : i8
}

// -----

// CHECK-LABEL: func @wraps
// CHECK: [[mod:%.+]] = arith.remsi
// CHECK: return [[mod]]
func.func @wraps() -> i8 {
  %c64 = arith.constant 64 : i8
  %val = test.with_bounds < umin = 63 : ui8, umax = 65 : ui8, smin = 63 : si8, smax = 65 : si8 > : i8
  %mod = arith.remsi %val, %c64 : i8
  return %mod : i8
}

// -----

// CHECK-LABEL: @analysis_crash
func.func @analysis_crash(%arg0: i32, %arg1: tensor<128xi1>) -> tensor<128xi64> {
  %c0_i32 = arith.constant 0 : i32
  %cst = arith.constant dense<-1> : tensor<128xi32>
  %splat = tensor.splat %arg0 : tensor<128xi32>
  %0 = scf.for %arg2 = %c0_i32 to %arg0 step %arg0 iter_args(%arg3 = %splat) -> (tensor<128xi32>)  : i32 {
    scf.yield %arg3 : tensor<128xi32>
  }
  %1 = arith.select %arg1, %0#0, %cst : tensor<128xi1>, tensor<128xi32>
  // Make sure the analysis doesn't crash when materializing the range as a tensor constant.
  %2 = arith.extsi %1 : tensor<128xi32> to tensor<128xi64>
  return %2 : tensor<128xi64>
}

// -----

// Regression test: block args whose values come from multiple predecessors
// (some of which are dead) must not be incorrectly replaced with a constant
// from a different block arg whose storage was freed by dead-arg elimination
// between pattern applications. Here %result depends on %cond and must not be
// replaced. (https://github.com/llvm/llvm-project/issues/137281)

// CHECK-LABEL: func @no_miscompile_block_arg_address_reuse
// CHECK: cf.cond_br %[[COND:.*]], ^bb5, ^bb6
// CHECK: ^bb7([[RESULT:%.*]]: i64):
// CHECK-NEXT: vector.print [[RESULT]] : i64
func.func @no_miscompile_block_arg_address_reuse(%cond: i1) {
  %false = arith.constant false
  %c4 = arith.constant 4 : i64
  %c99 = arith.constant 99 : i64
  cf.cond_br %false, ^bb1, ^bb2
^bb1:
  cf.br ^bb3(%c4, %c99 : i64, i64)
^bb2:
  cf.br ^bb3(%c4, %c99 : i64, i64)
^bb3(%a: i64, %b: i64):
  "test.use"(%a) : (i64) -> ()
  cf.br ^bb4
^bb4:
  cf.cond_br %cond, ^bb5, ^bb6
^bb5:
  %c333 = arith.constant 333 : i64
  cf.br ^bb7(%c333 : i64)
^bb6:
  %c444 = arith.constant 444 : i64
  cf.br ^bb7(%c444 : i64)
^bb7(%result: i64):
  vector.print %result : i64
  return
}

// -----

// CHECK-LABEL:   func.func @dense_resource_branch(
// CHECK-SAME:      %[[ARG0:.*]]: i1) -> vector<4xi32> {
// CHECK:           %[[CONSTANT_0:.*]] = arith.constant dense_resource<blob1> : vector<4xi32>
// CHECK:           %[[CONSTANT_1:.*]] = arith.constant dense<5> : vector<4xi32>
// CHECK:           %[[IF_0:.*]] = scf.if %[[ARG0]] -> (vector<4xi32>) {
// CHECK:             scf.yield %[[CONSTANT_0]] : vector<4xi32>
// CHECK:           } else {
// CHECK:             scf.yield %[[CONSTANT_1]] : vector<4xi32>
// CHECK:           }
// CHECK:           return %[[IF_0]] : vector<4xi32>
// CHECK:         }
func.func @dense_resource_branch(%condition: i1) -> vector<4xi32> {
  %resource = arith.constant dense_resource<blob1> : vector<4xi32>
  %five = arith.constant dense<5> : vector<4xi32>
  %result = scf.if %condition -> vector<4xi32> {
    scf.yield %resource : vector<4xi32>
  } else {
    scf.yield %five : vector<4xi32>
  }
  return %result : vector<4xi32>
}

{-#
  dialect_resources: {
    builtin: {
      blob1: "0x04000000010000000200000003000000FFFFFFFF"
    }
  }
#-}

// -----

// CHECK-LABEL: func.func @infer_nneg_extui
// CHECK: arith.extui %{{[^ ]+}} nneg {test.marker} : i32 to i64
// CHECK: arith.extui %{{[^ ]+}} nneg : vector<4xi32> to vector<4xi64>
// CHECK: arith.extui %{{[^ ]+}} nneg : tensor<4xi32> to tensor<4xi64>
// CHECK: arith.extui %{{[^ ]+}} nneg : i32 to i64
func.func @infer_nneg_extui(%arg0: i32, %v: vector<4xi32>, %t: tensor<4xi32>)
    -> (i64, vector<4xi64>, tensor<4xi64>, i64) {
  %c0 = arith.constant 0 : i32
  %nonneg = arith.maxsi %arg0, %c0 : i32
  %e0 = arith.extui %nonneg {test.marker} : i32 to i64

  %vcst = arith.constant dense<0x7fffffff> : vector<4xi32>
  %vnonneg = arith.minui %v, %vcst : vector<4xi32>
  %e1 = arith.extui %vnonneg : vector<4xi32> to vector<4xi64>

  %tcst = arith.constant dense<0x7fffffff> : tensor<4xi32>
  %tnonneg = arith.minui %t, %tcst : tensor<4xi32>
  %e2 = arith.extui %tnonneg : tensor<4xi32> to tensor<4xi64>

  // Already has nneg: stays unchanged and converges.
  %e3 = arith.extui %nonneg nneg : i32 to i64
  return %e0, %e1, %e2, %e3 : i64, vector<4xi64>, tensor<4xi64>, i64
}

// CHECK-LABEL: func.func @infer_nneg_extui_negative
// CHECK: arith.extui %{{[^ ]+}} : i32 to i64
// CHECK: arith.extui %{{[^ ]+}} : i32 to i64
// CHECK: arith.extui %{{[^ ]+}} : i1 to i32
func.func @infer_nneg_extui_negative(%arg0: i32, %b: i1) -> (i64, i64, i32) {
  %maybe_neg = test.with_bounds < umin = 0 : ui32, umax = 0xffffffff : ui32, smin = -1 : si32, smax = 10 : si32 > : i32
  %e0 = arith.extui %maybe_neg : i32 to i64
  %e1 = arith.extui %arg0 : i32 to i64
  %e2 = arith.extui %b : i1 to i32
  return %e0, %e1, %e2 : i64, i64, i32
}

// CHECK-LABEL: func.func @infer_nneg_uitofp
// CHECK: arith.uitofp %{{[^ ]+}} nneg : i32 to f32
// CHECK: arith.uitofp %{{[^ ]+}} nneg : vector<4xi32> to vector<4xf32>
// CHECK: arith.uitofp %{{[^ ]+}} nneg : tensor<4xi32> to tensor<4xf32>
// CHECK: arith.uitofp %{{[^ ]+}} nneg : i1 to f32
func.func @infer_nneg_uitofp(%arg0: i32, %v: vector<4xi32>, %t: tensor<4xi32>)
    -> (f32, vector<4xf32>, tensor<4xf32>, f32) {
  %c0 = arith.constant 0 : i32
  %nonneg = arith.maxsi %arg0, %c0 : i32
  %f0 = arith.uitofp %nonneg : i32 to f32

  %vcst = arith.constant dense<100> : vector<4xi32>
  %vnonneg = arith.minui %v, %vcst : vector<4xi32>
  %f1 = arith.uitofp %vnonneg : vector<4xi32> to vector<4xf32>

  %tcst = arith.constant dense<100> : tensor<4xi32>
  %tnonneg = arith.minui %t, %tcst : tensor<4xi32>
  %f2 = arith.uitofp %tnonneg : tensor<4xi32> to tensor<4xf32>

  %false = arith.constant false
  %f3 = arith.uitofp %false : i1 to f32
  return %f0, %f1, %f2, %f3 : f32, vector<4xf32>, tensor<4xf32>, f32
}

// CHECK-LABEL: func.func @infer_nneg_uitofp_negative
// CHECK: arith.uitofp %{{[^ ]+}} : i32 to f32
// CHECK: arith.uitofp %{{[^ ]+}} : i1 to f32
// CHECK: arith.uitofp %{{[^ ]+}} : i1 to f32
func.func @infer_nneg_uitofp_negative(%arg0: i32, %b: i1) -> (f32, f32, f32) {
  %f0 = arith.uitofp %arg0 : i32 to f32
  %true = arith.constant true
  %f1 = arith.uitofp %true : i1 to f32
  %f2 = arith.uitofp %b : i1 to f32
  return %f0, %f1, %f2 : f32, f32, f32
}

// index_castui must NOT get nneg (index range assumes 64-bit storage).
// CHECK-LABEL: func.func @infer_nneg_skip_index_castui
// CHECK: arith.index_castui %{{[^ ]+}} : i32 to index
// CHECK: arith.index_castui %{{[^ ]+}} : index to i64
func.func @infer_nneg_skip_index_castui(%arg0: i32) -> (index, i64) {
  %c0 = arith.constant 0 : i32
  %nonneg = arith.maxsi %arg0, %c0 : i32
  %idx = arith.index_castui %nonneg : i32 to index
  %idx_bounds = test.with_bounds < umin = 0 : index, umax = 100 : index, smin = 0 : index, smax = 100 : index > : index
  %i64 = arith.index_castui %idx_bounds : index to i64
  return %idx, %i64 : index, i64
}

// -----

// CHECK-LABEL: func.func @infer_overflow_addi
// CHECK: arith.addi %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw, nuw> : i8
// CHECK: arith.addi %{{[^ ]+}}, %{{[^ ]+}} overflow<nuw> : i8
// CHECK: arith.addi %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw> : i8
// CHECK: arith.addi %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw, nuw> : i8
// CHECK: arith.addi %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw, nuw> : vector<4xi8>
// CHECK: arith.addi %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw, nuw> : tensor<4xi8>
// CHECK: arith.addi %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw, nuw> : i1
func.func @infer_overflow_addi(%b: i1, %t0: tensor<4xi8>, %t1: tensor<4xi8>)
    -> (i8, i8, i8, i8, vector<4xi8>, tensor<4xi8>, i1) {
  %a0 = test.with_bounds < umin = 0 : ui8, umax = 60 : ui8, smin = 0 : si8, smax = 60 : si8 > : i8
  %b0 = test.with_bounds < umin = 0 : ui8, umax = 60 : ui8, smin = 0 : si8, smax = 60 : si8 > : i8
  %r0 = arith.addi %a0, %b0 : i8

  // [0, 100] + [0, 100] = [0, 200]: nuw only (overflows signed 127).
  %a1 = test.with_bounds < umin = 0 : ui8, umax = 100 : ui8, smin = 0 : si8, smax = 100 : si8 > : i8
  %b1 = test.with_bounds < umin = 0 : ui8, umax = 100 : ui8, smin = 0 : si8, smax = 100 : si8 > : i8
  %r1 = arith.addi %a1, %b1 : i8

  // [-50, 50] + [-50, 50] = [-100, 100]: nsw only (wraps unsigned).
  %a2 = test.with_bounds < umin = 0 : ui8, umax = 255 : ui8, smin = -50 : si8, smax = 50 : si8 > : i8
  %b2 = test.with_bounds < umin = 0 : ui8, umax = 255 : ui8, smin = -50 : si8, smax = 50 : si8 > : i8
  %r2 = arith.addi %a2, %b2 : i8

  // Upgrade existing partial flag (nuw -> nsw, nuw).
  %r3 = arith.addi %a0, %b0 overflow<nuw> : i8

  // Vector and tensor.
  %va = test.with_bounds < umin = 0 : ui8, umax = 50 : ui8, smin = 0 : si8, smax = 50 : si8 > : vector<4xi8>
  %vb = test.with_bounds < umin = 0 : ui8, umax = 50 : ui8, smin = 0 : si8, smax = 50 : si8 > : vector<4xi8>
  %r4 = arith.addi %va, %vb : vector<4xi8>

  %tc50 = arith.constant dense<50> : tensor<4xi8>
  %ta = arith.minui %t0, %tc50 : tensor<4xi8>
  %tb = arith.minui %t1, %tc50 : tensor<4xi8>
  %r5 = arith.addi %ta, %tb : tensor<4xi8>

  // i1: %b + false never wraps signed or unsigned.
  %false = arith.constant false
  %r6 = arith.addi %b, %false : i1

  return %r0, %r1, %r2, %r3, %r4, %r5, %r6
      : i8, i8, i8, i8, vector<4xi8>, tensor<4xi8>, i1
}

// CHECK-LABEL: func.func @infer_overflow_addi_negative
// CHECK: arith.addi %{{[^ ]+}}, %{{[^ ]+}} overflow<nuw> : i8
// CHECK: arith.addi %{{[^ ]+}}, %{{[^ ]+}} : i8
// CHECK: arith.addi %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw> : i8
// CHECK: arith.addi %{{[^ ]+}}, %{{[^ ]+}} : i1
// CHECK: arith.addi %{{[^ ]+}}, %{{[^ ]+}} : index
func.func @infer_overflow_addi_negative(%b0: i1, %b1: i1)
    -> (i8, i8, i8, i1, index) {
  // INT_MAX + 1 overflows signed, fits unsigned -> nuw only.
  %smax = test.with_bounds < umin = 0 : ui8, umax = 127 : ui8, smin = 0 : si8, smax = 127 : si8 > : i8
  %c1 = arith.constant 1 : i8
  %r0 = arith.addi %smax, %c1 : i8

  // INT_MIN + [-1, 0] overflows both signed and unsigned.
  %smin = test.with_bounds < umin = 128 : ui8, umax = 255 : ui8, smin = -128 : si8, smax = -1 : si8 > : i8
  %neg = test.with_bounds < umin = 0 : ui8, umax = 255 : ui8, smin = -1 : si8, smax = 0 : si8 > : i8
  %r1 = arith.addi %smin, %neg : i8

  // UINT_MAX ([250, 255] / [-6, -1]) + [0, 10] overflows unsigned, fits signed -> nsw only.
  %umax = test.with_bounds < umin = 250 : ui8, umax = 255 : ui8, smin = -6 : si8, smax = -1 : si8 > : i8
  %small = test.with_bounds < umin = 0 : ui8, umax = 10 : ui8, smin = 0 : si8, smax = 10 : si8 > : i8
  %r2 = arith.addi %umax, %small : i8

  // Unknown i1 + i1 overflows both signed (-1 + -1) and unsigned (1 + 1).
  %r3 = arith.addi %b0, %b1 : i1

  // index must NOT get overflow flags.
  %ia = test.with_bounds < umin = 0 : index, umax = 10 : index, smin = 0 : index, smax = 10 : index > : index
  %ib = test.with_bounds < umin = 0 : index, umax = 10 : index, smin = 0 : index, smax = 10 : index > : index
  %r4 = arith.addi %ia, %ib : index

  return %r0, %r1, %r2, %r3, %r4 : i8, i8, i8, i1, index
}

// -----

// CHECK-LABEL: func.func @infer_overflow_subi
// CHECK: arith.subi %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw, nuw> : i8
// CHECK: arith.subi %{{[^ ]+}}, %{{[^ ]+}} overflow<nuw> : i8
// CHECK: arith.subi %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw> : i8
// CHECK: arith.subi %{{[^ ]+}}, %{{[^ ]+}} : i8
// CHECK: arith.subi %{{[^ ]+}}, %{{[^ ]+}} : i1
// CHECK: arith.subi %{{[^ ]+}}, %{{[^ ]+}} : index
func.func @infer_overflow_subi(%b0: i1, %b1: i1)
    -> (i8, i8, i8, i8, i1, index) {
  // [10, 50] - [0, 10] = [0, 50]: both nsw and nuw.
  %a0 = test.with_bounds < umin = 10 : ui8, umax = 50 : ui8, smin = 10 : si8, smax = 50 : si8 > : i8
  %b0_8 = test.with_bounds < umin = 0 : ui8, umax = 10 : ui8, smin = 0 : si8, smax = 10 : si8 > : i8
  %r0 = arith.subi %a0, %b0_8 : i8

  // u=[200, 255] (s=[-56, -1]) - [100, 100]: nuw only (signed -56 - 100 = -156 wraps).
  %a1 = test.with_bounds < umin = 200 : ui8, umax = 255 : ui8, smin = -56 : si8, smax = -1 : si8 > : i8
  %c100 = arith.constant 100 : i8
  %r1 = arith.subi %a1, %c100 : i8

  // [0, 10] - [0, 10]: nsw only (unsigned 0 - 10 wraps).
  %a2 = test.with_bounds < umin = 0 : ui8, umax = 10 : ui8, smin = 0 : si8, smax = 10 : si8 > : i8
  %r2 = arith.subi %a2, %b0_8 : i8

  // [-128, 0] - [0, 1]: overflows both signed (-128 - 1) and unsigned (0 - 1).
  %a3 = test.with_bounds < umin = 0 : ui8, umax = 255 : ui8, smin = -128 : si8, smax = 0 : si8 > : i8
  %b3 = test.with_bounds < umin = 0 : ui8, umax = 1 : ui8, smin = 0 : si8, smax = 1 : si8 > : i8
  %r3 = arith.subi %a3, %b3 : i8

  // Unknown i1 - i1 wraps both signed (0 - (-1) = 1) and unsigned (0 - 1).
  %r4 = arith.subi %b0, %b1 : i1

  // index must NOT get overflow flags.
  %ia = test.with_bounds < umin = 10 : index, umax = 50 : index, smin = 10 : index, smax = 50 : index > : index
  %ib = test.with_bounds < umin = 0 : index, umax = 10 : index, smin = 0 : index, smax = 10 : index > : index
  %r5 = arith.subi %ia, %ib : index

  return %r0, %r1, %r2, %r3, %r4, %r5 : i8, i8, i8, i8, i1, index
}

// -----

// CHECK-LABEL: func.func @infer_overflow_muli
// CHECK: arith.muli %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw, nuw> : i8
// CHECK: arith.muli %{{[^ ]+}}, %{{[^ ]+}} overflow<nuw> : i8
// CHECK: arith.muli %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw> : i8
// CHECK: arith.muli %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw, nuw> : i32
// CHECK: arith.muli %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw> : i32
// CHECK: arith.muli %{{[^ ]+}}, %{{[^ ]+}} : i8
// CHECK: arith.muli %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw, nuw> : i8
// CHECK: arith.muli %{{[^ ]+}}, %{{[^ ]+}} overflow<nuw> : i1
// CHECK: arith.muli %{{[^ ]+}}, %{{[^ ]+}} : index
func.func @infer_overflow_muli(%b0: i1, %b1: i1)
    -> (i8, i8, i8, i32, i32, i8, i8, i1, index) {
  // [0, 10] * [0, 12] = [0, 120]: both nsw and nuw.
  %a0 = test.with_bounds < umin = 0 : ui8, umax = 10 : ui8, smin = 0 : si8, smax = 10 : si8 > : i8
  %b0_8 = test.with_bounds < umin = 0 : ui8, umax = 12 : ui8, smin = 0 : si8, smax = 12 : si8 > : i8
  %r0 = arith.muli %a0, %b0_8 : i8

  // [0, 15] * [0, 15] = [0, 225]: nuw only.
  %a1 = test.with_bounds < umin = 0 : ui8, umax = 15 : ui8, smin = 0 : si8, smax = 15 : si8 > : i8
  %r1 = arith.muli %a1, %a1 : i8

  // [-10, 10] * [-10, 10] = [-100, 100]: nsw only.
  %a2 = test.with_bounds < umin = 0 : ui8, umax = 255 : ui8, smin = -10 : si8, smax = 10 : si8 > : i8
  %r2 = arith.muli %a2, %a2 : i8

  // Existing nsw + non-negative operands infers nuw even though umax * umax
  // (100000000 * 256) overflows 32 bits.
  %big = test.with_bounds < umin = 0 : ui32, umax = 100000000 : ui32, smin = 0 : si32, smax = 100000000 : si32 > : i32
  %c256 = arith.constant 256 : i32
  %r3 = arith.muli %big, %c256 overflow<nsw> : i32

  // Existing nsw with possibly-negative operand must NOT infer nuw.
  %big_neg = test.with_bounds < umin = 0 : ui32, umax = 0xffffffff : ui32, smin = -1 : si32, smax = 100000000 : si32 > : i32
  %r4 = arith.muli %big_neg, %c256 overflow<nsw> : i32

  // INT_MIN * [-1, 1] overflows signed (-128 * -1 = +128) and unsigned.
  %smin = test.with_bounds < umin = 0 : ui8, umax = 255 : ui8, smin = -128 : si8, smax = 0 : si8 > : i8
  %pm1 = test.with_bounds < umin = 0 : ui8, umax = 255 : ui8, smin = -1 : si8, smax = 1 : si8 > : i8
  %r5 = arith.muli %smin, %pm1 : i8

  // INT_MIN * [0, 1] fits both signed ([-128, 0]) and unsigned ([0, 255]).
  %z1 = test.with_bounds < umin = 0 : ui8, umax = 1 : ui8, smin = 0 : si8, smax = 1 : si8 > : i8
  %r6 = arith.muli %smin, %z1 : i8

  // i1: unsigned 1 * 1 = 1 never wraps, but signed (-1) * (-1) = +1 wraps.
  %r7 = arith.muli %b0, %b1 : i1

  // index must NOT get overflow flags.
  %ia = test.with_bounds < umin = 0 : index, umax = 10 : index, smin = 0 : index, smax = 10 : index > : index
  %r8 = arith.muli %ia, %ia : index

  return %r0, %r1, %r2, %r3, %r4, %r5, %r6, %r7, %r8
      : i8, i8, i8, i32, i32, i8, i8, i1, index
}

// -----

// CHECK-LABEL: func.func @infer_overflow_shli
// CHECK: arith.shli %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw, nuw> : i8
// CHECK: arith.shli %{{[^ ]+}}, %{{[^ ]+}} overflow<nuw> : i8
// CHECK: arith.shli %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw> : i8
// CHECK: arith.shli %{{[^ ]+}}, %{{[^ ]+}} : i8
// CHECK: arith.shli %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw> : i8
// CHECK: arith.shli %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw, nuw> : i8
// CHECK: arith.shli %{{[^ ]+}}, %{{[^ ]+}} overflow<nuw> : i8
// CHECK: arith.shli %{{[^ ]+}}, %{{[^ ]+}} : i8
// CHECK: arith.shli %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw, nuw> : i8
// CHECK: arith.shli %{{[^ ]+}}, %{{[^ ]+}} overflow<nsw, nuw> : i1
// CHECK: arith.shli %{{[^ ]+}}, %{{[^ ]+}} : index
func.func @infer_overflow_shli(%unk: i8, %b0: i1, %b1: i1)
    -> (i8, i8, i8, i8, i8, i8, i8, i8, i8, i1, index) {
  %s3 = test.with_bounds < umin = 0 : ui8, umax = 3 : ui8, smin = 0 : si8, smax = 3 : si8 > : i8
  // [0, 15] << [0, 3]: max 120 -> nsw, nuw.
  %a0 = test.with_bounds < umin = 0 : ui8, umax = 15 : ui8, smin = 0 : si8, smax = 15 : si8 > : i8
  %r0 = arith.shli %a0, %s3 : i8

  // [0, 16] << [0, 3]: max 128 -> nuw only.
  %a1 = test.with_bounds < umin = 0 : ui8, umax = 16 : ui8, smin = 0 : si8, smax = 16 : si8 > : i8
  %r1 = arith.shli %a1, %s3 : i8

  // [-16, 15] << [0, 3]: [-128, 120] -> nsw only.
  %a2 = test.with_bounds < umin = 0 : ui8, umax = 255 : ui8, smin = -16 : si8, smax = 15 : si8 > : i8
  %r2 = arith.shli %a2, %s3 : i8

  // [-17, 15] << [0, 3]: -17 << 3 = -136 overflows signed -> neither.
  %a3 = test.with_bounds < umin = 0 : ui8, umax = 255 : ui8, smin = -17 : si8, smax = 15 : si8 > : i8
  %r3 = arith.shli %a3, %s3 : i8

  // [-1, 0] << [0, 7]: -1 << 7 = -128 fits signed -> nsw only.
  %a4 = test.with_bounds < umin = 0 : ui8, umax = 255 : ui8, smin = -1 : si8, smax = 0 : si8 > : i8
  %s7 = test.with_bounds < umin = 0 : ui8, umax = 7 : ui8, smin = 0 : si8, smax = 7 : si8 > : i8
  %r4 = arith.shli %a4, %s7 : i8

  // Shift by 0 never overflows even for unknown lhs -> nsw, nuw.
  %c0 = arith.constant 0 : i8
  %r5 = arith.shli %unk, %c0 : i8

  // [0, 1] << unknown: shift >= 8 is already poison; for shift <= 7, 1 << 7 = 128
  // fits unsigned -> nuw only.
  %a6 = test.with_bounds < umin = 0 : ui8, umax = 1 : ui8, smin = 0 : si8, smax = 1 : si8 > : i8
  %r6 = arith.shli %a6, %unk : i8

  // Always-poison shift (>= 8): do not infer flags.
  %c8 = arith.constant 8 : i8
  %r7 = arith.shli %a6, %c8 : i8

  // Existing nsw + non-negative operand infers nuw even for unknown shift amount.
  %a8 = test.with_bounds < umin = 0 : ui8, umax = 100 : ui8, smin = 0 : si8, smax = 100 : si8 > : i8
  %r8 = arith.shli %a8, %unk overflow<nsw> : i8

  // i1: only non-poison shift amount is 0 -> nsw, nuw.
  %r9 = arith.shli %b0, %b1 : i1

  // index must NOT get overflow flags.
  %ia = test.with_bounds < umin = 0 : index, umax = 10 : index, smin = 0 : index, smax = 10 : index > : index
  %is = test.with_bounds < umin = 0 : index, umax = 2 : index, smin = 0 : index, smax = 2 : index > : index
  %r10 = arith.shli %ia, %is : index

  return %r0, %r1, %r2, %r3, %r4, %r5, %r6, %r7, %r8, %r9, %r10
      : i8, i8, i8, i8, i8, i8, i8, i8, i8, i1, index
}

// -----

// CHECK-LABEL: func.func @infer_overflow_trunci
// CHECK: arith.trunci %{{[^ ]+}} overflow<nsw, nuw> : i32 to i8
// CHECK: arith.trunci %{{[^ ]+}} overflow<nuw> : i32 to i8
// CHECK: arith.trunci %{{[^ ]+}} overflow<nsw> : i32 to i8
// CHECK: arith.trunci %{{[^ ]+}} : i32 to i8
// CHECK: arith.trunci %{{[^ ]+}} : i32 to i8
// CHECK: arith.trunci %{{[^ ]+}} overflow<nsw, nuw> : i32 to i8
// CHECK: arith.trunci %{{[^ ]+}} overflow<nuw> : i32 to i1
// CHECK: arith.trunci %{{[^ ]+}} overflow<nsw> : i32 to i1
// CHECK: arith.trunci %{{[^ ]+}} overflow<nsw, nuw> : vector<4xi32> to vector<4xi8>
// CHECK: arith.trunci %{{[^ ]+}} overflow<nsw, nuw> : tensor<4xi32> to tensor<4xi8>
func.func @infer_overflow_trunci(%t: tensor<4xi32>)
    -> (i8, i8, i8, i8, i8, i8, i1, i1, vector<4xi8>, tensor<4xi8>) {
  // [0, 127]: fits both signed and unsigned i8.
  %a0 = test.with_bounds < umin = 0 : ui32, umax = 127 : ui32, smin = 0 : si32, smax = 127 : si32 > : i32
  %r0 = arith.trunci %a0 : i32 to i8

  // [0, 255]: nuw only.
  %a1 = test.with_bounds < umin = 0 : ui32, umax = 255 : ui32, smin = 0 : si32, smax = 255 : si32 > : i32
  %r1 = arith.trunci %a1 : i32 to i8

  // [-128, 127]: nsw only.
  %a2 = test.with_bounds < umin = 0 : ui32, umax = 0xffffffff : ui32, smin = -128 : si32, smax = 127 : si32 > : i32
  %r2 = arith.trunci %a2 : i32 to i8

  // [-129, 127]: overflows both signed and unsigned i8.
  %a3 = test.with_bounds < umin = 0 : ui32, umax = 0xffffffff : ui32, smin = -129 : si32, smax = 127 : si32 > : i32
  %r3 = arith.trunci %a3 : i32 to i8

  // [0, 256]: overflows both signed and unsigned i8.
  %a4 = test.with_bounds < umin = 0 : ui32, umax = 256 : ui32, smin = 0 : si32, smax = 256 : si32 > : i32
  %r4 = arith.trunci %a4 : i32 to i8

  // Existing nsw + non-negative operand infers nuw.
  %a5 = test.with_bounds < umin = 0 : ui32, umax = 1000 : ui32, smin = 0 : si32, smax = 1000 : si32 > : i32
  %r5 = arith.trunci %a5 overflow<nsw> : i32 to i8

  // Truncating to i1: [0, 1] -> nuw only, [-1, 0] -> nsw only.
  %a6 = test.with_bounds < umin = 0 : ui32, umax = 1 : ui32, smin = 0 : si32, smax = 1 : si32 > : i32
  %r6 = arith.trunci %a6 : i32 to i1

  %a7 = test.with_bounds < umin = 0 : ui32, umax = 0xffffffff : ui32, smin = -1 : si32, smax = 0 : si32 > : i32
  %r7 = arith.trunci %a7 : i32 to i1

  // Vector and tensor.
  %va = test.with_bounds < umin = 0 : ui32, umax = 127 : ui32, smin = 0 : si32, smax = 127 : si32 > : vector<4xi32>
  %r8 = arith.trunci %va : vector<4xi32> to vector<4xi8>

  %tc127 = arith.constant dense<127> : tensor<4xi32>
  %ta = arith.minui %t, %tc127 : tensor<4xi32>
  %r9 = arith.trunci %ta : tensor<4xi32> to tensor<4xi8>

  return %r0, %r1, %r2, %r3, %r4, %r5, %r6, %r7, %r8, %r9
      : i8, i8, i8, i8, i8, i8, i1, i1, vector<4xi8>, tensor<4xi8>
}

// -----

// Contradictory/empty ranges (e.g. from poison-producing ops) must not infer
// flags or crash.
// CHECK-LABEL: func.func @infer_flags_empty_range
// CHECK: arith.addi %{{[^ ]+}}, %{{[^ ]+}} : i8
// CHECK: arith.extui %{{[^ ]+}} : i8 to i16
func.func @infer_flags_empty_range() -> (i8, i16) {
  %c0 = arith.constant 0 : i8
  %c1 = arith.constant 1 : i8
  // Produces an empty range (umin > umax / smin > smax) due to poison.
  %poison = arith.subi %c0, %c1 overflow<nsw, nuw> : i8
  %sum = arith.addi %poison, %c1 : i8
  %ext = arith.extui %poison : i8 to i16
  return %sum, %ext : i8, i16
}
