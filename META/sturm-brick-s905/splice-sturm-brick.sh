#!/usr/bin/env bash
# Splice the compiled Sturm brick (polynomial route, Z_all.lean lines 4-848) into
# FiniteDimSpectral.lean after the s904 assert_pure_kernel block (line 1711) and move the two
# open theorems (docstrings 1106-1144 and 1146-1174) below it with one-line bodies.
# Usage: splice-sturm-brick.sh <FiniteDimSpectral.lean> <Z_all.lean> <out.lean>
# Line numbers are those of commit 1df553bf3 (identical to main at s904 close); re-derive with
#   grep -n "^  sorry" ; grep -n "^/-! ### The bisection decomposition" ; grep -n "^assert_pure_kernel bisectNth_converges_to_ith_of_sturm"
set -e
F=$1; Z=$2; OUT=$3
{
  sed -n 1,1105p "$F"
  sed -n 1176,1711p "$F"
  echo
  echo "/-! ### The Sturm count for unreduced tridiagonal matrices (brick (i)) -/"
  echo "section SturmBrick"
  echo "open Polynomial"
  echo
  sed -n 4,848p "$Z"
  echo
  echo "end SturmBrick"
  echo
  sed -n 1106,1143p "$F" | sed "\$ s/ := by\$/ :=/"
  echo "  bisectLimit_is_eigenvalue_of_sturm H hn i (sturm_count_of_unreducedTridiagonal H htri)"
  echo
  sed -n 1146,1173p "$F" | sed "\$ s/ := by\$/ :=/"
  echo "  bisectNth_converges_to_ith_of_sturm H hn i eigenvalues_sorted hsorted hspec hcount"
  echo "    (sturm_count_of_unreducedTridiagonal H htri)"
  echo
  echo "assert_no_sorry sturm_count_of_unreducedTridiagonal"
  echo "assert_no_sorry bisectLimit_is_eigenvalue"
  echo "assert_no_sorry bisectNth_converges_to_ith"
  echo "assert_pure_kernel sturm_count_of_unreducedTridiagonal"
  echo "assert_pure_kernel bisectLimit_is_eigenvalue"
  echo "assert_pure_kernel bisectNth_converges_to_ith"
  echo "#print axioms bisectNth_converges_to_ith"
  echo
  sed -n "1712,\$p" "$F"
} > "$OUT"
