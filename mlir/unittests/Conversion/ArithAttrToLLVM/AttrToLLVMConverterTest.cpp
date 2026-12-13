//===- AttrToLLVMConverterTest.cpp - Arith/LLVM attr conversion tests -----===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "mlir/Conversion/ArithAttrToLLVM/AttrToLLVMConverter.h"
#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/LLVMIR/LLVMDialect.h"
#include "mlir/IR/MLIRContext.h"
#include "gtest/gtest.h"

#include <utility>

using namespace mlir;

namespace {
constexpr std::pair<arith::FastMathFlags, LLVM::FastmathFlags>
    kFastMathFlagCases[] = {
        {arith::FastMathFlags::none, LLVM::FastmathFlags::none},
        {arith::FastMathFlags::reassoc, LLVM::FastmathFlags::reassoc},
        {arith::FastMathFlags::nnan, LLVM::FastmathFlags::nnan},
        {arith::FastMathFlags::ninf, LLVM::FastmathFlags::ninf},
        {arith::FastMathFlags::nsz, LLVM::FastmathFlags::nsz},
        {arith::FastMathFlags::arcp, LLVM::FastmathFlags::arcp},
        {arith::FastMathFlags::contract, LLVM::FastmathFlags::contract},
        {arith::FastMathFlags::afn, LLVM::FastmathFlags::afn},
        {arith::FastMathFlags::nnan | arith::FastMathFlags::ninf,
         LLVM::FastmathFlags::nnan | LLVM::FastmathFlags::ninf},
        {arith::FastMathFlags::reassoc | arith::FastMathFlags::contract |
             arith::FastMathFlags::afn,
         LLVM::FastmathFlags::reassoc | LLVM::FastmathFlags::contract |
             LLVM::FastmathFlags::afn},
        {arith::FastMathFlags::nsz | arith::FastMathFlags::arcp |
             arith::FastMathFlags::reassoc,
         LLVM::FastmathFlags::nsz | LLVM::FastmathFlags::arcp |
             LLVM::FastmathFlags::reassoc},
        {arith::FastMathFlags::fast, LLVM::FastmathFlags::fast},
};

constexpr std::pair<arith::IntegerOverflowFlags, LLVM::IntegerOverflowFlags>
    kOverflowFlagCases[] = {
        {arith::IntegerOverflowFlags::none, LLVM::IntegerOverflowFlags::none},
        {arith::IntegerOverflowFlags::nsw, LLVM::IntegerOverflowFlags::nsw},
        {arith::IntegerOverflowFlags::nuw, LLVM::IntegerOverflowFlags::nuw},
        {arith::IntegerOverflowFlags::nsw | arith::IntegerOverflowFlags::nuw,
         LLVM::IntegerOverflowFlags::nsw | LLVM::IntegerOverflowFlags::nuw},
};

TEST(AttrToLLVMConverterTest, FastMathFlagsConversion) {
  for (auto [arithFlags, llvmFlags] : kFastMathFlagCases) {
    EXPECT_EQ(arith::convertArithFastMathFlagsToLLVM(arithFlags), llvmFlags);
    EXPECT_EQ(arith::convertLLVMFastMathFlagsToArith(llvmFlags), arithFlags);
    EXPECT_EQ(arith::convertLLVMFastMathFlagsToArith(
                  arith::convertArithFastMathFlagsToLLVM(arithFlags)),
              arithFlags);
    EXPECT_EQ(arith::convertArithFastMathFlagsToLLVM(
                  arith::convertLLVMFastMathFlagsToArith(llvmFlags)),
              llvmFlags);
  }
}

TEST(AttrToLLVMConverterTest, FastMathFlagsExhaustiveRoundTrip) {
  constexpr uint32_t kAllFastMathBits =
      static_cast<uint32_t>(arith::FastMathFlags::fast);
  static_assert(kAllFastMathBits ==
                static_cast<uint32_t>(LLVM::FastmathFlags::fast));
  for (uint32_t bits = 0; bits <= kAllFastMathBits; ++bits) {
    auto arithFlags = static_cast<arith::FastMathFlags>(bits);
    EXPECT_EQ(arith::convertLLVMFastMathFlagsToArith(
                  arith::convertArithFastMathFlagsToLLVM(arithFlags)),
              arithFlags);

    auto llvmFlags = static_cast<LLVM::FastmathFlags>(bits);
    EXPECT_EQ(arith::convertArithFastMathFlagsToLLVM(
                  arith::convertLLVMFastMathFlagsToArith(llvmFlags)),
              llvmFlags);
  }
}

TEST(AttrToLLVMConverterTest, FastMathAttrConversion) {
  MLIRContext context;
  context.loadDialect<arith::ArithDialect, LLVM::LLVMDialect>();

  for (auto [arithFlags, llvmFlags] : kFastMathFlagCases) {
    auto arithAttr = arith::FastMathFlagsAttr::get(&context, arithFlags);
    auto llvmAttr = LLVM::FastmathFlagsAttr::get(&context, llvmFlags);

    auto convertedToLLVM = arith::convertArithFastMathAttrToLLVM(arithAttr);
    EXPECT_EQ(convertedToLLVM, llvmAttr);
    EXPECT_EQ(convertedToLLVM.getValue(), llvmFlags);
    EXPECT_EQ(convertedToLLVM.getContext(), &context);

    auto convertedToArith = arith::convertLLVMFastMathAttrToArith(llvmAttr);
    EXPECT_EQ(convertedToArith, arithAttr);
    EXPECT_EQ(convertedToArith.getValue(), arithFlags);
    EXPECT_EQ(convertedToArith.getContext(), &context);

    EXPECT_EQ(arith::convertLLVMFastMathAttrToArith(convertedToLLVM),
              arithAttr);
    EXPECT_EQ(arith::convertArithFastMathAttrToLLVM(convertedToArith),
              llvmAttr);
  }
}

TEST(AttrToLLVMConverterTest, OverflowFlagsConversion) {
  for (auto [arithFlags, llvmFlags] : kOverflowFlagCases) {
    EXPECT_EQ(arith::convertArithOverflowFlagsToLLVM(arithFlags), llvmFlags);
    EXPECT_EQ(arith::convertLLVMOverflowFlagsToArith(llvmFlags), arithFlags);
    EXPECT_EQ(arith::convertLLVMOverflowFlagsToArith(
                  arith::convertArithOverflowFlagsToLLVM(arithFlags)),
              arithFlags);
    EXPECT_EQ(arith::convertArithOverflowFlagsToLLVM(
                  arith::convertLLVMOverflowFlagsToArith(llvmFlags)),
              llvmFlags);
  }
}

TEST(AttrToLLVMConverterTest, OverflowAttrConversion) {
  MLIRContext context;
  context.loadDialect<arith::ArithDialect, LLVM::LLVMDialect>();

  for (auto [arithFlags, llvmFlags] : kOverflowFlagCases) {
    auto arithAttr = arith::IntegerOverflowFlagsAttr::get(&context, arithFlags);
    auto llvmAttr = LLVM::IntegerOverflowFlagsAttr::get(&context, llvmFlags);

    auto convertedToLLVM = arith::convertArithOverflowAttrToLLVM(arithAttr);
    EXPECT_EQ(convertedToLLVM, llvmAttr);
    EXPECT_EQ(convertedToLLVM.getValue(), llvmFlags);
    EXPECT_EQ(convertedToLLVM.getContext(), &context);

    auto convertedToArith = arith::convertLLVMOverflowAttrToArith(llvmAttr);
    EXPECT_EQ(convertedToArith, arithAttr);
    EXPECT_EQ(convertedToArith.getValue(), arithFlags);
    EXPECT_EQ(convertedToArith.getContext(), &context);

    EXPECT_EQ(arith::convertLLVMOverflowAttrToArith(convertedToLLVM),
              arithAttr);
    EXPECT_EQ(arith::convertArithOverflowAttrToLLVM(convertedToArith),
              llvmAttr);
  }
}
} // namespace
