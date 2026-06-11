# Transcript & analysis — 3Blue1Brown, *Reinventing Entropy | Compression & Intelligence Part 1*

**Provenance.** Video: <https://www.youtube.com/watch?v=l6DKRf-fAAM> (Grant Sanderson / 3Blue1Brown, 2026, Part 1 of a 3-part series). Runtime ≈ 32:00. Transcript retrieved 2026-06-08 from YouTube's **human-reviewed caption track** (the opening caption reads *"[Submit subtitle corrections at criblate.com]"* — 3b1b's community caption-correction system — so this is not raw ASR but a curated transcript). Retrieval: `youtube-transcript-api` in an isolated venv; 528 raw caption cues merged into 84 sentence-aligned paragraphs (the 31:14 career-fair outro omitted, per the note at the end of Part A). Cross-checked against Grant's companion Substack announcement (<https://3blue1brown.substack.com/p/reinventing-entropy>) and the Hacker News thread (item 48433957).

This file is **provenance, not a deployed artifact** (only `index.html` ships). It feeds the paper three ways: §1/§4 prose quotes it; App C documents how the video was read; and **Part B below is the spec for the `EntropyClaim` inductive type** in `PhysProof/Foundations/Metatheory/CompressionIntelligence.lean`.

---

## Part A — Cleaned transcript (timestamped)

