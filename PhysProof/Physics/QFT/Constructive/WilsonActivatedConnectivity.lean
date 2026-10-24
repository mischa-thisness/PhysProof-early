import PhysProof.Physics.QFT.Constructive.WilsonActivatedMeasure
import PhysProof.Physics.QFT.Constructive.WilsonPlaquettePaths
import Mathlib.Logic.Relation

set_option autoImplicit false

/-!
# Actual activated-link clusters and simple plaquette paths

An activation mark is the existing finite subset of actual oriented torus
plaquettes. A link step crosses one marked plaquette, and link reachability
is its reflexive-transitive closure. Reflexivity retains the starting links,
including isolated links and direct overlap of observable supports.

A support connection is exactly direct overlap or an active simple path in
the existing plaquette graph. The path's distinct tuple support has one more
plaquette than its graph length. Clusters are the least link sets containing
the source support and closed under crossing active plaquettes; an active
plaquette is wholly inside a cluster or disjoint from it.

These are combinatorial statements. No probability union bound, distance
estimate, swap invariance, covariance comparison, correlation decay,
continuum limit or mass gap is proved here. In particular, a stationary
plaquette path has one activated plaquette, whereas direct support overlap
requires no activated plaquette.
-/

namespace PhysProof.WilsonActivatedConnectivity

open LatticeRectangle WilsonPlaquetteGraph WilsonPlaquettePaths WilsonGibbs
open scoped BigOperators

variable {d L : ℕ} [NeZero L]

/-- The existing activation mark contains this actual plaquette tuple. -/
def Active (C : Activation (torusPlaquettes d L)) (p : TorusPlaq d L) : Prop :=
  plaqTuple p ∈ C.val

/-- Two links can cross one active plaquette; equal links are allowed. -/
def LinkStep (C : Activation (torusPlaquettes d L)) (e f : Edge d L) : Prop :=
  ∃ p : TorusPlaq d L, Active C p ∧ e ∈ plaqEdges p ∧ f ∈ plaqEdges p

/-- Reflexive reachability retains isolated starting links. -/
def LinkReach (C : Activation (torusPlaquettes d L)) : Edge d L → Edge d L → Prop :=
  Relation.ReflTransGen (LinkStep C)

/-- All links reachable from a finite source support, including that support. -/
def Cluster (C : Activation (torusPlaquettes d L)) (S : Finset (Edge d L)) :
    Set (Edge d L) :=
  {f | ∃ e ∈ S, LinkReach C e f}

/-- The supports share a link component of the active plaquette system. -/
def Connected (C : Activation (torusPlaquettes d L)) (S T : Finset (Edge d L)) : Prop :=
  ∃ e ∈ S, ∃ f ∈ T, LinkReach C e f

/-- Actual plaquettes incident to at least one link in a support. -/
def touching (S : Finset (Edge d L)) : Finset (TorusPlaq d L) :=
  S.biUnion plaqsThrough

#check @LinkReach
#check @Cluster
#check @Connected

@[simp] theorem mem_touching {S : Finset (Edge d L)} {p : TorusPlaq d L} :
    p ∈ touching S ↔ ∃ e ∈ S, e ∈ plaqEdges p := by
  simp [touching, mem_plaqsThrough]

/-- The endpoint incidence bound counts each starting plaquette at most once. -/
theorem card_touching_le (S : Finset (Edge d L)) :
    (touching S).card ≤ S.card * (2 * (d - 1)) := by
  calc
    (touching S).card ≤ ∑ e ∈ S, (plaqsThrough e).card := Finset.card_biUnion_le
    _ ≤ ∑ _e ∈ S, 2 * (d - 1) :=
      Finset.sum_le_sum fun e _ => card_plaqsThrough_le e
    _ = S.card * (2 * (d - 1)) := by simp

@[refl] theorem linkReach_refl (C : Activation (torusPlaquettes d L)) (e : Edge d L) :
    LinkReach C e e := .refl

