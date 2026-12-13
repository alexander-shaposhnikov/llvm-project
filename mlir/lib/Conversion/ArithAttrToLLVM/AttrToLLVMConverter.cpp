//===- AttrToLLVMConverter.cpp - Arith attributes conversion to LLVM ------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "mlir/Conversion/ArithAttrToLLVM/AttrToLLVMConverter.h"

using namespace mlir;

static constexpr std::pair<arith::FastMathFlags, LLVM::FastmathFlags>
    kFastMathFlagMapping[] = {
        {arith::FastMathFlags::nnan, LLVM::FastmathFlags::nnan},
        {arith::FastMathFlags::ninf, LLVM::FastmathFlags::ninf},
        {arith::FastMathFlags::nsz, LLVM::FastmathFlags::nsz},
        {arith::FastMathFlags::arcp, LLVM::FastmathFlags::arcp},
        {arith::FastMathFlags::contract, LLVM::FastmathFlags::contract},
        {arith::FastMathFlags::afn, LLVM::FastmathFlags::afn},
        {arith::FastMathFlags::reassoc, LLVM::FastmathFlags::reassoc}};

static constexpr std::pair<arith::IntegerOverflowFlags,
                           LLVM::IntegerOverflowFlags>
    kOverflowFlagMapping[] = {
        {arith::IntegerOverflowFlags::nsw, LLVM::IntegerOverflowFlags::nsw},
        {arith::IntegerOverflowFlags::nuw, LLVM::IntegerOverflowFlags::nuw}};

LLVM::FastmathFlags
mlir::arith::convertArithFastMathFlagsToLLVM(arith::FastMathFlags arithFMF) {
  LLVM::FastmathFlags llvmFMF{};
  for (auto [arithFlag, llvmFlag] : kFastMathFlagMapping) {
    if (bitEnumContainsAny(arithFMF, arithFlag))
      llvmFMF = llvmFMF | llvmFlag;
  }
  return llvmFMF;
}

arith::FastMathFlags
mlir::arith::convertLLVMFastMathFlagsToArith(LLVM::FastmathFlags llvmFMF) {
  arith::FastMathFlags arithFMF{};
  for (auto [arithFlag, llvmFlag] : kFastMathFlagMapping) {
    if (bitEnumContainsAny(llvmFMF, llvmFlag))
      arithFMF = arithFMF | arithFlag;
  }
  return arithFMF;
}

LLVM::FastmathFlagsAttr
mlir::arith::convertArithFastMathAttrToLLVM(arith::FastMathFlagsAttr fmfAttr) {
  assert(fmfAttr && "Expecting valid attribute");
  return LLVM::FastmathFlagsAttr::get(
      fmfAttr.getContext(),
      convertArithFastMathFlagsToLLVM(fmfAttr.getValue()));
}

arith::FastMathFlagsAttr
mlir::arith::convertLLVMFastMathAttrToArith(LLVM::FastmathFlagsAttr fmfAttr) {
  assert(fmfAttr && "Expecting valid attribute");
  return arith::FastMathFlagsAttr::get(
      fmfAttr.getContext(),
      convertLLVMFastMathFlagsToArith(fmfAttr.getValue()));
}

LLVM::IntegerOverflowFlags mlir::arith::convertArithOverflowFlagsToLLVM(
    arith::IntegerOverflowFlags arithFlags) {
  LLVM::IntegerOverflowFlags llvmFlags{};
  for (auto [arithFlag, llvmFlag] : kOverflowFlagMapping) {
    if (bitEnumContainsAny(arithFlags, arithFlag))
      llvmFlags = llvmFlags | llvmFlag;
  }
  return llvmFlags;
}

arith::IntegerOverflowFlags mlir::arith::convertLLVMOverflowFlagsToArith(
    LLVM::IntegerOverflowFlags llvmFlags) {
  arith::IntegerOverflowFlags arithFlags{};
  for (auto [arithFlag, llvmFlag] : kOverflowFlagMapping) {
    if (bitEnumContainsAny(llvmFlags, llvmFlag))
      arithFlags = arithFlags | arithFlag;
  }
  return arithFlags;
}

LLVM::IntegerOverflowFlagsAttr mlir::arith::convertArithOverflowAttrToLLVM(
    arith::IntegerOverflowFlagsAttr overflowAttr) {
  assert(overflowAttr && "Expecting valid attribute");
  return LLVM::IntegerOverflowFlagsAttr::get(
      overflowAttr.getContext(),
      convertArithOverflowFlagsToLLVM(overflowAttr.getValue()));
}

arith::IntegerOverflowFlagsAttr mlir::arith::convertLLVMOverflowAttrToArith(
    LLVM::IntegerOverflowFlagsAttr overflowAttr) {
  assert(overflowAttr && "Expecting valid attribute");
  return arith::IntegerOverflowFlagsAttr::get(
      overflowAttr.getContext(),
      convertLLVMOverflowFlagsToArith(overflowAttr.getValue()));
}

LLVM::RoundingMode
mlir::arith::convertArithRoundingModeToLLVM(arith::RoundingMode roundingMode) {
  switch (roundingMode) {
  case arith::RoundingMode::downward:
    return LLVM::RoundingMode::TowardNegative;
  case arith::RoundingMode::to_nearest_away:
    return LLVM::RoundingMode::NearestTiesToAway;
  case arith::RoundingMode::to_nearest_even:
    return LLVM::RoundingMode::NearestTiesToEven;
  case arith::RoundingMode::toward_zero:
    return LLVM::RoundingMode::TowardZero;
  case arith::RoundingMode::upward:
    return LLVM::RoundingMode::TowardPositive;
  }
  llvm_unreachable("Unhandled rounding mode");
}

LLVM::RoundingModeAttr mlir::arith::convertArithRoundingModeAttrToLLVM(
    arith::RoundingModeAttr roundingModeAttr) {
  assert(roundingModeAttr && "Expecting valid attribute");
  return LLVM::RoundingModeAttr::get(
      roundingModeAttr.getContext(),
      convertArithRoundingModeToLLVM(roundingModeAttr.getValue()));
}

LLVM::FPExceptionBehaviorAttr
mlir::arith::getLLVMDefaultFPExceptionBehavior(MLIRContext &context) {
  return LLVM::FPExceptionBehaviorAttr::get(&context,
                                            LLVM::FPExceptionBehavior::Ignore);
}
