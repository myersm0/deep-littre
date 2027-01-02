# Decomposition: samples and findings

Working notes on the `decomposition` pass: the samples drawn so far, how models have done on them, how their output is to be accepted, what they suggest about the later characterization stage, and what is still open. The adjudication rules themselves are in [`decomposition-guidance.md`](decomposition-guidance.md).

## The pass

`decomposition` is declared but not current: it is authorable through the harness and validated against the store, but closure, scope application, and coverage do not consult it, so a decomposition record has no effect on the build. It emits `CitedForm` nodes over the `decomposition_blocks` population, which is `structural_blocks` less any block in a HISTORIQUE or ÉTYMOLOGIE rubrique. See *Pass contract* in [`../architecture/adjudication-authoring.md`](../architecture/adjudication-authoring.md).

The question has widened four times since the pass was declared. Guidance version 1 counted only stretches illustrating usage of the headword. Version 2 added any sentence that uses the headword, including factual asides. Version 3 added any concrete string the text cites, including rejected constructions and strings without the headword. Version 4 adds spellings and inflected forms of the headword that the text names, a bare headword given as a shortened alternative, and the headword with a determiner and a defining apposition; it also lets a whole sentence be a gloss, and settles that another word named as a synonym, another name or a replacement stays residual, as does a stated relation. Version 5 makes the headword with a determiner a form whether or not anything after it defines it. Each step removed a judgment that had been hard to make consistently, and moved it to the later stage.

## Two stages

Decomposition records cited forms and their glosses. A separate, later stage characterizes each form/gloss pair, and only its verdicts become pipeline constructs — a `relatedEntry`, a `homonymicEntry`, or nothing finer than the default carrier in section 16 of [`../tei-lex0-examples.md`](../tei-lex0-examples.md).

Each judgment in the later stage must be a predicate on the material, not on the path. *Does the headword appear in the form?* can be answered about any node in isolation. *Does it decompose cleanly?* can only be answered inside a particular cascade, and gold authored against it dies when the cascade is re-rooted. Most of the work is routing, which doesn't need labels; the labelling budget goes only where a person must read and decide.

The judgments are better treated as independent axes, since several can be applicable. E.g., a rejected construction can also be a multiword expression, and a proverb can also be a complete sentence. Some candidate axes:

- **linguistic shape:** word, phrase, clause, sentence;
- **lexical status:** lexicalized expression, productive construction, ordinary compositional use;
- **discourse function:** illustration, factual assertion, metalinguistic citation;
- **acceptability judgment:** licensed, rejected, disputed, unspecified;
- **source of the judgment:** Littré, a cited authority, unspecified.

These are preliminary. Linguistic shape should come mostly from token annotation. The others need context: AMBITION reports Laveaux's rejection of a construction and then overturns his rule, so labelling the construction *rejected* would misrepresent the entry. The label set is still to be induced from what decomposition produces, not designed in advance.

Because rejected constructions are forms, the later stage also bears on publication. A rejected construction shouldn't be rendered so that it looks like an ordinary usage example. A cue-phrase flag (`on ne dit pas`, `il ne faut pas dire`) can mark a block as needing characterization, but it can't establish that a form is rejected, and its absence doesn't establish that a form is ordinary usage.

Named spellings and inflections raise the same concern: until the later stage runs, they shouldn't be rendered as though they were ordinary usage examples.

## Samples

Every gold record in the three scored development samples says `human/decomposition-guidance@4`. All three were rechecked against version 4 in December 2026, and the records that version 4 changed were authored again. They are still to be rechecked against version 5. `decomposition_protected_003` was rechecked against version 5 on 1 January 2027, and no record changed.

None of the three development samples is protected anymore. Each has been iterated on many times while the guidance and prompts were developed, so its scores are optimistic, and each item is worth about one percentage point. `decomposition_protected_003` is the only sample that has shaped neither the guidance nor a prompt.