@[trans] theorem linkReach_trans {C : Activation (torusPlaquettes d L)}
    {e f g : Edge d L} (hef : LinkReach C e f) (hfg : LinkReach C f g) :
    LinkReach C e g := hef.trans hfg

/-- Every active plaquette joins every pair of its actual links. -/
theorem linkReach_of_active {C : Activation (torusPlaquettes d L)} {p : TorusPlaq d L}
    (hp : Active C p) {e f : Edge d L} (he : e ∈ plaqEdges p) (hf : f ∈ plaqEdges p) :
    LinkReach C e f := .single ⟨p, hp, he, hf⟩

/-- The source links remain in the cluster even when no plaquette is active. -/
theorem source_subset_cluster (C : Activation (torusPlaquettes d L))
    (S : Finset (Edge d L)) : (S : Set (Edge d L)) ⊆ Cluster C S := by
  intro e he
  exact ⟨e, he, .refl⟩

/-- A link set is closed when touching an active plaquette includes all its links. -/
def PlaquetteClosed (C : Activation (torusPlaquettes d L)) (B : Set (Edge d L)) : Prop :=
  ∀ p, Active C p → ∀ e ∈ plaqEdges p, e ∈ B → ∀ f ∈ plaqEdges p, f ∈ B

/-- A cluster is closed under every actual active plaquette. -/
theorem cluster_closed (C : Activation (torusPlaquettes d L)) (S : Finset (Edge d L)) :
    PlaquetteClosed C (Cluster C S) := by
  intro p hp e hep he f hfp
  obtain ⟨s, hs, hse⟩ := he
  exact ⟨s, hs, hse.trans (.single ⟨p, hp, hep, hfp⟩)⟩

/-- Reachability constructs the least closed link set containing the source. -/
theorem cluster_least {C : Activation (torusPlaquettes d L)} {S : Finset (Edge d L)}
    {B : Set (Edge d L)} (hS : (S : Set (Edge d L)) ⊆ B) (hB : PlaquetteClosed C B) :
    Cluster C S ⊆ B := by
  rintro f ⟨e, he, hreach⟩
  induction hreach with
  | refl => exact hS he
  | tail _ hstep ih =>
    obtain ⟨p, hp, hfirst, hlast⟩ := hstep
    exact hB p hp _ hfirst ih _ hlast

/-- Active plaquettes cannot straddle a cluster boundary. -/
theorem active_wholly_inside_or_disjoint (C : Activation (torusPlaquettes d L))
    (S : Finset (Edge d L)) {p : TorusPlaq d L} (hp : Active C p) :
    (plaqEdges p : Set (Edge d L)) ⊆ Cluster C S ∨
      Disjoint (plaqEdges p : Set (Edge d L)) (Cluster C S) := by
  classical
  by_cases h : ∃ e ∈ plaqEdges p, e ∈ Cluster C S
  · obtain ⟨e, hep, he⟩ := h
    exact Or.inl (fun f hf => cluster_closed C S p hp e hep he f hf)
  · exact Or.inr (Set.disjoint_left.mpr fun e hep he => h ⟨e, hep, he⟩)

/-- Meeting the target support is exactly connection to that support. -/
theorem connected_iff_cluster_inter (C : Activation (torusPlaquettes d L))
    (S T : Finset (Edge d L)) :
    Connected C S T ↔ (Cluster C S ∩ (T : Set (Edge d L))).Nonempty := by
  constructor
  · rintro ⟨e, he, f, hf, hef⟩
    exact ⟨f, ⟨e, he, hef⟩, hf⟩
  · rintro ⟨f, ⟨e, he, hef⟩, hf⟩
    exact ⟨e, he, f, hf, hef⟩

/-- Direct overlap needs no active plaquette. -/
theorem connected_of_overlap (C : Activation (torusPlaquettes d L))
    {S T : Finset (Edge d L)} (h : (S ∩ T).Nonempty) : Connected C S T := by
  obtain ⟨e, he⟩ := h
  exact ⟨e, (Finset.mem_inter.mp he).1, e, (Finset.mem_inter.mp he).2, .refl⟩

