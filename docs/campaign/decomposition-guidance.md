# Decomposition: adjudication guidance

Guidance version 3, 2026-11-29. It replaces version 2 (2026-11-28) and version 1 (2026-09-27). Records authored under this text should name it in `decision_procedure` as `human/decomposition-guidance@3`. The records in `decomposition_development_001` and `decomposition_development_002` carry `human/pilot` and were authored while version 1 was being worked out. *Changes from earlier versions*, at the end, lists which earlier records each revision can affect.

The examples here come only from development material and the test corpus, never from a protected sample. Some rulings were settled while a protected sample was being authored; where no development item shows the shape, the shape is described instead.

A revision that would change an answer bumps the guidance version, not the pass version. See *Experiment provenance* in [`benchmark-regime.md`](benchmark-regime.md).

## The question

> Which stretches are cited forms, and which text, if any, glosses each?

A **form** is one of two things:

- a stretch that uses the headword, such as a full sentence, a multiword expression, a collocation, or a bare pronominal like *Se défendre*;
- a concrete linguistic string that the surrounding text cites, whether or not it contains the headword.

A **gloss** is text defining a form.

Decomposition identifies the cited material. It doesn't assert that the material is acceptable, idiomatic, attested in ordinary usage, or endorsed by Littré. What kind of thing a form is — sub-lemma, voice variant, example, proverb, translation equivalent, encyclopedic remark, rejected construction — and what Littré claims about it are questions for a later stage; see [`decomposition-notes.md`](decomposition-notes.md).

A gloss glosses the form, not the headword. In BANQUE, `maison qui s'occupe principalement des opérations de banque` defines `Maison de banque`, so it is a gloss. In DISTINGUÉ, `Qui porte le caractère de la distinction, de l'éminence` defines the headword, and the trailing examples `Un personnage distingué.` and `Des savants distingués.` are not glossed by it, so the item is two form-only nodes with the definition as residual. The TEI carrier enforces the same line independently: `<gloss>` is admitted inside `cit` and `<def>` is not.

Roughly a third of nodes have no gloss.

## Using the headword and mentioning it

A sentence that uses the headword is a form wherever it stands in the block, including a factual aside at the end of an entry. COUFIQUE ends with `L'écriture coufique n'a pas de points diacritiques.`, which uses the headword as an adjective, so it is a form-only node. Whether such a sentence is an illustration or an encyclopedic remark is left to the later stage.

Littré's own prose about the headword only mentions it, and it stays residual. That covers definitions and remarks that talk about the word, whether by name or by pronoun (`Il se dit…`, `On dit aussi…`, or a sentence beginning with the word itself followed by `se dit`). It also covers remarks that don't contain the headword at all, like MORELLE's `Ces deux pommes sont une variété de première saison` and LAINE's `Ces deux locutions ont vieilli.`

The headword with a determiner isn't a form by itself. A stretch of the shape *determiner, headword, comma, apposition*, in which the apposition says what the headword means, is a definition, and the whole stretch is residual.

The exception is a conventional name or title made of a determiner and the headword, such as the established designation of a particular document. There the determiner belongs to the name, not to the definition, so the name is a form and the description that follows it is its gloss. Decide this by what the name designates, not by capitalization, and don't extend it to every definition of a proper noun.

Use and mention matter only for Littré's own prose. A cited expression that mentions the headword, such as a saying about the word itself, is still a form: what Littré cites is the expression, and what the expression does with the word doesn't change that.

## Cited material

Littré cites constructions in order to illustrate, compare, prescribe or reject them. The commentary that does the citing is a **frame**, and the concrete strings it cites are forms. A frame is a relation in the sentence, not a fixed set of words:

- It can come before the forms and end in a colon, as in CHEVROTER's `Il est actif aussi :` or LIVRE's `On dit aussi en parlant de la musique :`.
- It can surround them, as in FAIRE's `Les écrivains ont hésité entre avoir affaire à, et avoir à faire à.`, which cites `avoir affaire à` and `avoir à faire à`. The first doesn't contain the headword, and it's still a form.
- It can be woven through them, as in AMBITION's `on ne dit pas, l'ambition de la gloire ; mais il régit les verbes et l'on dit, l'ambition d'acquérir de la gloire`.

A frame is syntactically incomplete until its forms arrive. That's what separates it from a definition, which is a complete predication about the headword and needs no form after it:

