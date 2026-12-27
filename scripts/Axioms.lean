/-
Copyright (c) 2026 Rodrigo Nogueira. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rodrigo Nogueira
-/
import Shannon1949
import Lean

/-! Fails if a declaration of the library depends on an axiom other than Lean's three standard
ones, for example through `sorry` or `native_decide`. -/

open Lean

#print axioms Shannon1949.SecrecySystem.theorem1
#print axioms Shannon1949.SecrecySystem.theorem2
#print axioms Shannon1949.SecrecySystem.theorem2_of_id_mem
#print axioms Shannon1949.SecrecySystem.theorem3
#print axioms Shannon1949.SecrecySystem.theorem4
#print axioms Shannon1949.SecrecySystem.theorem5
#print axioms Shannon1949.SecrecySystem.theorem6
#print axioms Shannon1949.SecrecySystem.theorem7_key
#print axioms Shannon1949.SecrecySystem.theorem7_message
#print axioms Shannon1949.SecrecySystem.theorem7_le
#print axioms Shannon1949.SecrecySystem.theorem8
#print axioms Shannon1949.SecrecySystem.theorem9_key
#print axioms Shannon1949.SecrecySystem.theorem9_message
#print axioms Shannon1949.SecrecySystem.theorem10_key
#print axioms Shannon1949.SecrecySystem.theorem10_message
#print axioms Shannon1949.SecrecySystem.theorem11
#print axioms Shannon1949.SecrecySystem.theorem12
#print axioms Shannon1949.SecrecySystem.theorem13
#print axioms Shannon1949.SecrecySystem.card_le_card_of_perfect
#print axioms Shannon1949.SecrecySystem.perfect_iff_latin_square
#print axioms Shannon1949.theorem2_counterexample
#print axioms Shannon1949.ncard_square

run_cmd do
  let env ← getEnv
  let allowed := [``propext, ``Classical.choice, ``Quot.sound]
  let mut n : Nat := 0
  let mut bad : Array (Name × Array Name) := #[]
  for i in [0:env.header.moduleNames.size] do
    if (`Shannon1949).isPrefixOf env.header.moduleNames[i]! then
      for c in env.header.moduleData[i]!.constNames do
        n := n + 1
        let axs ← Elab.Command.liftCoreM (collectAxioms c)
        if axs.any (!allowed.contains ·) then bad := bad.push (c, axs)
  if n == 0 then throwError "no declaration was checked"
  unless bad.isEmpty do throwError "declarations with other axioms: {bad}"
  logInfo m!"{n} declarations checked"