/-- A link derivation either stays at its starting link or follows active plaquettes. -/
private theorem linkReach_eq_or_walk {C : Activation (torusPlaquettes d L)}
    {e f : Edge d L} (h : LinkReach C e f) :
    e = f ∨ ∃ p q : TorusPlaq d L, ∃ w : (plaqGraph d L).Walk p q,
      e ∈ plaqEdges p ∧ f ∈ plaqEdges q ∧ ∀ r ∈ w.support, Active C r := by
  induction h with
  | refl => exact Or.inl rfl
  | @tail b c _ hstep ih =>
    obtain ⟨r, hr, hbr, hcr⟩ := hstep
    rcases ih with hab | ⟨p, q, w, hep, hbq, hw⟩
    · subst b
      refine Or.inr ⟨r, r, .nil, hbr, hcr, ?_⟩
      intro z hz
      have hz' : z = r := by simpa using hz
      subst z
      exact hr
    · by_cases hqr : q = r
      · subst r
        exact Or.inr ⟨p, q, w, hep, hcr, hw⟩
      · have hqr' : (plaqGraph d L).Adj q r := ⟨hqr, b, hbq, hbr⟩
        refine Or.inr ⟨p, r, w.concat hqr', hep, hcr, ?_⟩
        intro z hz
        rw [SimpleGraph.Walk.support_concat, List.mem_append, List.mem_singleton] at hz
        rcases hz with hz | rfl
        · exact hw z hz
        · exact hr

/-- An active plaquette walk joins any links incident to its endpoints. -/
private theorem linkReach_of_walk (C : Activation (torusPlaquettes d L))
    {p q : TorusPlaq d L} (w : (plaqGraph d L).Walk p q) :
    (∀ r ∈ w.support, Active C r) →
      ∀ e f, e ∈ plaqEdges p → f ∈ plaqEdges q → LinkReach C e f := by
  induction w with
  | nil =>
    intro hw e f he hf
    exact linkReach_of_active (hw _ (by simp)) he hf
  | @cons p r q hpr w ih =>
    intro hw e f he hf
    obtain ⟨g, hgp, hgr⟩ := hpr.2
    have hp : Active C p := hw p (by simp)
    have htail : ∀ z ∈ w.support, Active C z := by
      intro z hz
      exact hw z (by simp [hz])
    exact (linkReach_of_active hp he hgp).trans (ih htail g f hgr hf)

/-- Connection means direct support overlap or an actual active simple plaquette path. -/
theorem connected_iff_active_path (C : Activation (torusPlaquettes d L))
    (S T : Finset (Edge d L)) :
    Connected C S T ↔ (S ∩ T).Nonempty ∨
      ∃ p ∈ touching S, ∃ q ∈ touching T, ∃ w : (plaqGraph d L).Walk p q,
        w.IsPath ∧ w.support.toFinset.image plaqTuple ⊆ C.val := by
  constructor
  · rintro ⟨e, he, f, hf, hef⟩
    rcases linkReach_eq_or_walk hef with heq | ⟨p, q, w, hep, hfq, hw⟩
    · subst f
      exact Or.inl ⟨e, Finset.mem_inter.mpr ⟨he, hf⟩⟩
    · refine Or.inr ⟨p, mem_touching.mpr ⟨e, he, hep⟩,
        q, mem_touching.mpr ⟨f, hf, hfq⟩, w.toPath.val, w.toPath.property, ?_⟩
      intro t ht
      obtain ⟨r, hr, rfl⟩ := Finset.mem_image.mp ht
      exact hw r (w.support_toPath_subset (List.mem_toFinset.mp hr))
  · rintro (hover | ⟨p, hp, q, hq, w, _, hw⟩)
    · exact connected_of_overlap C hover
    · obtain ⟨e, he, hep⟩ := mem_touching.mp hp
      obtain ⟨f, hf, hfq⟩ := mem_touching.mp hq
      refine ⟨e, he, f, hf, linkReach_of_walk C w ?_ e f hep hfq⟩
      intro r hr
      exact hw (Finset.mem_image_of_mem _ (List.mem_toFinset.mpr hr))