`decomposition_development_001` was a practice run, to see whether the pass and tooling were ready. 40 items, all recorded: 16 `variante`, 9 `indent`, 15 `rubrique_indent` (8 ÉTYMOLOGIE, 5 HISTORIQUE, 1 REMARQUE, 1 PROVERBES). 12 positive, 28 negative, none unresolved. After two corrections — COUFIQUE's gloss had crossed a sentence boundary, and DISTINGUÉ's two examples became two nodes — 14 nodes, 10 glossed and 4 unglossed. Its records carry `human/pilot` and haven't been rechecked.

It was drawn before the population excluded HISTORIQUE and ÉTYMOLOGIE. 13 of its negatives are century markers, etymological cross-references, and language-form lists, recorded as `negative` in the sense of *no cited forms*; the exclusion stales all thirteen, which was the intent. Without them the positive rate is roughly 44%. The population version was deliberately left at 1, so 001's manifest names the same population version as later samples while its population hash differs. The remaining 27 records are still usable as development material.

`decomposition_development_002` is the first sample drawn from the current population. Ninety-nine of one hundred items were recorded: the DUCHESSE patch, applied mid-sample and confirmed against the print, shifted offsets in `d.xml`, and one later item in that file could no longer be located. Rates from this sample have denominator 99. Version 4 changed none of its answers: 51 positive, 48 negative, 62 nodes, 35 of them glossed.

`decomposition_development_004` was drawn on 4 October 2026 as the first protected sample, `decomposition_protected`, and authored between October and November. Several guidance rulings were settled on its items while it was being authored, so it was demoted to development. It was renamed on 8 December 2026; its manifest records the name it was drawn under. Version 4 changed DIEU-CONDUIT, FALLOIR, MASSÉ, MIMIQUE, MOIRES, PIERRE and PROSTOMIDE, and its gold now has 47 positive and 53 negative items, with 59 nodes, 27 of them glossed. Three more things happened while it was authored:

- **The manifest said `development`.** It was drawn with that role by mistake, and `adjudicate_sample.jl` then wrote its gold under `development/`. That is why the authoring tool now takes the gold location from the manifest's role.
- **One item was never recorded.** PRATIQUE was first entered as two nodes whose spans crossed. The harness rejected the decision, and the rejection left no line in `session.tsv`. The item was authored again as one node with two forms and one gloss.
- **Three supplement items had etymologies.** AJOUPA, ÉCRELET and HOURI are supplement blocks whose whole addition is an etymology. They are recorded negative, as the guidance says, though their records don't yet carry the note `etymology in supplement`.

`decomposition_development_005` was drawn on 29 November 2026 as `decomposition_protected_002`, to replace it: 100 blocks, seed 20261129, drawn with `--allow-dirty` because the working tree contained untracked experimental files, none of which takes part in drawing a sample. It was authored under version 3 before any model ran on it. Its items were then reviewed one by one with a model assistant, and version 4 of the guidance quotes several of them, so it was demoted to development on 5 December and renamed on 8 December. Version 4 changed BAVOLET, PLEURE-MISÈRE, TOURBE and WARIE, and its gold has 52 positive and 48 negative items, with 74 nodes, 29 of them glossed.

`decomposition_development_003` is 5,000 blocks drawn with the population's own seed, so it is the first 5,000 blocks of the population ordering. It has no gold. It is material for measuring agreement between models, for building the annotation pipeline, and for trying stage-two questions.

`decomposition_protected_003` is 200 blocks drawn at random from the whole population on 8 December 2026, with seed 20261208 and `--allow-dirty` for the same reason as 005. All 200 were authored under version 4 by 15 December, before either model of the pair had run on it. It is what the accuracy of the pair's agreed answers will be reported on.

`decomposition_population_n244769_seed20260906` is the whole population in random order, and `decomposition_population_n244769_seed20260906_abc` is its 51,762 blocks whose headwords begin with A, B or C, in the same order and with the same item ids. See *Running the population in segments* in [`benchmark-regime.md`](benchmark-regime.md).