- ENLEVER's `Il se dit aussi pour accaparer.`
- TIQUEUR's `Il se dit des animaux domestiques qui ont contracté un tic.`

The test of a definition is whether the sentence says what the word means without any form following it. Matching on `se dit` or `aussi` collapses the two, because frames and definitions share that vocabulary.

Not every introducer is a frame. In the SUPPLÉMENT AU DICTIONNAIRE, `Ajoutez :` introduces an addition to the entry, not a cited construction. It's residual, and whatever follows it is judged on its own.

Only concrete strings are forms. An abstract rule or a description of a construction, like AMBITION's `ce mot ne régit pas les noms`, is residual, and so is the rest of the commentary around the cited strings.

Citing constructions doesn't make everything Littré mentions a form. Spelling variants, inflected forms discussed in grammatical commentary (a participle or a conjugated form named in order to describe the paradigm), and etyma keep their own treatment in other passes, and they stay residual here. The line is between a construction cited as something said and a word form named in order to describe the word.

## Rejected and disputed constructions

A construction cited as rejected, prohibited, disputed or superseded is a form like any other. Who made the judgment, and whether Littré agrees, are questions for the later stage, and the discussion of its status stays residual.

AMBITION shows why the judgment can't be read off the surface:

```
Suivant Laveaux, ce mot ne régit pas les noms : on ne dit pas, l'ambition de la gloire ; mais il régit les verbes et l'on dit, l'ambition d'acquérir de la gloire. Cette règle n'est pas bonne (voy. les exemples).
```

Laveaux rejects `l'ambition de la gloire` and licenses `l'ambition d'acquérir de la gloire`, and then Littré overturns the rule. The block is positive, with two form-only nodes. Marking only the licensed form would encode the judgment Littré rejects.

A form that recurs in the commentary as a reference back to a construction already cited is not marked again. FAIRE's later mention of `avoir affaire` is one example. In TIRER, `tirer le canon` reappears in the discussion of the construction; a further node would assert an independent citation that is not being made.

A grammatical remark that cites constructions without judging any is positive in the same way. TIRER is two form-only nodes, as is CHEVROTER.

## Nodes

One node per unglossed form. Several forms share a node only when they share a gloss, as in RENVERSÉ: `Un esprit renversé, une cervelle renversée, une tête renversée, un esprit, une cervelle, une tête troublée, jetée hors du sens.` is one node with three form constituents and one gloss. With no gloss, nothing binds forms together.

Forms that pair respectively with parts of one gloss take the same shape: one node with several forms and a single gloss. The typical case is two forms, coordinated or in sequence, followed by a single `c'est-à-dire` whose two halves gloss them in order. Recorded as separate nodes, each with its part of the gloss, the spans would cross, and the harness rejects that. Add the note `gloss pairs with forms respectively`, so the later stage can find these nodes.

Elliptical coordination is one form. LIVRE's `chanter, accompagner, lire la musique à livre ouvert` expresses three locutions with only the last written out in full; the others would need discontiguous spans, which the harness can't express. Record the whole coordinated phrase as a single form, which captures the text verbatim without asserting how it distributes. The same goes for a phrase whose later coordinands are bare complements, as in `Montrer de la douleur, de la joie, de la tristesse`: it's one form, not a form followed by fragments. This is not the RENVERSÉ shape, where each form is written out and is its own span.

Material belonging to another pass may sit between a form and its gloss, or between nodes, like a usage label in parentheses. That's fine: siblings under `<sense>` carry order without requiring contiguity.

## A definition before an example

A gloss follows its form. A definition that comes before an example defines the headword, so it is residual, never a gloss of the example. DISTINGUÉ is the model: its definition is residual, and the two examples after it are form-only nodes.

## Where a gloss ends

A gloss ends where the form is fully defined. If striking the remainder still leaves the form completely defined, the gloss was already over. In COUFIQUE, `caractères dont se servaient les Arabes avant le IVe siècle de l'hégire` fully defines `Caractères coufiques`, so the following sentence isn't part of it; that sentence is a form of its own, as described above.