> [00:00] When you encode text into binary, it's often nice to use as little data as possible, so you might naturally wonder, is there some kind of fundamental limit on how efficiently text can be compressed? The default encoding with ASCII is pretty inefficient.
>
> [00:14] Each character is represented with eight full bits. If you apply a little cleverness associating more common characters with smaller bit strings, you can get this down to an average of around four bits per character, and then much smarter methods than that, that leverage patterns among long sequences of text, can get even better still.
>
> [00:32] But again, what's the limit? I'm guessing many of you might have heard an estimate here, I will share one at the end, but much more interesting than any single numerical answer is how you would even approach answering it. This question dates back at least to the 1940s, with Claude Shannon's seminal work that kicked off information theory.
>
> [00:50] Now what's very interesting is how the math that he developed to answer questions like this has turned out to be surprisingly useful for modern machine learning. To take the salient example of today, when large language models are trained, the pre-training portion of that is usually described as being about next token prediction, specifically using something called cross-entropy loss.
>
> [01:12] Now that term, cross-entropy, has its roots in information theory. But what's also interesting is that one of the conclusions of information theory says that **prediction and compression are mathematically equivalent**. They turn out to be two sides of the same coin. Which means, you can entirely reframe how you think about the pre-training objective as not really being about next token prediction per se, but instead as being about creating the most efficient possible text compressor.
>
> [01:38] Later I'll explain exactly how that works, but when you do, I think it offers more clarity on what this notion of cross-entropy really is, and why you're using it. Also, there's just something very intriguing about using compression as a fundamental objective while pursuing intelligence.
>
> [01:55] In fact, some people have gone so far as to say, **compression is intelligence**. Now, as stated, that's a hard claim to judge rigorously, since intelligence is such a squishy and ill-defined term. **The safer claim would be that the mathematical theory of compression is bizarrely relevant to artificial intelligence.**
>
> [02:14] Still, the pithy phrase is thought-provoking, so this is the first in a trilogy of videos aimed at laying down the mathematical fundamentals to assess what this claim is really getting at. For the next 30 minutes or so, you and I will be focused on understanding the limits of compression, and seeing if we can get you to feel like you could have rediscovered the core idea behind **Shannon's noiseless coding theorem**.
>
> [02:36] Doing so involves rediscovering a few key definitions, namely those of **information** and **entropy**. Great definitions are often the residue of some kind of insight. These two specific terms are really not hard to define in the sense of laying down a formula, but doing so too early would spoil a good story.
>
> [02:58] It is much more fun to see how you are inexorably drawn to them by asking about the limits of compressing language. And what I want you to notice by the end here is how we can't really answer this question, or at least Shannon couldn't, **without necessarily engaging with some notion of intelligence**.
>
> [03:19] We will get to modelling language, but it helps to warm up with a simpler example. Imagine you have a robot that we have sent to a faraway moon, whose job is to wander the surface and collect data.
>
> [03:36] From here on Earth, we send it instructions limited to four possibilities: up, down, left, or right. The nuance: these instructions are not uniformly distributed. **Half of everything we send is up, one fourth are down, one eighth are left, and the other eighth are right.**
>
> [04:00] We're also going to assume that every instruction is independent — sampled from this distribution regardless of preceding context. When we send data, we do it as a stream of bits, and it's very slow and costly, so the warm-up puzzle is: what is the most efficient possible way to encode these instructions as a stream of bits?
>
> [04:29] We imagine three students. The straightforward student says: for each of the four instructions, we could just use two bits — 00 up, 01 down, 10 left, 11 right.
>
> [04:52] On the receiving end this is easy to decode: break the bitstream into chunks of two. Now, the clever student points out: that does nothing to take advantage of the fact that up comes up way more frequently than left or right.
>
> [05:10] They propose using a different number of bits for each instruction. As soon as you let different instructions get different numbers of bits, it's not obvious the robot will know how to decode it — it needs to know where to draw the dividing lines.
>
> [05:25] What they suggest: letting the single bit **0 represent up**, **10 represent down**, **110 for left** and **111 for right**.
>
> [05:47] You can calculate the average number of bits per instruction with a weighted sum. Half the time one bit, a quarter of the time two bits, the rest three bits. Adding up: **1.75 bits per instruction**, better than a flat two bits.
>
> [06:10] The second student spends more bits on the last two instructions, but because they come up less frequently this is more than made up for by using only one bit for the most common instruction. You can see this bear out empirically on a sampled set of instructions.
>
> [06:47] In the lingo of encodings, each bit string used to encode an instruction is a **code word**. See if you can figure out what rule the clever student followed to make sure code words don't conflict.
>
> [07:05] Look at an example bitstream from the robot's perspective. If the first bit is a 1, this could be down, left, or right. If what follows is a 0, it can only be down.
>
> [07:23] Starting fresh, a 0 must be up — nothing else starts with 0. A 1 then 1 then 0 must be left. The robot reads bits until the moment they form a complete code word, then registers it.
>
> [08:03] The key constraint for this to work is that **no code word can be a prefix of another one**. If you tried a fifth instruction 100, that conflicts with 10 (down).
>
> [08:27] When you avoid this conflict, the encoding is a **prefix-free code** (more commonly, confusingly, a prefix code). There's a nice way to visualize choosing prefix-free codes with a diagram representing every possible binary string.
>
> [08:47] Each layer shows every bit string of a given length; everything starting with 0 lives on the left half, everything starting with 1 on the right half.
>
> [09:12] That continues recursively. The key property: every binary string in this diagram is a prefix for everything that sits above it.
>
> [09:32] When the clever student allocated the single bit 0 to up, they **consumed half of the space of all possible code words**, since everything starting with 0 is now prohibited. Allocating 10 to down eats another fourth; the remaining two each eat an eighth.
>
> [09:59] Nothing is left over. These proportions are **exactly the same as the probability for each instruction**. That tickling relationship between data size and probabilities is the founding insight for information theory.
>
> [10:23] This suggests the clever student's solution might be not just better but somehow perfect. But how could you know there's not some ultra-clever method on long sequences that does even better?
>
> [10:46] This takes us to the third student, head in the clouds, who ponders what properties a perfect, optimally efficient code would have. Their clever idea: **random noise should be incompressible, so a perfect compression algorithm should produce a bitstream indistinguishable from random noise.**
>
> [11:10] Even though that sounds simple, it can lead you to reinventing Shannon entropy. By random noise: each bit is 1 or 0 with 50% probability, independent. It's not hard to show the second student's encoding follows this rule.
>
> [11:31] There's a 50% chance the message starts with up, so the first bit has a 50% chance of being 0. If it's a 1, there's a 50% chance the instruction is down, so the next bit is 0, and so on. Each new bit acts like an independent coin flip, so the compressed bitstream is indistinguishable from random noise.
>
> [11:59] Why is random noise incompressible? Focus on the receiver's perspective, framing things in terms of entire messages.
>
> [12:15] When the receiver sees a string of n bits, this is one out of **2 to the n** possible messages of the same size. Because it looks like random noise, all 2^n must be equally likely.
>
> [12:33] We're not just talking about the robot anymore. The head-in-the-clouds student wants an argument for perfect compression of any data type, regardless of the algorithm.
>
> [12:53] If the compressed bitstream looks like random noise — all bitstrings of size n equally likely — then all underlying messages were equally likely, with **probability 1 over 2 to the n**.
>
> [13:23] Pull up the diagram of all binary strings. The 2^n equally likely messages are the bitstrings on one layer. If you make one message use fewer bits, it moves lower and overlaps another message, which must move elsewhere.
>
> [13:59] That third message gets bumped up a layer, needing an extra bit. **Saving one bit here costs you two bits elsewhere** — pushing down a bump on the rug only to see it pop up worse elsewhere.
>
> [14:18] Any message encoded lower on the diagram eats more than its fair share, forcing others higher (less efficiently). The most efficient scheme for equally likely messages is to give them all the same number of bits.
>
> [14:47] Once you have "perfect compression looks like random noise," notice what we're saying: a message that uses n bits in a perfect scheme must have probability 1 over 2^n, i.e. 2^(−n).
>
> [15:07] Take the log base 2 of both sides and negate: the number of bits allocated to a message under perfect compression is **negative log base 2 of p**, where p is its probability. **This negative log expression is the fundamental formula for all of information theory.**
>
> [15:27] The intuitive way to read −log p: how many times do you chop your space of possibilities in half to get to a certain quantity.
>
> [15:55] Here's the graph of −log p. Some authors write it as log of 1/p, or log base ½ of p.
>
> [16:14] What Shannon realized is that this is a useful way to think about the information a message contains **even when literal perfect compression is not possible** and p is no longer a clean power of 2. He defined this expression to be the **information of an event**.
>
> [16:36] Picture the probability with a little pie chart; the information is a bar that gets taller as probability is squeezed toward zero. **Unlikely messages contain a lot of information**; highly expected messages contain very low information.
>
> [16:57] There is content to this definition — it's more than rescaling probabilities. In a perfect compression scheme, the number of bits allocated to a full message precisely equals this information content.
>
> [17:19] Perfect compression is not always possible. So the general framing: **the information of a message gives a lower bound on how much it can be compressed, at least when you average over all possible messages.**
>
> [17:35] It's possible to overfit a compression algorithm to one specific case. With the robot, the probabilities were overly clean — all perfect powers of 2 — so information per symbol matched a whole number of bits.
>
> [17:55] Shannon was interested in limits on compression for realistic cases like natural language. Here are the probabilities for each new letter in an example phrase, as determined by a little GPT running locally.
>
> [18:13] If the probabilities provided by a model feel distinct from the probabilities of actual language, you'd be right to raise an eyebrow — hold that thought, it becomes relevant later. One key difference: language is heavily dependent on context.
>
> [18:29] The distribution for each new letter is highly contingent on everything before it. And the probabilities are not clean powers of 2, so the Shannon information of each (the −log base 2) is fractional.
>
> [18:51] Information content is low for very predictable letters, high for unpredictable ones. But we want a more exact interpretation, one that justifies the units of bits.
>
> [19:10] It's not like there's an encoding where the letter i is somehow 4.19 bits. The real meaning relates to encoding entire messages and bounding their compression.
>
> [19:30] The probability for a full phrase is the product of the probabilities for each successive new letter, **conditioned on what came before** — essentially the chain rule from probability.
>
> [19:47] This plays nicely with a logarithm. The information of the full message, the −log, **breaks up as the sum of the information for each individual letter** (logarithms turn multiplication into addition). In the final part of the trilogy I'll walk through a specific compression algorithm that compresses text to within one or two bits of this value.
>
> [20:13] You get a direct sense of adding up the fractional information content of each letter to determine the length of the final encoding. Shannon realized how useful it is to work at this higher layer of abstraction, where information is allowed to be continuous and information of successive events adds together.
>
> [20:48] All of this hinges on **how you know the probabilities for each successive letter**. I've been illustrating with a language model, but that doesn't necessarily feel the same as the true probabilities of language — and it's not even clear what we'd mean by the true probabilities of language.
>
> [21:14] It's enlightening to see how Shannon himself thought about this long before language models. His earliest experiments looked at short sequences of characters — **n-grams** — and tracked the statistics of what tended to follow.
>
> [21:36] E.g., scan books, every time "th" comes up record what follows, build a table. The problem: this breaks down for longer strings, most notably any string that never shows up in your books.
>
> [21:58] Nevertheless it's reasonable to talk about what's expected to follow a longer string. It's more important to talk about those cases, since **longer context windows are when things are most predictable**, and that's where you get the most compression.
>
> [22:16] So instead of raw statistics, Shannon analyzed a different model of English he had available: his wife Betty. He pulled out a book and asked Betty to guess each next letter, transcribing her guesses.
>
> [22:34] Every time she guessed incorrectly he wrote the correct letter; when she guessed correctly he replaced it with a dash. The transcribed version has fewer letters but **contains the same amount of information**, in the following sense.
>
> [22:53] If he could obtain an exact replica of his wife and conduct the guessing game again, he'd only need to supply this reduced text — just the right prompting for the duplicate to reproduce the original. This qualitatively conveyed predictability allowing compression, but wasn't yet a measurement of information.
>
> [23:20] In his **1950 paper, *Prediction and Entropy of Printed English***, Shannon recorded **how many guesses** were necessary for a human to come up with the correct next letter.
>
> [23:44] He had a method for associating the number of guesses with an implicit probability the person assigned to the true next letter. The broader point: in analyzing language he wasn't just doing data analysis.
>
> [24:04] He was **probing an underlying model of language — the interviewee's brain**, treated as a black box with a sophisticated, indescribable understanding of language and an ability to predict characters from context.
>
> [24:22] These days we've gone from interrogating black boxes that process language to designing them. We revisit the roots of information theory because of how much of modern machine learning leverages these formulas.
>
> [24:43] Aside from information itself, there are three more key expressions I want you to feel you could have rediscovered, because seeing how they arise from compression gives solid ground to assess the interplay between compression and intelligence.
>
> [25:05] You already have what you need to reinvent the first: **entropy**. Take any signal as a sequence of symbols. Entropy asks about the **average amount of information for each symbol**, where perfect compression looks like random noise and the bits used for a message equal its information content, which breaks down as the sum of the information of all symbols.
>
> [25:39] Measuring average information per symbol is asking about the **limit of compression** — a lower bound on how efficiently a signal can be compressed. We already calculated this when we took the weighted sum for the perfect robot encoding.
>
> [26:00] Because that encoding was perfect, each symbol's code word length equals its information content, so we were calculating the average information per symbol. To generalize: for any probability distribution, the average information per symbol is **adding up p times the negative log of p** for each probability p.
>
> [26:28] We visualize this with stacked horizontal bars (width = probability, summing to 1), and above each a rectangle whose height is the information value −log₂ p.
>
> [26:53] The weighted sum on top — the average information per symbol — is the **total area of all these rectangles**. This isn't fully general: it only describes the compression limit when every symbol follows an identical distribution (true for the robot, not for English).
>
> [27:13] There's a story that **John von Neumann** told Shannon to call this **entropy**, since it resembles statistical mechanics and "nobody knows what entropy really is, so in an argument you'll always have the advantage." Probably apocryphal, but a grain of truth.
>
> [27:35] Shannon called this quantity entropy, denoted **H**. Play with the graphic: the more **evenly distributed**, the higher the entropy; squish it so one event dominates and entropy is low (that overwhelmingly probable event carries little information).
>
> [28:10] Divide the probability space over more symbols and each has more information, so total entropy is higher. A skewed distribution gives lower entropy; a more even spread gives higher entropy.
>
> [28:31] The qualitative intuition: entropy measures **uncertainty** in a distribution. The precise understanding, justifying the units of bits: it describes the **minimum number of bits per symbol necessary to encode a message following this distribution**.
>
> [28:50] That statement is more or less the content of a core theorem in Shannon's 1948 paper: the **noiseless coding theorem**. **No encoding can ever be more efficient than this limit, and it's always possible to get arbitrarily close to it.**
>
> [29:11] This expression only applies when every symbol follows the same distribution. Shannon was interested in the general setting where probabilities for each new symbol differ — especially the compressibility of natural language.
>
> [29:30] This requires a more general notion: the **entropy rate for a stochastic process**. Same question — average information per symbol — but now averaging over all possible messages. Almost never a clean calculation.
>
> [29:50] What formula describes the probability distribution for language? The entropy of language is well beyond any exact calculation, hence Shannon's estimates based on observation — not a function you perform on a corpus.
>
> [30:10] To get a satisfying estimate on compressibility, he found himself **inevitably needing to probe at intelligent models of language**. With ≥100 preceding letters of context, he estimated the entropy of English to be **about one bit per character**.
>
> [30:29] A wild number: it suggests English could be compressed down to a single yes/no per character. In Part 3 I'll show that algorithm, where using a high-quality language model for encoding/decoding gets surprisingly close to this limit.
>
> [30:51] Before then it helps to understand a variation on entropy, **cross-entropy**, asking both how and why it's used in training large language models — plus how large models are distilled into smaller ones, and why GZIP can recover structure between distinct languages. Come join me in part 2.