Three samples are drawn from the blocks where gemma4 and qwen4 disagree on A–C, by kind of disagreement, such as *forms differ* or *only one model failed*. Opus resolves these blocks, so they are what it is tuned and judged on.

`decomposition_disagreement_development_001` is 150 blocks whose headwords begin with A or B, drawn on 22 December 2026 with seed 20261222 from a frame of 1,925 disagreements. 21 of them have gold, authored under version 5.

`decomposition_disagreement_protected_001` is 100 blocks whose headwords begin with C, drawn the same day with seed 20261223 from a frame of 2,142. The 98 C blocks that had already been looked at in review were left out of the frame. It was drawn with `--allow-dirty` for the same reason as 005.

`decomposition_disagreement_development_002` is every disagreement between the two A–C runs after both were replayed under the present locating rules: 4,062 blocks, drawn on 1 January 2027. The 104 disagreements that belong to a protected sample were left out, so that Opus's answers on it can be read freely. It isn't gold material. It is what Opus answers for the accepted set.

## Models

### Earlier prompts

Five local models and Claude Opus were tried on 002 under prompt v3. qwen2.5:72b and qwen3.5:35b were the strongest local models. llama3.1:70b and mistral-small3.2:24b were worse in both precision and recall, and adding either to an agreement set lowered both its coverage and its precision. gpt-oss:20b mostly returned unparseable answers, probably because its reasoning, which can't be turned off, exhausted the answer budget.

Both qwens were run over the whole population under `decomposition-03`. They agreed on 80.2% of blocks, against 87% on 002, and most of the disagreement was in positive blocks. Those runs follow version 1 of the guidance and are superseded.

Two lessons from prompt development still hold. Rules that tell a model to leave material out have repeatedly cost recall without gaining precision: `decomposition-04` wrote version 3 out as sixteen rules, most of them exclusions, and lost qwen2.5 six true positives. And a longer prompt tends to degrade performance with the local models.

### `decomposition-06` on the rechecked gold

Block-level errors, authoring failures counted:

| model | 002 | 004 | 005 | total |
| --- | --- | --- | --- | --- |
| Claude Opus | 3/99 | 4/100 | 1/100 | 8/299 (2.7%) |
| gemma4:31b | 4/99 | 9/100 | 6/100 | 19/299 (6.4%) |
| qwen4:35b-a3b | 6/96 | 11/100 | 6/100 | 23/296 (7.8%) |
| qwen3.5:35b, thinking | 8/99 | 9/100 | | |
| qwen3.5:35b, no thinking | 11/99 | 17/100 | 27/100 | 55/299 (18%) |
| qwen2.5:72b | 12/99 | 20/100 | 18/100 | 50/299 (17%) |

Three blocks of 002 weren't run by qwen4. Eight of its 23 errors are authoring failures, all of the same kind; if a retry fixed them, it would err on 15 of 296 (5.1%). Gemma had one authoring failure.

### The pair

`gemma4:31b` is Google's dense 31B model, 19 GB in the Ollama library at Q4_K_M, ID `92808281a855`. `qwen4:35b-a3b` is Qwen's mixture-of-experts model, released 3 December 2026, with about 3B of its 35B parameters active per token; it is 35 GB, ID `8669a5d169d3`. Both are Apache 2.0, and both fit in the 64 GB of the MacBook the runs use. Open weights can be archived with the release, so the method stays reproducible after an API model is retired.

The gold runs used `--max-answer-tokens 16384 --context-length 32768 --seed 20261207`, temperature 0.0 and thinking at the model default. At the default, both models think on every block, but briefly: on 004 the median thinking was 294 characters for qwen4 and 725 for Gemma, and the longest 7,437 and 10,365. The population runs pass `--think on`, which behaves the same and says so in the run record.

On 005, qwen4 ran at 30.1 blocks a minute and Gemma at 10.5. Over the A–C subset qwen4 ran at about 28 and Gemma at about 9.

### `decomposition-07`