/-- For disjoint supports the witness prescribes `length+1` distinct active tuples. -/
theorem connected_disjoint_has_prescribed_path {C : Activation (torusPlaquettes d L)}
    {S T : Finset (Edge d L)} (hST : Disjoint S T) (h : Connected C S T) :
    ∃ p ∈ touching S, ∃ q ∈ touching T, ∃ w : (plaqGraph d L).Walk p q,
      w.IsPath ∧ w.support.toFinset.image plaqTuple ⊆ C.val ∧
        (w.support.toFinset.image plaqTuple).card = w.length + 1 := by
  rcases (connected_iff_active_path C S T).mp h with hover | ⟨p, hp, q, hq, w, hw, hactive⟩
  · obtain ⟨e, he⟩ := hover
    exact False.elim (Finset.disjoint_left.mp hST
      (Finset.mem_inter.mp he).1 (Finset.mem_inter.mp he).2)
  · exact ⟨p, hp, q, hq, w, hw, hactive, torus_path_tuple_card w hw⟩

/-! ## Boundary controls -/

@[simp] theorem cluster_empty_source (C : Activation (torusPlaquettes d L)) :
    Cluster C ∅ = ∅ := by
  ext e
  simp [Cluster]

@[simp] theorem not_connected_empty_left (C : Activation (torusPlaquettes d L))
    (T : Finset (Edge d L)) : ¬ Connected C ∅ T := by
  simp [Connected]

@[simp] theorem not_connected_empty_right (C : Activation (torusPlaquettes d L))
    (S : Finset (Edge d L)) : ¬ Connected C S ∅ := by
  simp [Connected]

/-- No active plaquette at the starting link means only that link is reachable. -/
theorem linkReach_iff_eq_of_isolated {C : Activation (torusPlaquettes d L)}
    {e f : Edge d L} (hiso : ∀ p, Active C p → e ∉ plaqEdges p) :
    LinkReach C e f ↔ e = f := by
  constructor
  · intro h
    rcases Relation.ReflTransGen.cases_head h with heq | ⟨g, hstep, _⟩
    · exact heq
    · obtain ⟨p, hp, hep, _⟩ := hstep
      exact False.elim (hiso p hp hep)
  · rintro rfl
    exact .refl

/-- An empty mark preserves equality of links and adds no other connection. -/
@[simp] theorem linkReach_empty_iff {e f : Edge d L} :
    LinkReach (emptyActivation (torusPlaquettes d L)) e f ↔ e = f := by
  apply linkReach_iff_eq_of_isolated
  intro p hp
  simp [Active, emptyActivation] at hp

/-- At the empty mark, support connection is exactly direct support overlap. -/
@[simp] theorem connected_empty_iff (S T : Finset (Edge d L)) :
    Connected (emptyActivation (torusPlaquettes d L)) S T ↔ (S ∩ T).Nonempty := by
  constructor
  · rintro ⟨e, he, f, hf, hef⟩
    have heq := linkReach_empty_iff.mp hef
    subst f
    exact ⟨e, Finset.mem_inter.mpr ⟨he, hf⟩⟩
  · exact connected_of_overlap _

/-- Empty activation leaves precisely the source support as its cluster. -/
@[simp] theorem cluster_empty_mark (S : Finset (Edge d L)) :
    Cluster (emptyActivation (torusPlaquettes d L)) S = (S : Set (Edge d L)) := by
  ext f
  simp [Cluster]

/-- A concrete one-plaquette mark uses the existing activation subtype. -/
def singletonActivation (p : TorusPlaq d L) : Activation (torusPlaquettes d L) :=
  ⟨{plaqTuple p}, Finset.mem_powerset.mpr (Finset.singleton_subset_iff.mpr
    ((mem_torusPlaquettes (plaqTuple p)).mpr ⟨p, rfl⟩))⟩

@[simp] theorem active_singleton_iff (p q : TorusPlaq d L) :
    Active (singletonActivation p) q ↔ q = p := by
  change plaqTuple q ∈ ({plaqTuple p} : Finset _) ↔ q = p
  rw [Finset.mem_singleton]
  exact (plaqTuple_injective d L).eq_iff