*(Career-fair outro at 31:14 omitted — not technical content.)*

---

## Part B — Claim-extraction table (the `EntropyClaim` spec)

Eight claims the video makes, in lesson order. Each becomes a constructor of `inductive EntropyClaim`. The **disposition** column is the value `classifyEntropyClaim` returns; it is the honest register-sort that is the paper's thesis.

| # | `EntropyClaim` constructor | Video moment(s) | What the video claims | Disposition | In-house anchor |
|---|----------------------------|-----------------|------------------------|-------------|-----------------|
| 1 | `entropyIsExpectedSurprisal` | 25:05–27:35 | `H = Σ p·(−log p)` = average information per symbol = total area of the info-rectangles | **provenInHouse** | `ShannonEntropy.H`, `H_nonneg`, `H_le_log_card` |
| 2 | `entropyIsCompressionLimit` | 28:31–29:11 | Noiseless coding theorem: H is the minimum bits/symbol; no code beats it, and you can get arbitrarily close | **provenInHouse** | `SourceCoding.source_coding_theorem` (`H ≤ L < H+1`) |
| 3 | `kraftBoundsCodeLengths` | 08:03–09:59 | Prefix-free codes: a length-ℓ code word consumes `2^(−ℓ)` of the string space; the allocations can't overflow (Σ 2^(−ℓ) ≤ 1) | **provenInHouse** | `KraftInequalityHolds`, `SourceCoding.shannonCode_kraft_admissible` |
| 4 | `crossEntropyUpperBoundsEntropy` | 30:51 (Part 2 teaser) | Cross-entropy ≥ entropy, with equality when the model matches the data (Gibbs; the converse direction of the iff is classical, not formalized in-house) | **provenInHouse** | `CrossEntropyKL.gibbs_inequality`, `klDivD_nonneg` |
| 5 | `crossEntropyIsPretrainingLoss` | 00:50–01:38, 30:51 | The LLM pre-training objective *is* cross-entropy loss between data and model distributions | **trueIdentityModelingClaim** | `CrossEntropyKL.crossEntropy_eq_H_add_kl` (the identity is a theorem; "is the loss" is a modeling claim about LLMs) |
| 6 | `compressionIsIntelligence` | 01:55–02:14 | "Compression is intelligence" — explicitly hedged by Grant: "hard to judge rigorously… the safer claim is that the math of compression is bizarrely relevant to AI" | **statedCorrespondence** | tautology of construction; closest genuine content = `solomonoff_dominance` |
| 7 | `optimalCompressorIsIdeal` | 01:12–01:38, 24:04 | Prediction and compression are mathematically equivalent; the perfect compressor *is* the perfect predictor / best model of the source | **permanentGap** | gap `optimal_compressor_unrealizable`, citing `K_not_computable` |
| 8 | `scalingApproachesEntropyFloor` | 30:10–30:51 | A good enough model approaches the entropy floor (~1 bit/char for English); modern LLMs get close in practice | **empiricallyCorrelated** | none yet — candidate future `Validation/` BPC-vs-entropy-rate Measurement, not yet built (evidence: Delétang 2023, Huang 2024) |