`decomposition-07` is `decomposition-06` plus 44 words, and is the prompt for the whole population. It says that an etymon or a word from another language is not a form. After the rule on factual remarks, it says that a sentence that only talks about the word itself, its spelling, gender, construction or history, is not a form even when it names the headword, while the expressions it cites are, with NI's sentence as the example. And it drops "When unsure whether something is a form, leave it out." The aim puts recall first, and with a pair, an omission both models make is silent, while a doubtful inclusion becomes a disagreement that gets resolved.

On the three development samples, block-level errors with authoring failures counted:

| | `decomposition-06` | `decomposition-07` |
| --- | --- | --- |
| gemma4:31b | 19/299 | 12/299 |
| qwen4:35b-a3b | 23/296, 8 of them failures | 19/299, no failures |
| the pair gives the same answer | about 90% | 279/299 (93.3%) |
| the pair gives the same wrong answer | 5 | 4 |

Two of Gemma's gains, AJOUPA and HOURI, come from the rules rather than the prompt. Gemma's false forms fell to three, so dropping "leave it out" didn't make it include more. qwen4's decided errors rose from about 14 to 19, mostly extra forms in 005. Of its new errors there, POINT follows from the clause that cited expressions are forms: it marked `Suisse de nation` and `suisse de porte` in Littré's remark about the pun. EAU and BLANC take a gloss as a second form, and PLEURE-MISÈRE leaves out `Des`, which is a defensible reading of "the named string alone".

A–C was first run with `decomposition-06` and is being run again with `decomposition-07`, so that every segment of the population uses the same prompt, models and settings. The earlier runs stay in their own directories and are superseded.

### qwen3.5 with thinking

With thinking on, temperature 0.6 and seed 20261206, qwen3.5:35b erred on 17 of 199 blocks of 002 and 004 together, against 28 without thinking, and its errors on definition-only blocks nearly disappeared. It took about two minutes a block, which would put the population at most of a year on the MacBook. The pair does better at a small fraction of the time.

### Claude Opus

With `decomposition-06`, Opus is still the most accurate model. Its errors are of kinds judged tolerable: back-references marked again (FAIRE, TIRER), DAMNÉ's elliptical coordination split, a stated relation taken as a form or gloss (PIERRE, TOURBE), PHRYGIEN's gloss run past `;`, and AJOUPA's supplement etymology.

`score.jl` counts node, form and gloss precision and recall only on items where both the gold and the prediction are positive. A prompt that loses a positive item also loses that item's nodes from the count, so the denominators differ from run to run. Compare methods on exact output and positive recall instead.

## Error families

Errors that lose or invent a form count for more than errors that misplace the end of a gloss or misread a relation, since the aim is that every cited form is accounted for.

- **Littré's definition of the headword marked as a form-only node.** qwen2.5's largest family under `decomposition-06`, 19 of its 50 errors, 11 in blocks that contain only a definition and 8 in definitions before examples; much of it sits in blocks that look easy. It nearly disappears with qwen3.5 thinking and is absent from qwen4. Gemma keeps it: VOULOIR's `Être en volonté de.`, IMPITOYABLEMENT, ROGATOIREMENT, LAME, PRINCIPALITÉ, and RÉPANDRE's `Il se dit des bruits, des nouvelles.` Several of these contain the headword or its stem.
- **Lists split, merged or rebuilt.** qwen4's commonest decided error: CENTRE's gloss taken as two more forms, GRÂCE's two forms merged into one span, RÉGENT, BAVOLET and DAMNÉ split. Under `decomposition-05` it was mostly qwen3.5's.
- **Gloss boundaries.** Every model: PHRYGIEN's gloss run past `;`, POISSON's `(avec une majuscule)` kept inside the form, TORTU's gloss folded into its form, LAISSER.
- **A stated relation taken as a gloss.** PIERRE, TOURBE, MOITIÉ and MOIRES's `prononcé mères`. Opus makes it too.
- **Back-references marked again.** FAIRE and TIRER. Opus makes it too.
- **Named spellings and inflections missed, or recorded with their frame.** WARIE, MOIRES, FALLOIR, DIEU-CONDUIT; mostly the qwens before qwen4.
- **Words rewritten.** Most text the runner can't locate comes from one-letter typos, such as `Verset du blé`, `Glancer` and `Ragréeer`. Some is a common word substituted for a rarer one: `Lieutenant` for `Lieu situé` in PIGEONNIER's `Lieu situé sur une hauteur et comparé à un pigeonnier`.