/-- One active plaquette connects any two of its links, including distinct links. -/
theorem singleton_plaquette_connects (p : TorusPlaq d L) {e f : Edge d L}
    (he : e ∈ plaqEdges p) (hf : f ∈ plaqEdges p) :
    Connected (singletonActivation p) {e} {f} := by
  exact ⟨e, Finset.mem_singleton_self _, f, Finset.mem_singleton_self _,
    linkReach_of_active ((active_singleton_iff p p).mpr rfl) he hf⟩

/-- A stationary path charges one distinct active plaquette, not zero. -/
theorem singleton_zero_length_path (p : TorusPlaq d L) :
    ∃ w : (plaqGraph d L).Walk p p, w.IsPath ∧ w.length = 0 ∧
      w.support.toFinset.image plaqTuple ⊆ (singletonActivation p).val ∧
      (w.support.toFinset.image plaqTuple).card = 1 := by
  refine ⟨.nil, SimpleGraph.Walk.IsPath.nil, rfl, ?_, ?_⟩ <;> simp [singletonActivation]

/-- The sole plaquette on a one-site two-dimensional periodic lattice. -/
def oneSitePlaq : TorusPlaq 2 1 := (![0, 0], plane01)

/-- Periodic wrapping merges the four tuple entries into two distinct links. -/
theorem oneSitePlaq_card_edges : (plaqEdges oneSitePlaq).card = 2 := by decide

/-- The two distinct links on that plaquette connect with a single active mark. -/
theorem oneSitePlaq_connects :
    Connected (singletonActivation oneSitePlaq)
      {(![0, 0], 0)} {(![0, 0], 1)} := by
  apply singleton_plaquette_connects <;> decide

example : Disjoint ({(![0, 0], 0)} : Finset (Edge 2 1)) {(![0, 0], 1)} := by decide

example : ¬ Connected (emptyActivation (torusPlaquettes 2 1))
    {(![0, 0], 0)} {(![0, 0], 1)} := by
  rw [connected_empty_iff]
  decide

example : (![0, 0], 0) ∈
    Cluster (emptyActivation (torusPlaquettes 2 1)) {(![0, 0], 0)} := by simp

/-- A mark elsewhere does not connect an isolated link to the marked plaquette. -/
theorem isolated_link_not_connected :
    ¬ Connected (singletonActivation originPlaq)
      {(![2, 2], 0)} {(![0, 0], 0)} := by
  rintro ⟨e, he, f, hf, hef⟩
  have he' := Finset.mem_singleton.mp he
  have hf' := Finset.mem_singleton.mp hf
  subst e
  subst f
  have hiso : ∀ p, Active (singletonActivation originPlaq) p →
      (![2, 2], 0) ∉ plaqEdges p := by
    intro p hp
    have hp' := (active_singleton_iff originPlaq p).mp hp
    subst p
    decide
  have heq := (linkReach_iff_eq_of_isolated hiso).mp hef
  exact (by decide : ((![2, 2], 0) : Edge 2 3) ≠ (![0, 0], 0)) heq

#check @connected_iff_active_path
#check @active_wholly_inside_or_disjoint
#check @connected_disjoint_has_prescribed_path

assert_pure_kernel source_subset_cluster
assert_pure_kernel cluster_closed
assert_pure_kernel cluster_least
assert_pure_kernel active_wholly_inside_or_disjoint
assert_pure_kernel connected_iff_active_path
assert_pure_kernel connected_disjoint_has_prescribed_path
assert_pure_kernel linkReach_iff_eq_of_isolated
assert_pure_kernel connected_empty_iff
assert_pure_kernel cluster_empty_mark
assert_pure_kernel singleton_zero_length_path
assert_pure_kernel oneSitePlaq_card_edges
assert_pure_kernel oneSitePlaq_connects
assert_pure_kernel isolated_link_not_connected

end PhysProof.WilsonActivatedConnectivity
