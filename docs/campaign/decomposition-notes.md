# Decomposition: samples and findings

Working notes on the `decomposition` pass: the samples drawn so far, how models have done on them, how their output is to be accepted, what they suggest about the later characterization stage, and what is still open. The adjudication rules themselves are in [`decomposition-guidance.md`](decomposition-guidance.md).

## The pass

`decomposition` is declared but not current: it is authorable through the harness and validated against the store, but closure, scope application, and coverage do not consult it, so a decomposition record has no effect on the build. It emits `CitedForm` nodes over the `decomposition_blocks` population, which is `structural_blocks` less any block in a HISTORIQUE or ÉTYMOLOGIE rubrique. See *Pass contract* in [`../architecture/adjudication-authoring.md`](../architecture/adjudication-authoring.md).

The question has widened twice since the pass was declared. Guidance version 1 counted only stretches illustrating usage of the headword. Version 2 added any sentence that uses the headword, including factual asides. Version 3 adds any concrete string the text cites, including rejected constructions and strings without the headword. Each step removed a judgment that had been hard to make consistently, and moved it to the later stage.

## Two stages

Decomposition records cited forms and their glosses. A separate, later stage characterizes each form/gloss pair, and only its verdicts become pipeline constructs — a `relatedEntry`, a `homonymicEntry`, or nothing finer than the default carrier in section 16 of [`../tei-lex0-examples.md`](../tei-lex0-examples.md).

Each judgment in the later stage must be a predicate on the material, not on the path. *Does the headword appear in the form?* can be answered about any node in isolation. *Does it decompose cleanly?* can only be answered inside a particular cascade, and gold authored against it dies when the cascade is re-rooted. Most of the work is routing, which doesn't need labels; the labelling budget goes only where a person must read and decide.

The judgments are better treated as independent axes than as one set of mutually exclusive categories, since a rejected construction can also be a multiword expression, and a proverb can also be a complete sentence. Some candidate axes:

- **linguistic shape:** word, phrase, clause, sentence;
- **lexical status:** lexicalized expression, productive construction, ordinary compositional use;
- **discourse function:** illustration, factual assertion, metalinguistic citation;
- **acceptability judgment:** licensed, rejected, disputed, unspecified;
- **source of the judgment:** Littré, a cited authority, unspecified.

These are preliminary, not a schema. Linguistic shape should come mostly from token annotation. The others need context: AMBITION reports Laveaux's rejection of a construction and then overturns his rule, so labelling the construction *rejected* would misrepresent the entry. The label set is still to be induced from what decomposition produces, not designed in advance.

Because rejected constructions are now forms, the later stage also bears on publication. A rejected construction mustn't be rendered so that it looks like an ordinary usage example. A cue-phrase flag (`on ne dit pas`, `il ne faut pas dire`) can mark a block as needing characterization, but it can't establish that a form is rejected, and its absence doesn't establish that a form is ordinary usage.

## Samples

`decomposition_development_001` was a practice run, to see whether the pass and tooling were ready. 40 items, all recorded: 16 `variante`, 9 `indent`, 15 `rubrique_indent` (8 ÉTYMOLOGIE, 5 HISTORIQUE, 1 REMARQUE, 1 PROVERBES). 12 positive, 28 negative, none unresolved. After two corrections — COUFIQUE's gloss had crossed a sentence boundary, and DISTINGUÉ's two examples became two nodes — 14 nodes, 10 glossed and 4 unglossed.

It was drawn before the population excluded HISTORIQUE and ÉTYMOLOGIE. 13 of its negatives are century markers, etymological cross-references, and language-form lists, recorded as `negative` in the sense of *no cited forms*; the exclusion stales all thirteen, which was the intent. Without them the positive rate is roughly 44%. The population version was deliberately left at 1, so 001's manifest names the same population version as later samples while its population hash differs. The remaining 27 records are still usable as development material.

