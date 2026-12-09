module Proof

%default total

public export
data MyNat : Type where
  Z : MyNat
  S : MyNat -> MyNat

public export
add : MyNat -> MyNat -> MyNat
add Z y = y
add (S k) y = S (add k y)

public export
addZeroRight : (n : MyNat) -> add n Z = n
addZeroRight Z = Refl
addZeroRight (S k) = ?addZeroRight_step