The operative signal is binding, not punctuation. MORELLE's `autre variété de pomme à cidre, précoce, ronde et douceâtre` is bound to `Douce morelle d'Aumale` by apposition; the following `Ces deux pommes sont une variété de première saison` shifts subject and is bound to nothing in the block. Littré tends to begin a new sentence when the subject changes, so the sentence boundary is a correlate. The strike-the-remainder test is a proxy for binding and will fail where binding is ambiguous rather than where punctuation is.

Littré's glosses are appositive noun phrases. An independent declarative with a finite verb doesn't have the shape of a gloss, so it is never the continuation of one. Whether it's a form or residual is decided by the rules above.

A gloss span includes its introducing formula: `c'est-à-dire`, `pour dire`, etc.

A gloss needn't be a full definition. An equivalent that stands for the form, like the translation of a Latin locution in UTI POSSIDETIS or a synonymous expression given after a form, is a gloss.

A cross-reference is never a gloss. In `Médaille martelée, voy. MARTELÉ.`, `Médaille martelée` is a form-only node and `voy. MARTELÉ.` is residual: it says where the form is treated, not what it means.

## Residual

When uncertain whether material is a form or residual, take residual. Residual under-claims and stays recoverable.

A residual may be a non-constituent fragment, including one that opens mid-sentence. DISPUTER, `1. Disputer quelqu'un, pour dire lui faire querelle, n'est pas dans le Dictionnaire de l'Académie ; mais…`, leaves `, n'est pas dans le Dictionnaire de l'Académie ; mais…` once its subject is extracted. This is expected.

A residual may also refer outside its block. MORELLE's `Ces deux pommes` has no antecedent in the block, and AMBITION's `voy. les exemples` points elsewhere in the entry. Residual is still correct.

Framing formulas and definitions are both residual, as described under *Cited material*. Nothing hinges on telling them apart while authoring, but it matters at render. ENLEVER's `pour accaparer` has the shape of DISPUTER's `pour dire lui faire querelle` while attaching to the headword rather than to a form, so it's not a gloss.

## The supplement

Blocks from the SUPPLÉMENT AU DICTIONNAIRE often contain only the supplement's own heading, like FOUET's `FOUET. Ajoutez :`. Such a block is negative.

The population excludes ÉTYMOLOGIE rubriques, but a supplement block can carry an etymology of its own, introduced by `ÉTYM.` after `Ajoutez :`. Until the population is revised to treat these the same way, a block whose whole addition is etymological is negative, with the note `etymology in supplement`. A supplement block that adds senses or examples is decomposed like any other block, even if an etymology follows.

## Notes on judgment calls

Notes on recurring judgment calls should use the same wording each time, so that they can be found and counted later. The notes used so far:

- `gloss pairs with forms respectively`
- `etymology in supplement`

## Selection mechanics

Selections are token ranges against the displayed target (`2-5`, `5-end`) or literal substrings. Ranges use a hyphen; a comma falls through to substring matching. Token ranges are trimmed of trailing `,;:` and whitespace, so a form does not swallow the separator after it. Terminal periods are not trimmed: a phrase ending a sentence is recorded with its period, as CHEVROTER's `chevroter un trille.` and TIRER's `tirer des bombes, des obus.` are. That is not a claim, just an artifact of selection granularity; see *Terminal punctuation* in [`decomposition-notes.md`](decomposition-notes.md).

Answer `p` only when about to enter at least one form. A positive with no forms records nothing.

## Changes from earlier versions

Records authored under earlier versions may need re-adjudication where one of these applies.

From version 2 to version 3:

- **A cited construction was left residual because it was rejected or disputed, or because it doesn't contain the headword.** It is now a form. A block recorded negative on that ground, like AMBITION, becomes positive.
- **A cited expression was left residual because it only mentions the headword.** It is now a form.
- **A supplement block with only an etymology was recorded without the note.** Add `etymology in supplement`.
- **A conventional name made of a determiner and the headword was left residual.** It is now a form, glossed by its description.
- **A cross-reference was recorded as a gloss.** It is now residual, and its form is form-only.

From version 1 to version 2:

- **A trailing sentence that uses the headword was left residual.** Version 1's COUFIQUE ruling made these residual; they are now form-only nodes. Blocks recorded negative on this ground become positive.
- **A definition before an example was recorded as its gloss.** It is now residual, and the example becomes a form-only node.
- **The headword with a determiner was recorded as a form.** The whole stretch, apposition included, is now residual.

The respective-pairing shape and the elliptical coordination of bare complements make explicit what the harness and version 1 already required, so they shouldn't change any recorded answer.