A text the runner can't locate is better treated as a failure than repaired. PIGEONNIER's string is a definition of a sense of the headword, so a fuzzy locator would have matched it and committed the definition as a form.

Several of these families don't depend on the kind of block, so agreement rates were about the same for every kind except `rubrique_direct`. That is why classifying blocks by kind first, and writing a prompt for each kind, was set aside.

### Malfunctions and wrong answers

Some errors are malfunctions, which the harness catches: the answer comes back as an authoring failure, never as a plausible decomposition, so it can be retried. qwen3.5 with thinking copied forms from the prompt's examples into very short blocks (HUMANISER answered with `Brochant sur le tout`, DÉCOINCER with `Bâtir sur la boue`), output FAIRE's and NATION's nodes twice, and put PIERRE's form inside the gloss it gave. With `decomposition-06`, all eight of qwen4's authoring failures on the development samples were a positive outcome with no nodes, on easy blocks: CONSEIL, MONTAGNE, ÉVAPORÉ, ENTRE, PROSTOMIDE, PARVIS, NOTARIÉ and CIMENTER.

The others are wrong answers that look right, and only a second opinion or a person catches them. That difference is what made retrying worth building, and agreement worth relying on. With `decomposition-07` and the retry, qwen4 has no authoring failures left on the development samples.

## Accepting model output

The population is decomposed by `gemma4:31b` and `qwen4:35b-a3b` with `decomposition-07`, and where they give the same answer for a block, that answer is accepted. Blocks that a rule decides never reach the models; see *Answering by rule* in [`benchmark-regime.md`](benchmark-regime.md). After an authoring failure, each model tries once more at temperature 0.6.

The aim for the population is virtually complete accuracy and recall. Above all, every cited form should be accounted for; decomposing it exactly by the guidance matters only slightly less. So blocks where the models disagree, and authoring failures that the retry doesn't fix, are resolved by a further method, not settled by a default. Defaulting to residual — answering negative when the outcomes differ, keeping only the shared nodes when the spans differ — was considered and rejected, because it drops forms that one model got right. The node-level acceptance proposed earlier is that default, and is set aside for the same reason.

The two models' weak spots barely overlap. With `decomposition-06`, qwen4 got right every one of Gemma's false forms that it ran, and Gemma got right every one of qwen4's authoring failures. With `decomposition-07`, the pair gives the same answer on 279 of the 299 development blocks, and that answer is wrong on four. Three of those are the same blocks as with `decomposition-06`, TORTU, FAIRE and PHRYGIEN, and all four are of kinds that Opus also makes or that have been judged tolerable.

Over A–C with `decomposition-06`, `agreement.jl --rules` set aside 3,011 blocks decided by rule. Of the 48,751 it compared, the models agreed on 88.0%. Of the 12.0% that went to review, 1,681 were failures, 1,442 of them qwen4's (3.0% of its blocks), so after retries about 9% would remain. By kind of block, `rubrique_indent` agrees on only 63.5%, but it contributes only about 1,080 disagreements, against about 2,370 from `indent` and 2,190 from `variante`. Gemma includes more than qwen4 does: where the outcomes differed, Gemma was the one answering positive 710 times against 240, and where one side had extra nodes, they were Gemma's 512 times against 175.

These figures come from development samples and from agreement without gold. `decomposition_protected_003` gives the first honest measure. No check yet catches the blocks where both models give the same wrong answer.