`decomposition_development_002` is the first sample drawn from the current population. Ninety-nine of one hundred items were recorded: the DUCHESSE patch, applied mid-sample and confirmed against the print, shifted offsets in `d.xml`, and one later item in that file could no longer be located. Rates from this sample have denominator 99. Its gold was reviewed and rechecked against guidance version 3 in November 2026: 51 positive, 48 negative, 62 nodes, 35 of them glossed. Like every scored sample it has been iterated on many times, so its scores are optimistic, and each item is worth about one percentage point.

`decomposition_protected` was drawn as the first protected sample and authored between October and November 2026, but it no longer counts as protected. Several guidance rulings were settled on its items while it was being authored, version 2 of the guidance quoted them, and its gold was reviewed item by item in conversation with a model assistant. It is development material now. Its gold, rechecked against version 3, has 42 positive and 58 negative items, with 53 nodes, 26 of them glossed. Three more things happened while it was authored:

- **The manifest said `development`.** It was drawn with that role by mistake, and `adjudicate_sample.jl` then wrote its gold under `development/`. That is why the authoring tool now takes the gold location from the manifest's role.
- **One item was never recorded.** PRATIQUE was first entered as two nodes whose spans crossed. The harness rejected the decision, and the rejection left no line in `session.tsv`. The item was authored again as one node with two forms and one gloss.
- **Three supplement items had etymologies.** AJOUPA, ÉCRELET and HOURI are supplement blocks whose whole addition is an etymology. They are recorded negative with the note `etymology in supplement`, as the guidance now says.

`decomposition_protected_002` is its replacement: 100 blocks, seed 20261129, drawn on 29 November 2026. It was drawn with `--allow-dirty`, because the working tree contained untracked experimental files. None of them takes part in drawing a sample, so the recorded commit still identifies the code that drew it. It is to be authored under guidance version 3 before any model runs on it, and its items are kept out of every development discussion.

`decomposition_development_003` is 5,000 blocks drawn with the population's own seed, so it is the first 5,000 blocks of the population ordering. It has no gold. It is material for measuring agreement between models, for building the annotation pipeline, and for trying stage-two questions.

## Models

