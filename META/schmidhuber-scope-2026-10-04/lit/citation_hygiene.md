# Citation hygiene — Schmidhuber 2009 (SICE) scoping pass, 2026-10-04

Checkpoint file; appended as findings arrive. Read-only pass: nothing tracked was edited.

## 1. Bibliographic record of THIS paper (FETCHED: J-STAGE landing page)

Source: https://www.jstage.jst.go.jp/article/sicejl/48/1/48_21/_article (opened 2026-10-04, via WebFetch summariser)

- Author: Juergen Schmidhuber (TU Munich; IDSIA)
- Title: Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes
- Journal (English, as J-STAGE prints it): Journal of The Society of Instrument and Control Engineers
- Volume 48, Issue 1, Pages 21-32, 2009; J-STAGE publication date 2009-01-10 (as reported by the fetch)
- DOI: 10.11499/sicejl.48.21  (https://doi.org/10.11499/sicejl.48.21)
- Online ISSN 1883-8170, Print ISSN 0453-4662
- Publisher: The Society of Instrument and Control Engineers; access: free
- Keywords: beauty, creativity, science, art, music, jokes, compression progress
- Japanese journal name: NOT returned by the English landing page fetch (see section 1b below if resolved).

## 2. The "Schmidhuber 2000" record — in-tree state

.references-db:3695-3708 (mirrored in PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean:106-113):
- citation "Schmidhuber 2000"; url https://arxiv.org/abs/quant-ph/0011122  (intended paper; correct)
- doi 10.1016/s0550-3213(00)00188-7   (WRONG paper)
- arxiv hep-th/0005248v4               (WRONG paper)
- abstract "We compute the 4--dimensional cosmological constant in string compactifications ..." (WRONG paper)
- cited_by 19                          (belongs to a wrong paper)
- open_access https://doi.org/10.1016/S0550-3213(00)00428-4 (WRONG paper; note: a DIFFERENT DOI from the doi field)
- description "Algorithmic Theories of Everything ..." (correct, hand-written)

FETCHED arXiv quant-ph/0011122: "Algorithmic Theories of Everything", Juergen Schmidhuber; v1 30 Nov 2000, v2 20 Dec 2000;
report IDSIA-20-00 (Version 2.0); comments "10 theorems, 50 pages, 100 refs, 20000 words. Minor revisions: added references; improved readability".
Journal-ref (arXiv): "Sections 1-5 in: Hierarchies of generalized Kolmogorov complexities and nonenumerable universal measures computable in the limit. International Journal of Foundations of Computer Science 13(4):587-612 (2002). Section 6 in: The Speed Prior: A New Simplicity Measure Yielding Near-Optimal Computable Predictions. ... COLT 2002 ... pages 216-228. Springer, 2002."
DOI: no publisher DOI for the preprint itself; only the arXiv DataCite DOI 10.48550/arXiv.quant-ph/0011122.

FETCHED arXiv hep-th/0005248: "Micrometer Gravitinos and the Cosmological Constant", author CHRISTOF Schmidhuber (a different person);
journal-ref Nucl.Phys. B585 (2000) 385-394; v4 26 Jun 2000. Its abstract begins exactly with the text stored in the record.

## 1b. Japanese record (FETCHED: https://www.jstage.jst.go.jp/article/sicejl/48/1/48_21/_article/-char/ja)

- Journal name in Japanese: 計測と制御 ("Keisoku to Seigyo"); 48巻 1号 p. 21-32, 2009; 公開日 2009年1月10日
- Publisher: 公益社団法人 計測自動制御学会 (The Society of Instrument and Control Engineers, SICE)
- The paper's own running footer agrees: "計測と制御 第 48 巻 第 1 号 2009 年 1 月号" (scratchpad txt lines 503, 571, 639); "(Received Nov. 22, 2008)" (txt line 461).
- arXiv 0812.4360's journal-ref (fetched) calls it "Journal of SICE 48(1), 21-32, 2009". All three names denote the same journal.

Suggested citation: J. Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness,
Attention, Curiosity, Creativity, Art, Science, Music, Jokes", Journal of the Society of Instrument and Control Engineers
(計測と制御) 48(1):21-32, 2009. doi:10.11499/sicejl.48.21.

## 2b. The grafted identifiers, resolved (FETCHED: Crossref REST API records)

| field in record | value | what it actually is (Crossref) |
|---|---|---|
| doi | 10.1016/s0550-3213(00)00188-7 | CHRISTOF Schmidhuber, "[AdS5] and the 4d cosmological constant" (Crossref title prints as "and the 4d cosmological constant"), Nucl. Phys. B 580(1-2):140-146 (2000) |
| arxiv | hep-th/0005248v4 | Christof Schmidhuber, "Micrometer Gravitinos and the Cosmological Constant", Nucl. Phys. B 585 (2000) 385-394 |
| abstract | "We compute the 4--dimensional cosmological constant ..." | abstract of hep-th/0005248 (verbatim opening) |
| open_access | 10.1016/S0550-3213(00)00428-4 | Christof Schmidhuber, "Micrometer gravitinos and the cosmological constant", Nucl. Phys. B 585(1-2):385-394 (2000) |
| cited_by | 19 | provenance unknown; belongs to one of the two wrong papers; not checked which |

So the record splices THREE papers: the intended Juergen Schmidhuber preprint (url, description), and TWO different
Nuclear Physics B papers by Christof Schmidhuber (doi = B580 paper; arxiv/abstract/open_access = B585 paper).
The "[AdS5]" prefix of the B580 title is my reading of a title Crossref truncates; arXiv id of that B580 paper NOT fetched.

Correct fields for the record:
- citation: Schmidhuber 2000 (Juergen); url https://arxiv.org/abs/quant-ph/0011122; arxiv: quant-ph/0011122 (v2, 20 Dec 2000); report IDSIA-20-00
- doi: none for the preprint as a publication. Only the arXiv-minted DataCite DOI 10.48550/arXiv.quant-ph/0011122 exists. Set doi to null or to that.
- abstract (fetched, opening): "The probability distribution P from which the history of our universe is sampled represents a theory of everything or TOE. We assume P is formally describable. ..."
- cited_by / open_access: null (open_access could be https://arxiv.org/pdf/quant-ph/0011122)
- Published descendants (both FETCHED via Crossref), if a DOI-bearing citation is wanted:
  - Sections 1-5: J. Schmidhuber, "Hierarchies of Generalized Kolmogorov Complexities and Nonenumerable Universal Measures Computable in the Limit", Int. J. Foundations of Computer Science 13(4):587-612 (2002), doi:10.1142/S0129054102001291
  - Section 6: J. Schmidhuber, "The Speed Prior: A New Simplicity Measure Yielding Near-Optimal Computable Predictions", COLT 2002, LNCS(LNAI), pp. 216-228, doi:10.1007/3-540-45435-7_15
  These are exactly refs 46/48/49 of the SICE paper (txt lines 556-559, 563-566, 572-577).

## 2c. Where the record / wrong identifiers appear in the repository (git grep, excluding JOURNAL, META, heartbeats.md)

Wrong identifiers (0005248, s0550-3213...) appear in exactly these places:
- .references-db:3699, 3700, 3701, 3703 (doi, arxiv, abstract, open_access)
- PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean:108-112 (REFERENCES comment block mirror)
- .enrich-suspect-verify.json:38-47 and .enrich-untitled-audit.json:16-20 (the s738 citation-graft audit lists the record as a suspect; its Crossref verifier returned verdict "PLAUSIBLE" because resolved author surname "schmidhuber" and year 2000 match -- the guard cannot tell Christof from Juergen)
- META/audit-2026-09-03/raw/findings/U21__audit.jsonl:7 (finding U21__audit-007, severity major: ALREADY REPORTED in the 2026-09 audit, apparently not yet repaired)

Clean (carry only the correct arXiv id quant-ph/0011122, no grafted DOI):
- PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean:11, 17, 59, 69-70, 146
- Papers/modules/PhysProof_Foundations_AlgorithmicInfo_AlgorithmicProbability.html:90, 200
- .papers-db:139, .narratives-db:249, .sorry-db:43436/43459-43460 (+ .sorry-db.prev-briefing)
- Papers/validation-as-proof/{index.html:263,341; validation-as-proof.md:243,402} and dashboard/src/assets/validation-as-proof-paper.js:5 mention Schmidhuber by name only (digital physics), no identifier.
- dashboard/: no file contains 0005248 or the Nucl. Phys. DOIs (grep of dashboard/src, dashboard/public). NOT checked: whether the live dashboard serves .references-db content through a data sync/API (that would surface the wrong abstract at runtime).

Sibling records in the same REFERENCES block are grafted too (all resolved via Crossref, FETCHED):
- "Solomonoff 1964" doi 10.3390/a30302555 = Grace Solomonoff, "Ray Solomonoff (1926-2009)", Algorithms 3:255-259 (2010) -- an obituary. (.references-db:3685, 9186; AlgorithmicProbability.lean:103; BornRuleFromBits.lean:170)
  Also: the record's url 10.1016/S0019-9958(64)90131-7 is Part II only (Inf. Control 7(2):224-254); Part I is 10.1016/S0019-9958(64)90223-2 (7(1):1-22). The description cites both parts.
- "Li & Vitanyi ... 4th ed., 2019" doi 10.1145/262301.1040343 = W. Gasarch, book REVIEW of the 2nd edition, ACM SIGACT News 28:37-40 (1997). (.references-db:3713, 3794, 9239; AlgorithmicProbability.lean:117; KolmogorovComplexity.lean:108; MartinLofRandomness.lean:122)
- "Levin 1974" doi 10.1086/366121 = SAUL Levin, "An Author's Reply: Levin to Messing", Classical Philology 69:294-295 (1974) -- a classicist. (.references-db:3727; AlgorithmicProbability.lean:122). Its arxiv field 1911.05447v1 is a 2019 paper about Levin's work, not Levin 1974.
- "Li & Vitanyi (2019), Theorem 4.3.3" url/doi 10.4249/scholarpedia.2658 = Li & Vitanyi, "Applications of algorithmic information theory", Scholarpedia 2(5):2658 (2007) -- same authors but not the textbook and not a source for a numbered theorem. (.references-db:3740-3748, 3807-3815, 9266-9274; three .lean headers; Papers/modules/...AlgorithmicProbability.html:202 and ...KolmogorovComplexity.html:224 -- this one DOES reach a published Papers/ page.)
Relevance: any new Schmidhuber-compression module will sit next to these files and cite the same four sources; the block needs repair first (Makefile:1155-1161, 1175-1177 `make research-audit VERIFY=1 STRIP=1` exists, but its surname-only verifier passes three of these as PLAUSIBLE).

## 3. Reference-list items the project would cite (paper's numbering; txt lines 464-643)

| ref | as printed in the SICE paper | checked record | status |
|---|---|---|---|
| 62 | "Driven by compression progress: ... In G. Pezzulo, M. V. Butz, O. Sigaud and G. Baldassarre (eds.), Anticipatory Behavior in Adaptive Learning Systems, from Sensorimotor to Higher-level Cognitive Capabilities, LNAI, Springer (2009) In preparation." | Published: Anticipatory Behavior in Adaptive Learning Systems, LNCS (LNAI) vol. 5499, pp. 48-76, Springer Berlin/Heidelberg 2009, doi:10.1007/978-3-642-02565-5_4, ISBN 978-3-642-02564-8. Preprint arXiv:0812.4360 (v1 23 Dec 2008, v2 15 Apr 2009; "35 pages, 3 figures"); its journal-ref names the SICE paper as the "Short version". | FETCHED (Crossref + arXiv abs) |
| 21 | "L. Itti and P. F. Baldi: Bayesian surprise attracts human attention, In Advances in Neural Information Processing Systems 19, 547/554, MIT Press, Cambridge, MA (2005)" | NeurIPS proceedings site: Itti, Laurent and Baldi, Pierre, "Bayesian Surprise Attracts Human Attention", Advances in Neural Information Processing Systems **18** (NIPS 2005), eds. Y. Weiss, B. Schoelkopf, J. Platt, MIT Press. The site's BibTeX has an EMPTY pages field. DISCREPANCY: the SICE paper prints volume 19; the proceedings say 18. Pages 547-554 NOT confirmed by any fetched source. No DOI. Abstract (fetched page) reports "72% of all human gaze shifts directed towards locations more surprising than the average". Journal version: Itti & Baldi, Vision Research 49(10):1295-1306 (2009), doi:10.1016/j.visres.2008.09.007. | FETCHED (NeurIPS abstract page + bibtex; Crossref) ; pages unfetched |
| 25 | "M. Li and P. M. B. Vitanyi: An Introduction to Kolmogorov Complexity and its Applications (2nd edition), Springer (1997)" | Springer New York 1997, doi:10.1007/978-1-4757-2606-0, ISBN 978-1-4757-2608-4 (print). Crossref gives no edition field; "Second Edition, 1997" corroborated by the Gasarch SIGACT review title. The project cites the 4th ed. (2019), doi 10.1007/978-3-030-11298-1 -- that DOI NOT fetched in this pass. | FETCHED (Crossref) |
| 23 | "A. N. Kolmogorov: Three approaches to the quantitative definition of information, Problems of Information Transmission, 1, 1/11 (1965)" | Original/translation record NOT fetched (mathnet.ru returned HTTP 504 three times). From memory, unverified: Russian original Problemy Peredachi Informatsii 1(1):3-11 (1965); English translation usually cited as Probl. Inf. Transm. 1(1):1-7; the paper's "1/11" matches neither exactly. No DOI for the 1965 item. FETCHED reprint with a DOI: Int. J. Computer Mathematics 2(1-4):157-168 (1968), doi:10.1080/00207166808803030. | reprint FETCHED; 1965 pages UNFETCHED |
| 18 | "D. A. Huffman: A method for construction of minimum-redundancy codes, Proceedings IRE, 40, 1098/1101 (1952)" | David A. Huffman, "A Method for the Construction of Minimum-Redundancy Codes", Proceedings of the IRE 40(9):1098-1101, Sept. 1952, doi:10.1109/JRPROC.1952.273898. (The SICE paper drops "the" from the title.) | FETCHED (Crossref) |
| 72 | "J. Storck, S. Hochreiter, and J. Schmidhuber: Reinforcement driven information acquisition in non-deterministic environments, In Proceedings of the International Conference on Artificial Neural Networks, Paris, 2, 159/164, EC2 & Cie (1995)" | Author's own bibliography page (people.idsia.ch/~juergen/interest.html): "J. Storck, S. Hochreiter, and J. Schmidhuber. Reinforcement-driven information acquisition in non-deterministic environments. In Proc. ICANN'95, vol. 2, pages 159-164. EC2 & CIE, Paris, 1995." No DOI found; none asserted. Secondary source only (author page), publisher record not available online. | FETCHED (author page) |
| 46/48/49 | Algorithmic theories of everything; IJFCS 13-4; Speed Prior COLT 2002 | see section 2b | FETCHED |
| 70 | "R. J. Solomonoff: A formal theory of inductive inference. Part I, Information and Control, 7, 1/22 (1964)" | doi:10.1016/S0019-9958(64)90223-2 (Part I, 7(1):1-22); Part II 7(2):224-254 doi:10.1016/S0019-9958(64)90131-7 | FETCHED (Crossref) |

Not checked: refs 24 (Kullback 1959), 68 (Shannon 1948), 19 (Hutter 2004), 43 (Low-complexity art, Leonardo 1997), 60/61 (DS/ALT 2007).

Paper-internal note on dating: S4.3 dates the KL-reward to 1995 = ref 72; the abstract of ref 62 / this paper are otherwise consistent.

## 4. Caveats

- All fetches went through the WebFetch summarising model; strings are as it returned them, not byte-checked against page source. Crossref records were read from api.crossref.org JSON.
- J-STAGE "publication date 2009-01-10" is the platform's date field; print issue is January 2009.
- No file outside META/schmidhuber-scope-2026-10-04/ was written. Nothing was edited, staged or built.

DONE