## Decided against

- **Matching the headword's letters, or its lemma, to route blocks or check answers.** Letter matching isn't accurate enough, and lemmatization has systematic weak spots.
- **Routing blocks by difficulty, with a prompt section for each kind of difficulty.** An external classifier separated easy blocks from hard ones well, but the flags that mattered most for the local models were the ones it answered worst. The idea was set aside once the newer models stopped making most of the errors the sections were meant to fix.
- **Fine-tuning a local model on Opus's labels.** Set aside in favour of routing by difficulty, and then of the pair.
- **Counting a use of the headword inside a definition as a form,** as in PIGEONNIER's `comparé à un pigeonnier`. It occurs in one or two of the 299 gold blocks, it would need a ruling on how far such a form extends, and a rule that something inside a definition is a form risks feeding the commonest error, a definition taken as a form.
- **Dropping a gloss that comes before its form.** The guidance used to keep such text residual, and removing the gloss from a model's answer was considered on 31 December 2026. A quick reading of the 60 cases over A–C, 33 from Gemma and 27 from qwen4, found that 33 were real definitions printed before the form they define, such as `d'un homme qui chante mal, qu'il a une voix de coquâtre`. ARTICLE, in the population, is another example. Only eight blocks were in both models' lists, and the two gave the same answer in four of them, so the rest go on to be resolved as disagreements. The guidance now allows such a gloss without requiring it. The prompt doesn't mention it.
- **More prompt tuning after `decomposition-07`.** Narrowing the clause that POINT tripped on might win back one block, but the development samples are too small to show it.
- **Rewording the prompt's examples for clarity,** for instance dropping `markers` and `entry_nature` from them. About 30% of real blocks have markers, against 2 of the 11 examples, which isn't much of a skew.
- **Settling disagreements by a default.** See *Accepting model output*.

## Annotation

Token annotation is no longer part of accepting model output. It is still needed for corpus search, where queries run over the lemmas, tags and morphology of cited forms, and for the later stage, where linguistic shape should come mostly from it. Lemmas, part-of-speech tags and morphology are needed, but not dependencies. The tag is what makes a lemma match trustworthy: VERS in `sont en vers libres` is a noun, and only the tag tells it from the preposition. The same goes for SON, PAS, POINT, OR and TON.

The existing `data/conllu/` can't be reused for this. It covers only indents, and at most 36% of those in a.xml. It prefixes each indent with its headword, which spoils the tagging of the first tokens: in a.xml, `A:` was tagged as the preposition *à*. It predates the current projection, and it has no offsets into the classification surface.

The plan is to annotate the projected target of every block afresh, keyed by file and surface hash:

- CoreNLP splits sentences, because Stanza's own splitter breaks at semicolons. Splits after Littré's abbreviations, such as `voy.`, `Fig.`, `t. III, p. 83` and `v. a.`, are then rejoined.
- Stanza with the GSD treebank does tokenization, multi-word tokens, tagging and lemmatization. GSD gave the best lemmas, tags and features in earlier comparisons.
- The headword isn't prepended to the text, and every token keeps its character offsets in the target.

## Population counts

| what | blocks |
| --- | --- |
| a rejection phrase (`on ne dit pas`, `il ne faut pas dire`, `ne dites pas`, `ne doit pas dire`) | 136 |
| a supplement heading only (`… Ajoutez :`) | 5,098 |
| a supplement addition that starts with an etymology | 153 |
| a headword beginning with A, B or C | 51,762 |

The first three are line counts over the population sample's `surfaces.jsonl`. Over A–C, the rules decide 3,011 blocks, 5.8% of the subset. The first is neither an upper nor a lower bound on blocks with a rejected construction. It misses citations that use no such phrase, like FAIRE's, and it may count matches in fields other than the target.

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

