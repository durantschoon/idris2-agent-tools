A short literate Idris 2 document using bird-track code blocks.

> module Literate
>
> %default total
>
> public export
> data Bit : Type where
>   O : Bit
>   I : Bit
>
> public export
> flip : Bit -> Bit
> flip O = I
> flip I = ?flip_hole

Trailing prose after the code block.
