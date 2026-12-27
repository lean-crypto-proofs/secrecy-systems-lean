# Shannon's "Communication Theory of Secrecy Systems" in Lean 4

A formalization of the theorems of C. E. Shannon, *Communication Theory of Secrecy Systems*, Bell
System Technical Journal 28 (1949), pp. 656–715. Page numbers refer to that paper.

## Gaps in the paper

1. **Theorem 2 is false as stated** (p. 674): "The product of two pure ciphers which commute is
   pure." Take three letters and a cipher `T` with two equally likely keys, one that swaps the outer
   letters and one that rotates the three. `T` is pure, and it commutes with itself. But `T T` has
   four different transformations, and it is not pure: they would have to be a coset of a subgroup
   of the six permutations, and four does not divide six. This is `theorem2_counterexample` in
   [`Product.lean`](Shannon1949/Product.lean).

   The proof in the paper also moves transformations of `T` past inverses of transformations of `R`,
   which `T R = R T` does not allow. With that added as a condition, that `T` commutes with `R⁻¹`
   too, the theorem holds (`theorem2`). It also holds as stated when one key of `R` leaves every
   message as it is (`theorem2_of_id_mem`), as in the paper's usual examples, whose transformations
   form a group.

   This error was reported first in cslib-frontier, by Brandon Weeks
   ([pull request 21159](https://github.com/cslib-community/cslib-frontier/pull/21159), merged on
   23 December 2026), with essentially the same counterexample. It was found here independently, a
   few days later.
2. **The proof of Theorem 2 does not show that the keys of the product are equally likely**, which is
   part of the definition of a pure cipher. They are (`Coset.conv_uniform`).
3. **The Latin square characterization has no proof** (p. 681): perfect systems with as many keys as
   messages and cryptograms are those where exactly one key takes each message to each cryptogram,
   and all keys are equally likely. It is proved here as `perfect_iff_latin_square`.
4. **Theorem 7 needs a condition that it does not state** (p. 686): the first `N` letters of the
   cryptogram must depend only on the key and the first `N` letters of the message. The paper notes
   the problem later, for transpositions (p. 695). Here the condition is `IsPrefix`.

Apart from Theorem 2, the theorems hold as the paper means them.

## Results

| Paper | Lean | File |
|---|---|---|
| Theorem 1: the operations `T_i⁻¹ T_j` of a pure cipher form a group | `theorem1` | [`Pure.lean`](Shannon1949/Pure.lean) |
| Theorem 2, corrected, and the counterexample | `theorem2`, `theorem2_of_id_mem`, `theorem2_counterexample` | [`Product.lean`](Shannon1949/Product.lean) |
| Theorem 3: residue classes | `theorem3` | [`Pure.lean`](Shannon1949/Pure.lean) |
| Theorem 4: every key leads to the same cryptanalytic problem | `theorem4` | [`PureEquivocation.lean`](Shannon1949/PureEquivocation.lean) |
| Theorem 5: `T` is pure if and only if `T_i T_j⁻¹ T = T` | `theorem5` | [`Pure.lean`](Shannon1949/Pure.lean) |
| Theorem 6: perfect secrecy | `theorem6` | [`Secrecy.lean`](Shannon1949/Secrecy.lean) |
| At least as many keys as messages; Latin squares | `card_le_card_of_perfect`, `perfect_iff_latin_square` | [`Secrecy.lean`](Shannon1949/Secrecy.lean) |
| Theorem 7: intercepting more never increases the equivocation | `theorem7_key`, `theorem7_message`, `theorem7_le` | [`Equivocation.lean`](Shannon1949/Equivocation.lean) |
| Theorem 8: product systems | `theorem8` | [`Equivocation.lean`](Shannon1949/Equivocation.lean) |
| Theorems 9 and 10: weighted sums of systems and of languages | `theorem9_*`, `theorem10_*` | [`Equivocation.lean`](Shannon1949/Equivocation.lean) |
| `H(K) - H_E(K) ≤ D_N` in a closed system (p. 689) | `entropy_sub_equivocation_le` | [`Equivocation.lean`](Shannon1949/Equivocation.lean) |
| Theorem 11: the equivocation of the key of a pure cipher | `theorem11` | [`PureEquivocation.lean`](Shannon1949/PureEquivocation.lean) |
| Theorems 12 and 13: strongly ideal systems | `theorem12`, `theorem13` | [`Secrecy.lean`](Shannon1949/Secrecy.lean) |

## What is modelled, and what is not

- A key counts as its transformation, as on pp. 662 and 671: keys that give the same transformation
  are grouped together. "The number of keys" in Theorems 1 and 3 is the number of transformations.
- Theorems 7, 12 and 13 are stated for given lengths of text. Theorem 12 is proved for closed
  systems, where `T_i⁻¹ T_j` is defined on every message; `stronglyIdeal_iff` covers the others.
- Theorems 9 and 10 say that their bounds are the best possible. For Theorem 9 this is proved
  (`theorem9_lower_attained`, `theorem9_upper_attained_key`, `theorem9_upper_attained_message`), for
  Theorem 10 it is not.
- Not covered: the "random cipher" and the unicity distance (sections 14 and 15), which the paper
  treats by approximation, the worked example of section 13, and part III on practical secrecy.

## Related work

[cslib-frontier](https://github.com/cslib-community/cslib-frontier/tree/main/CslibFrontier/Crypto/Protocols/PerfectSecrecy)
has an earlier and broader formalization of much of the same paper, for encryption that may also be
randomized: Theorems 1, 3, 5, 6, 8 and 9, the part of Theorem 4 about messages, the counterexample to
Theorem 2, the Latin squares, the formula for the equivocation of the key, and bounds on spurious
keys and the unicity distance. For Theorem 2 it proves the case where every transformation of one
cipher commutes with every transformation of the other.

As of 27 December 2026, these are not listed there: Theorem 2 for systems that commute with each
other and with the inverse (`theorem2`, `theorem2_of_id_mem`), the part of Theorem 4 about keys, the
cases where the bounds of Theorem 9 are attained, and Theorems 10 to 13.

Perfect secrecy, the bound on the number of keys and the one-time pad are also in
[cslib](https://github.com/leanprover/cslib),
[TauCeti](https://github.com/TauCetiProject/TauCeti) and
[VCVio](https://github.com/Verified-zkEVM/VCVio).

## Build

```sh
lake exe cache get
lake build --wfail
lake env lean scripts/Axioms.lean
```

The last command fails if a declaration depends on an axiom other than `propext`,
`Classical.choice` and `Quot.sound`.

## License

Apache 2.0.
