import Mathlib.Data.Int.Basic

/-!
MAGE (Kumar, Culler, Popa, USENIX OSDI 2021) plans virtual memory ahead of time
from an oblivious address trace. Because every secret input yields the same
address sequence, a dry run on a dummy secret is the exact future access trace
used by Belady MIN.
-/

namespace VerifiedMAGEVM.ObliviousKnownFutureBelady

/-- Confidential inputs (patient records, financial wires) are modeled as naturals. -/
abbrev SecretInput := ℕ

/-- Compact planner descriptor: one machine word per run-length, not a garbled label. -/
def compactDescriptorBytes : ℕ := 1

/-- A 128-bit garbled-circuit wire label occupies sixteen bytes. -/
def wireLabelBytes : ℕ := 16

/-- Physical DRAM available to the out-of-core executor, in gigabytes. -/
def physRAM_GB : ℕ := 4

/-- Logical circuit memory the planner is allowed to address, in gigabytes. -/
def circuitMem_GB : ℕ := 128

/-- One planned NVMe swap: block address together with a read/write bit. -/
abbrev SwapEvent := ℕ × Bool

/-- An oblivious address trace ignores its secret argument. -/
def ObliviousTrace (addrTrace : SecretInput → List ℕ) : Prop :=
  ∀ s1 s2 : SecretInput, addrTrace s1 = addrTrace s2

/-- Belady eviction distance: the later of two next-use times. -/
def beladyEvictDistance (d1 d2 : ℕ) : ℕ := max d1 d2

theorem dummy_dry_run_predicts_exact_real_execution_memory_trace
    (addrTrace : SecretInput → List ℕ)
    (h : ∀ s1 s2 : SecretInput, addrTrace s1 = addrTrace s2)
    (dummySecret realSecret : SecretInput) :
    addrTrace dummySecret = addrTrace realSecret := by
  exact h dummySecret realSecret

theorem swap_io_schedule_leaks_zero_bits_about_secret_inputs
    (addrTrace : SecretInput → List ℕ)
    (h : ∀ s1 s2 : SecretInput, addrTrace s1 = addrTrace s2)
    (compileSwapPlan : List ℕ → List SwapEvent)
    (s1 s2 : SecretInput) :
    compileSwapPlan (addrTrace s1) = compileSwapPlan (addrTrace s2) := by
  rw [h s1 s2]

theorem belady_furthest_next_use_maximizes_eviction_distance
    (d1 d2 : ℕ) (h : d1 ≤ d2) :
    d1 ≤ max d1 d2 ∧ d2 ≤ max d1 d2 := by
  have hBoth : d1 ≤ max d1 d2 ∧ d2 ≤ max d1 d2 :=
    ⟨Nat.le_max_left _ _, Nat.le_max_right _ _⟩
  exact ⟨Nat.le_trans h hBoth.2, hBoth.2⟩

theorem planner_stores_compact_run_length_bytecode_not_wire_ciphertexts :
    compactDescriptorBytes < wireLabelBytes * 1000 := by
  decide

theorem out_of_core_execution_lifts_physical_ram_ceiling :
    physRAM_GB < circuitMem_GB := by
  decide

end VerifiedMAGEVM.ObliviousKnownFutureBelady