**Disposition distribution (the §4 thesis):** 4 `provenInHouse` · 1 `trueIdentityModelingClaim` · 1 `statedCorrespondence` · 1 `empiricallyCorrelated` · 1 `permanentGap`. Unlike the Chiang reply (mostly concessions), this companion is **high-proven-content**: four of the video's load-bearing claims become genuine in-house theorems.

---

## Part C — Proved / stated / gap pre-classification

**Genuinely provable in-house (Phase 2 math, sorry-free).** The Part-1 mathematical spine is fully formalizable on Mathlib's `Real.negMulLog` + the existing in-house `KraftInequalityHolds`:
- `H = Σ negMulLog pᵢ`; `0 ≤ H ≤ log n`; uniform maximizes (claim 1).
- Discrete KL ≥ 0 (Gibbs) via `Real.log_le_sub_one_of_pos`; `crossEntropy = H + D_KL`; `gibbs_inequality` (claim 4; foreshadows claim 5's floor).
- Source-coding theorem `∃ ℓ, kraft_admissible ℓ ∧ H ≤ L ℓ ∧ L ℓ < H+1`, witnessed by the Shannon code `ℓᵢ = ⌈−log₂ pᵢ⌉` (claims 2, 3). This is the video's "noiseless coding theorem"; its `kraft_admissible` restates the existing in-house Kraft budget (`KraftInequalityHolds`) for a finite alphabet — defined fresh, no code shared.

**True identity wrapped around a modeling claim (claim 5).** `crossEntropy = H + D_KL` is a theorem; "this is the LLM pre-training loss" is a faithful description of how LMs are trained (NLL / next-token cross-entropy), not a theorem about cognition. Honest disposition: `trueIdentityModelingClaim`.

**Stated correspondence — tautology of construction (claim 6).** "Compression is intelligence" is sorted, not proved. Grant's own hedge (01:55) is the model for ours. The closest *genuine* mathematics behind the slogan is `solomonoff_dominance` (the universal prior out-predicts every computable model) — at its declared witness level: the dominance bound is the defining field of `ComputableMeasure`, which the theorem extracts with the explicit constant — cited in the exhibit docstring, not claimed as the slogan's proof.

**Permanent honest gaps (typed `sorry`, non-vacuous, DO NOT DISCHARGE):**
1. `optimal_compressor_unrealizable` (claim 7) — the perfect-compressor-is-perfect-predictor *ideal* is unrealizable because Kolmogorov complexity is classically uncomputable (`K_not_computable` proves the weaker in-house fact that K is not a function of string length; the gap is the thesis-level leap from "uncomputable optimum" to "intelligence = optimal compression").
2. `compression_is_not_understanding` — matching the entropy floor (low cross-entropy) does not supply a semantic-grounding predicate distinct from predictive accuracy (Chinese-room-adjacent; echoes the video's own 18:13 / 20:48 "what are the *true* probabilities of language?" worry).
3. `loss_minimization_is_not_agency` — minimizing cross-entropy loss does not entail goals/intentions/liability-bearing agency (parallels Chiang C7 and AWARENESS Prop 4.6).

**Empirically correlated, not a theorem (claim 8).** Shannon's ~1 bit/char estimate (1951) and the modern "compression ≈ intelligence" empirics (Delétang 2023 *Language Modeling Is Compression*; Huang 2024 *Compression Represents Intelligence Linearly*) are evidence, sorted as `empiricallyCorrelated`, not asserted as proven. A `Validation/` Measurement comparing measured LLM bits-per-character against Shannon's ~1 bit/char entropy estimate is a candidate future artifact, not yet built.

---

## Part D — Load-bearing verbatim quotes for the paper

- **The hedge (the paper's whole register-sort, in Grant's own voice):** *"some people have gone so far as to say, compression is intelligence. Now, as stated, that's a hard claim to judge rigorously, since intelligence is such a squishy and ill-defined term. The safer claim would be that the mathematical theory of compression is bizarrely relevant to artificial intelligence."* (01:55)
- **The equivalence:** *"one of the conclusions of information theory says that prediction and compression are mathematically equivalent. They turn out to be two sides of the same coin."* (01:12)
- **The intelligence through-line:** *"we can't really answer this question, or at least Shannon couldn't, without necessarily engaging with some notion of intelligence."* (02:58) / *"He was trying to probe at an underlying model of language, namely the interviewee's brain… treated as black boxes."* (24:04)
- **The fundamental formula:** *"the number of bits allocated to a message, assuming perfect compression, is negative log base 2 of p… This negative log expression is the fundamental formula for all of information theory."* (15:07)
- **The theorem:** *"the minimum number of bits per symbol necessary to encode a message following this distribution… is more or less the content of a core theorem in Shannon's 1948 paper, the noiseless coding theorem. No encoding can ever be more efficient than this limit, and… it's always possible to get arbitrarily close."* (28:31)
- **The estimate:** *"When his interviewees had at least 100 preceding letters of context, he estimated the entropy of English to be about one bit per character."* (30:10)