The population excludes ÉTYMOLOGIE rubriques, but a block in the SUPPLÉMENT AU DICTIONNAIRE can carry an etymology of its own, introduced by `ÉTYM.`, in either order with `Ajoutez :` (`X. Ajoutez : - ÉTYM.` or `X. - ÉTYM. Ajoutez :`). Such blocks are negative with the note `etymology in supplement`, and in the population run the rule `supplement_etymology` answers them. If ordinary etymological rubriques are excluded on semantic grounds, these should eventually be excluded the same way, but changing the population means a new population version and redrawing its samples, so it waits until its size matters.

## Open

- **Resolving disagreements.** Which model to believe seems to depend on the shape of the block: qwen4 on definition-only blocks, either on lists. Candidates are rules by shape, a third model, an external classifier's flags as a tie-breaker, a prompt that asks for specific checks in the thinking, and more thinking or several samples at a higher temperature on the disagreements only. Response time comes free with every answer and may help: answers that took more than about a minute are mostly commentary blocks where the models disagree. Whatever is chosen has to resolve each disagreement correctly, not just conservatively. It is to be developed on a sample of `decomposition-07` disagreements from A and B, and judged on one from C after it is frozen; see *Stratified samples* in [`benchmark-regime.md`](benchmark-regime.md). No tool draws such a sample yet.
- **Agreed errors.** Nothing yet catches the blocks where both models give the same wrong answer, 4 of the 299 development blocks with `decomposition-07`.
- **Gaps in the guidance.** A reading of slow population blocks turned up shapes the guidance doesn't settle. Until a later version does, they take the residual default with a note. They are a definition with a copula after the headword and a determiner (`La conserve est une confiture…`); Old French inflections of the headword (ARDRE's `je ards`), where the rule for named forms and the rule for older French conflict; respellings that show pronunciation (`avan-z-hier`, MOIRES's `prononcé mères`); the heading of a comparison block (`ACCABLER, OPPRIMER, OPPRESSER.`); and whether the headword is mentioned or used when it stands for the concept (CHAGRIN's `le chagrin n'a point d'opposé`). The first and the last are the commonest in A–C's commentary blocks. If they turn out to be a large share of the disagreements, they are the first candidates for a version 6.
- **The wrong copy of a repeated string.** The runner locates each span as the first occurrence of its text after the previous constituent, so an answer can land on the wrong copy, as with CHAUD's `le chaud du jour`.
- **Feeding the build.** Accepted records have to become production records under `data/adjudication/`, and the resolver and renderers have to consume them, as section 16 of [`../tei-lex0-examples.md`](../tei-lex0-examples.md) describes for TEI. A gloss can come before its form, which the present code doesn't allow for: `separator_between` in `derive.jl` returns nothing when the gloss comes first, so the text between the two is lost, and the TEI writes the form before the definition whatever the printed order. Adding `decomposition` to `current_passes` as it stands would un-close every block it hasn't examined, so it needs a path of its own. Since the population is released a segment at a time, the TEI and the database have to represent partial coverage from the start: blocks that are decomposed, by agreement or by rule; disagreements not yet resolved, which go out marked as pending; and blocks not yet run. A block not yet decomposed must be neither negative nor missing.

## Next

1. Let Gemma's `decomposition-07` pass over A–C finish, expected on 18 December, and run `agreement.jl` on the two runs.
2. Recheck the gold of all four samples against guidance version 5, and rescore the `decomposition-07` development runs against it.
3. Run the pair on `decomposition_protected_003` and score it.
4. Draw the disagreement samples from A–C, choose and freeze a method for them, and only then author the protected one.
5. Represent decomposition in the TEI and the database, with partial coverage, and release A–C. Work on the rest of the classification at the same time.
6. Before the rest of the population, which runs in a new environment, check that a few finished A–C blocks get the same answers there, and start recording Ollama's version and the models' IDs in each run.
7. Run D–Z in January, in segments of 15,000 to 25,000 blocks, each released when it is done. D–Z is 193,007 blocks, and if the rules decide 5.8% of them as they did in A–C, about 181,800 go to the models.
8. Build the annotation pipeline for corpus search.