All local runs use Ollama with temperature and seed 0 and a JSON schema for the answer. qwen3.5 runs with thinking off, which leaves its answer format unenforced because of an Ollama bug (ollama/ollama#15260); it produces valid JSON almost every time anyway.

Five local models and Claude Opus were tried on 002 under prompt v3. qwen2.5:72b and qwen3.5:35b were the strongest local models. llama3.1:70b and mistral-small3.2:24b were worse in both precision and recall, and adding either to an agreement set lowered both its coverage and its precision. gpt-oss:20b mostly returned unparseable answers, probably because its reasoning, which can't be turned off, exhausted the answer budget. Opus did best, but the campaign aims at a deterministic method rather than at the most capable model.

The results on the rechecked 002 gold, for the two qwens:

| model | prompt | exact output | positive precision | positive recall | authoring failures |
| --- | --- | --- | --- | --- | --- |
| qwen2.5:72b | `decomposition-03` | 91 of 99 | 1.0 | 49/51 | 0 |
| qwen2.5:72b | `decomposition-05` | 90 of 98 | 1.0 | 50/51 | 1 |
| qwen3.5:35b | `decomposition-03` | 83 of 99 | 1.0 | 44/51 | 0 |
| qwen3.5:35b | `decomposition-05` | 87 of 97 | 0.979 | 47/51 | 2 |

Under `decomposition-05` the two models give the same answer on 84 of 99 items, and that shared answer is right on 83. qwen2.5 also runs faster under it than under `decomposition-03`, at 436 seconds against 493 for the sample.

`decomposition-04` wrote guidance version 3 out as sixteen rules, most of them saying what to leave out, and it cost qwen2.5 six true positives. Rules that tell a model to leave material out have repeatedly cost recall without gaining precision, which was already at or near 1.0. `decomposition-05` is `decomposition-03` with four small edits and four examples from the test corpus, and it is the prompt for the next runs.

Both qwens were also run over the whole population under `decomposition-03`, in random order, as `decomposition_population_n244769_seed20260906`: qwen2.5 at about 812 blocks an hour, which is 12.5 days in all, and qwen3.5 at about 2,156 an hour. They agreed on 80.2% of blocks, against 87% on 002. Most of the disagreement was in positive blocks, since the two agreed on 97% of qwen2.5's negatives. Those runs follow version 1 of the guidance, so they are superseded; the population is to be run again under `decomposition-05`.

`score.jl` counts node, form and gloss precision and recall only on items where both the gold and the prediction are positive. A prompt that loses a positive item also loses that item's nodes from the count, so the denominators differ from run to run. Compare prompts on exact output and positive recall instead.

## Error families

Reading random disagreements between the two qwens showed that their errors fall into a few families, each mostly made by one model or the other:

- **Littré's definition of the headword marked as a form-only node.** This is by far the largest family, and both models make it, sometimes on the same block (RAMIÈRE, IMMIXTION, PITE in the population; CHRIST and LAURÉ in 002, where every local model made it).
- **A definition attached as the gloss of the example after it,** so that a gloss comes before its form. This is mostly qwen3.5's.
- **Coordinated phrases split into fragments,** as in `Montrer de la douleur, de la joie, de la tristesse`. This is also mostly qwen3.5's.
- **Respective pairing recorded as two nodes,** which cross, and so fail at commit.
- **Words rewritten.** Most text the runner can't locate comes from one-letter typos, such as `Verset du blé`, `Glancer` and `Ragréeer`. Some is a common word substituted for a rarer one: `Lieutenant` for `Lieu situé` in PIGEONNIER's `Lieu situé sur une hauteur et comparé à un pigeonnier`.

A text the runner can't locate is better treated as a failure than repaired. PIGEONNIER's string is a definition of a sense of the headword, so a fuzzy locator would have matched it and committed the definition as a form.

Several of these families don't depend on the kind of block, so agreement rates were about the same for every kind except `rubrique_direct`. That is why classifying blocks by kind first, and writing a prompt for each kind, was set aside.

## Accepting model output

The aim is near-perfect precision on whatever is accepted automatically. Agreement between two models is evidence of reliability, not proof of correctness, since both can make the same mistake, as CHRIST shows. The proposed design:

- **Accept nodes, not blocks.** A node is accepted when both models produce it identically, and the rest of the block stays residual. The result is always a valid decomposition, because a subset of nodes that don't cross still doesn't cross, and it follows the guidance's principle that residual under-claims and stays recoverable. Where two nodes have the same forms but different glosses, the node is dropped rather than kept form-only, because a form-only node claims the form has no gloss. Under this design, review improves recall rather than being a precondition for the build.
- **Check the accepted nodes with token annotation.** The largest error family is a definition marked as a form, which mostly lacks the headword. But under version 3 a form can lack the headword too (FAIRE's `avoir affaire à`), so a node can't be dropped for that alone. A definition at the start of a block is still a safe target, because nothing in the block comes before it to cite it. A form-only node without the headword is dropped when it opens the block and another form follows it, and every other such node is flagged for review.
- **Don't rely on the headword alone.** A definition can contain the headword: figurative senses are often defined by comparison with the literal one, as in PIGEONNIER's `comparé à un pigeonnier`. Where the headword stands, and in what role, may separate the two.
- **Score deterministic rules as methods.** Supplement blocks that consist only of a heading, like FOUET's `FOUET. Ajoutez :`, number 5,098 in the population and can be predicted negative by rule. The rule is a method like any other, and 002's FOUAILLE and FOUET test it.

## Annotation

The checks need lemmas, part-of-speech tags and morphology, but not dependencies. The tag is what makes a lemma match trustworthy: VERS in `sont en vers libres` is a noun, and only the tag tells it from the preposition. The same goes for SON, PAS, POINT, OR and TON.

The existing `data/conllu/` can't be reused for this. It covers only indents, and at most 36% of those in a.xml. It prefixes each indent with its headword, which spoils the tagging of the first tokens: in a.xml, `A:` was tagged as the preposition *à*. It predates the current projection, and it has no offsets into the classification surface.

The plan is to annotate the projected target of every block afresh, keyed by file and surface hash:

- CoreNLP splits sentences, because Stanza's own splitter breaks at semicolons. Splits after Littré's abbreviations, such as `voy.`, `Fig.`, `t. III, p. 83` and `v. a.`, are then rejoined.
- Stanza with the GSD treebank does tokenization, multi-word tokens, tagging and lemmatization. GSD gave the best lemmas, tags and features in earlier comparisons.
- The headword isn't prepended to the text, and every token keeps its character offsets in the target.

The first experiment is to tabulate headword use, by lemma and tag, against each segment's role in the 001 and 002 gold. It should show how often a true form lacks the headword, how often a definition contains it, and how often a capitalized participle at the start of a fragment, like `Garni, orné de laurier`, is mistagged.

## Population counts

| what | blocks |
| --- | --- |
| a rejection phrase (`on ne dit pas`, `il ne faut pas dire`, `ne dites pas`, `ne doit pas dire`) | 136 |
| a supplement heading only (`… Ajoutez :`) | 5,098 |
| a supplement addition that starts with an etymology | 153 |

These are line counts over the population sample's `surfaces.jsonl`. The first is neither an upper nor a lower bound on blocks with a rejected construction. It misses citations that use no such phrase, like FAIRE's, and it may count matches in fields other than the target.

## Terminal punctuation

A form ending a sentence is recorded with its terminal period, because selection is by token. The recorded span over-reports what was meant, and downstream is not bound by it.

If the form text is a complete sentence, its terminal punctuation is part of what is quoted and stays. If the form is an isolated phrase, the terminal punctuation is a separator and is lifted to `<pc>`. One reason for this decision is corpus search, where CQL-style queries over multiword units, such as anchored patterns like `^[upos="VERB"] [lemma="un"] [upos="NOUN"]$` or length constraints, would be polluted by a trailing period. Sentence-internal separators between two constituents are lifted into `<pc>` unconditionally.

This makes *complete sentence or isolated phrase* a stage-two judgment: answerable about a node in isolation. It is the first branch of the later stage to arrive from a concrete need rather than from design, and it does not track gloss presence — `Ce qui tombe dans le fossé est pour le soldat` and `La base du traité fut l'uti possidetis` are complete clauses and both are glossed.

Open: where the trim happens depends on which artifact corpus search runs over. If it runs over the TEI or the database built from it, render-time trimming suffices and the gold stays as recorded. If it runs over the adjudication spans, the trim has to reach the record.

## Numbered indents

Roughly 1,463 `<indent>` elements begin with a digit and a period, 459 of them sequence starts, concentrated in REMARQUE with SYNONYME and SUPPLÉMENT AU DICTIONNAIRE also represented. The enumerator renders as `@n` on the `<sense>`, with its trailing period dropped as formatting.

Lifting it out of the projected target, as `semantique/domaine` markers already are, would stop sentence segmenters splitting after `1.` and stop the adjudicator leaving a one-token residual on every numbered indent, as DISPUTER did. It is deferred: it changes the projection text, requires rebuilding the segment map that anchors projected spans to source offsets, and changes the surface hash of every numbered indent, and its main benefit only matters once something automated segments.

The counts in the original survey (457 against 459 sequence starts, 371 REMARQUE against 386 by XPath) are consistent with nested rubriques, since the survey assigned the nearest preceding rubrique while `ancestor::` matches any.

## Supplement etymologies

The population excludes ÉTYMOLOGIE rubriques, but a block in the SUPPLÉMENT AU DICTIONNAIRE can carry an etymology of its own, introduced by `ÉTYM.` after `Ajoutez :`. The rubrique is identified correctly; the etymology is embedded in it. For now such blocks are recorded negative with a note. If ordinary etymological rubriques are excluded on semantic grounds, these should eventually be treated the same way, but changing the population means a new population version and redrawing its samples, so it waits until its size matters.

## Next

1. Author `decomposition_protected_002` under guidance version 3.
2. Run both qwens with `decomposition-05` on `decomposition_development_003` and on `decomposition_protected`, and compare them.
3. Build the annotation pipeline and run the first experiment on 001 and 002.
4. Add node-level agreement to `agreement.jl`, then try the definition repair and the heading-only supplement rule as methods.
5. Try narrow stage-two questions on development material.
6. Decide on the full population run under `decomposition-05`.
