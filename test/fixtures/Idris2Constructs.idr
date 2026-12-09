module Idris2Constructs

import Data.Vect

%default total

public export
data MyVect : Nat -> Type -> Type where
  VNil : MyVect Z a
  VCons : a -> MyVect k a -> MyVect (S k) a

public export
interface Printable a where
  render : a -> String

public export
data Color = Red | Green | Blue

public export
[MyPrintable] Printable Color where
  render = \case
    Red => "red"
    Green => "green"
    Blue => "blue"

public export
record Counter where
  constructor MkCounter
  count : Nat

public export
bump : Counter -> Counter
bump c = { count $= S } c

public export
useLinear : (0 a : Type) -> (1 x : a) -> a
useLinear _ x = x

public export
plusZeroRight : (n : Nat) -> n + 0 = n
plusZeroRight Z = Refl
plusZeroRight (S k) = rewrite plusZeroRight k in Refl

public export
parityCheck : (n : Nat) -> String
parityCheck n with (n == 0) proof eq
  parityCheck n | True = "zero"
  parityCheck n | False = ?nonzero_hole

mutual
  evenNat : Nat -> Bool
  evenNat Z = True
  evenNat (S k) = oddNat k

  oddNat : Nat -> Bool
  oddNat Z = False
  oddNat (S k) = evenNat k

namespace Helpers
  export
  describePair : (Nat, Nat) -> String
  describePair p =
    let (x, y) = p in
    case x of
      Z => "starts-zero"
      (S _) => "starts-pos"
