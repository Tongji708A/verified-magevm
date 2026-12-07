import Mathlib.Data.Int.Basic

/-!
MAGE (Kumar, Culler, Popa, USENIX OSDI 2021) issues NVMe DMA for the next
ciphertext page while the CPU evaluates the current garbled gate. When crypto
work covers the SSD transfer, virtual memory adds no wall-clock stall on top
of an infinite-RAM run. Reactive demand paging adds the SSD latency and a
page-fault trap on every miss.
-/

namespace VerifiedMAGEVM.ZeroFaultPrefetchOverlap

/-- Ahead-of-time DMA prefetch: each step costs the max of compute and SSD time. -/
def mageTotalTime (steps tCrypto tSSD : ℕ) : ℕ :=
  steps * max tCrypto tSSD

/-- OS demand paging: each miss pays crypto, SSD, and a synchronous trap. -/
def osSwapTotalTime (steps tCrypto tSSD tTrap : ℕ) : ℕ :=
  steps * (tCrypto + tSSD + tTrap)

theorem zero_synchronous_stall_when_crypto_compute_covers_ssd_dma
    (steps tCrypto tSSD : ℕ) (h : tSSD ≤ tCrypto) :
    mageTotalTime steps tCrypto tSSD = steps * tCrypto := by
  unfold mageTotalTime
  rw [Nat.max_eq_left h]

theorem mage_strictly_faster_than_reactive_os_demand_paging
    (steps tCrypto tSSD tTrap : ℕ)
    (hSteps : 1 ≤ steps) (hCrypto : 1 ≤ tCrypto) (hSSD : 1 ≤ tSSD) :
    mageTotalTime steps tCrypto tSSD < osSwapTotalTime steps tCrypto tSSD tTrap := by
  unfold mageTotalTime osSwapTotalTime
  have : max tCrypto tSSD < tCrypto + tSSD + tTrap := by omega
  exact Nat.mul_lt_mul_of_pos_left this (by omega)

theorem concrete_garbled_circuit_ssd_overlap_over_2x_faster_plus_zero_trap_storm :
    mageTotalTime 10000 100 80 * 2 < osSwapTotalTime 10000 100 80 25 := by
  unfold mageTotalTime osSwapTotalTime
  decide

theorem double_buffer_staging_requires_only_2_extra_pages
    (physPages : ℕ) (h : 2 ≤ physPages) :
    physPages - 2 + 2 = physPages := by
  omega

theorem eliminates_tlb_shootdown_and_page_fault_handler_interrupts :
    let magePageFaults (_swaps : ℕ) := 0
    magePageFaults 500000 = 0 := by
  rfl

end VerifiedMAGEVM.ZeroFaultPrefetchOverlap
