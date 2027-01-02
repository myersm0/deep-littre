# Decomposition: adjudication guidance

Guidance version 5, 2026-12-15. It replaces version 4 of 6 December. Records authored under this text should say `human/decomposition-guidance@5` in `decision_procedure`. The gold of `decomposition_development_002`, `decomposition_development_004` and `decomposition_development_005` (the last two drawn as `decomposition_protected` and `decomposition_protected_002`) was authored under version 3 and rechecked against version 4, and the gold of `decomposition_protected_003` was authored under version 4. The gold of `decomposition_protected_003` was rechecked against this version on 1 January 2027, and no record changed. The other three haven't been rechecked yet. *Changes from earlier versions*, at the end, lists what an older record is most likely to get wrong.

A revision that would change an answer bumps the guidance version, not the pass version. See *Experiment provenance* in [`benchmark-regime.md`](benchmark-regime.md).

Every example here comes from development material: the development samples, two of which were drawn as protected samples and later retired, or the test corpus in `test/corpus/`. None comes from a sample that is still protected.

## The question

> Which stretches are cited forms, and which text, if any, glosses each?

A **form** is either a stretch that uses the headword, or a concrete string that the text cites as a use of the language, even one without the headword. Most forms are of the first kind: these can be multiword expressions, a bare pronominals like *Se défendre*, or a whole sentence. FAIRE shows the second kind. In `ont hésité entre avoir affaire à, et avoir à faire à`, the text cites two constructions, and the first doesn't contain *faire*; both are forms. So is SUR's `il loge dans la rue Saint-Honoré`, which is cited to show the preposition to use instead of *sur*. So are the spellings and inflected forms of the headword described in *Words the text names*.

A **gloss** is text that defines a form. Everything else in the block is **residual**.

A gloss glosses the form, not the headword. In BANQUE, `maison qui s'occupe principalement des opérations de banque` defines `Maison de banque`, so it is a gloss. In DISTINGUÉ, `Qui porte le caractère de la distinction, de l'éminence` defines the headword, and the examples after it, `Un personnage distingué.` and `Des savants distingués.`, aren't glossed by it, so the item is two form-only nodes with the definition as residual. The TEI carrier draws the same line independently: `<gloss>` is admitted inside `cit` and `<def>` is not.

Nearly half of nodes have no gloss.

Decomposition asserts that a span is cited and that a span glosses it. It doesn't assert what kind of thing the pair is (sub-lemma, voice variant, example, proverb, translation equivalent, encyclopedic remark), whether a cited construction is acceptable, or who says so. Those questions belong to a later stage; see [`decomposition-notes.md`](decomposition-notes.md).

## Using the headword and mentioning it

A sentence that uses the headword is a form, whatever it does in the entry, and that includes a factual aside. COUFIQUE ends with `L'écriture coufique n'a pas de points diacritiques.`, and the supplement to ANGOISSE adds `La poire d'angoisse avait la forme d'une poire, s'introduisait dans la bouche ; et, une fois introduite, on la faisait ouvrir à l'aide d'un mécanisme spécial, de manière à produire le plus grand écartement possible des mâchoires.` Each is a form-only node. Whether such a sentence illustrates usage or states a fact is for the later stage to characterize.

Littré's own prose about the word only mentions it, and it stays residual. NI has both in one block:

```
Quand ni est répété, on ne met pas la particule point ou pas. On ne dit pas : Il ne faut pas être ni prodigue ni avare ; mais : Il ne faut être ni prodigue, ni avare. On ne dit pas : Ni la prudence ni l'humanité ne permettent pas une telle conduite ; mais : Ni la prudence ni l'humanité ne permettent une telle conduite.
```

In the first sentence, *ni* is the subject of a remark about the word, so that sentence is residual. In the four cited sentences, *ni* is used, and each of them is a form. Two of them are constructions that the text rejects, which doesn't change that; see *Rejected and disputed constructions*.

A definition that names the headword is a mention too. A sentence that opens with the bare headword followed by `se dit` or `s'écrit` is about the word: LIBERTÉ's `Liberté, se dit quelquefois pour licence poétique.` and MESSAGER's `Dans le même style, messagère se dit aussi de la renommée.` are residual. When a longer expression stands before `se dit`, that expression is a form, and what follows defines it. In LIBERTÉ's `Liberté grande, se dit, par plaisanterie, de quelque acte, de quelque parole trop peu réservée ou respectueuse.`, `Liberté grande` is a form and the rest is its gloss.

A definition of the headword stays residual even when the headword appears inside it, as it often does when a figurative sense is defined by comparison with the literal one. Letters of the headword inside another word don't count either: CHRIST's `Figure de Jésus-Christ attaché à la croix.` is a definition, and only `Un christ d'ivoire.` is a form.

The same goes for a gloss. A use of the headword inside a gloss is part of the gloss, never a form of its own. In EMPIRE, `L'empire d'Occident` is glossed by `la partie de l'empire romain, qui comprenait l'Italie, l'Espagne, la Gaule et la Bretagne`, and `empire romain` stays inside that gloss. The harness rejects a node inside a gloss in any case.

A quotation inside a remark is a form when it uses the headword, attribution or not. The supplement to VERGOGNEUX introduces a passage with `Voici le passage de Malherbe auquel Vaugelas fait allusion :`, and the passage, `La volupté, basse et contemptible, … ne peut être que sale et vergogneuse en son événement`, is a form-only node. The frame before it and the reference after it, `, Lexique, éd. L. Lalanne.`, are residual. Quotations marked up as citations aren't part of the block at all.

A remark that doesn't use the headword at all is residual: LAINE's `Ces deux locutions ont vieilli.`, and MORELLE's `Ces deux pommes sont une variété de première saison`.

Inside a cited expression, mention doesn't matter. A saying or a proverb about the word itself is cited as a whole, so it is a form.

## Words the text names

When the text names a spelling or an inflected form of the headword, that string is a form, even though it is only named and not used:

- a spelling, as in `Il vaut mieux écrire mœres`;
- an inflected form named in commentary, such as a plural given after `Au plur.`, as in `Au plur. Des dieu-conduit.`, a participle named in a remark on conjugation, like `fallant`, or a form of the other gender, as in WARIE's `On le trouve aussi au masculin, sous la forme wary.`

The form is the named string alone. What introduces it, such as `mieux écrire`, `Au plur.` or `sous la forme`, is a frame and stays residual. Such a form usually has no gloss of its own.

Another word or expression that doesn't use the headword, and that the text names as another name for what the headword names, as a synonym, or as the word to use instead, is residual. It relates the entry to another entry, and capturing those relations is for a later pass. An expression that does use the headword is a form like any other, whatever relation the text states, as RADE's `être en petite rade.` is (see *Glosses*). RÈGNE's `La triple couronne du pape, dite aussi trirègne.` is a definition followed by a variant name, and it is negative. In BIEN's `Avoir le bien, locution de politesse, en place de laquelle on dit plutôt aujourd'hui avoir l'avantage.`, `avoir l'avantage.` is residual. A definition that consists of another word is still a definition: RAVELIN's `Synonyme de demi-lune.` and ENLEVER's `Il se dit aussi pour accaparer.` are residual.

This is different from a construction whose use the text discusses, which is a form even without the headword, and even when it is offered as the better choice, as FAIRE's two constructions and SUR's `il loge dans la rue Saint-Honoré` are. What separates them is whether the text names a word or cites a use of the language.

Three more things stay residual:

- **The headword itself, named in Littré's prose.** NI's `Quand ni est répété` and LIBERTÉ's `Liberté, se dit quelquefois pour licence poétique.` name the headword, but the string adds nothing that the entry doesn't already have. The exception is a bare headword that the text gives as a shortened alternative of another form, as MOUCHE does (see *Nodes*).
- **An etymon, or a word from another language or from an older state of French,** unless it is a translation offered as a gloss. Etymologies are mostly outside the population anyway.
- **A use of the headword inside a definition or a gloss,** as described above.

Which kind a named form is (spelling or inflection) is for the later stage. Until it runs, these forms mustn't be rendered as though they were ordinary usage examples; see section 16 of [`../tei-lex0-examples.md`](../tei-lex0-examples.md).

## Frames and definitions

A **frame** is the part of a sentence that introduces forms or relates them to each other. It's a relation in the sentence, not a list of words, so it can come before its forms, surround them, or be woven through them:

- before: CHEVROTER's `Il est actif aussi :`, LIVRE's `On dit aussi en parlant de la musique :`, TIRER's `on emploie toujours le régime direct :`;
- around: NI's `On ne dit pas : … ; mais : …`;
- woven through: FAIRE's `ont hésité entre …, et …`.

What a frame introduces is a form, even when it's short or doesn't contain the headword. The exception is another word, one that doesn't use the headword, named as a synonym, another name or the word to use instead; it is residual with its frame, as described in *Words the text names*. A frame is incomplete until what it introduces arrives, and that is what separates it from a definition.

A **definition** is a complete predication about the headword, and it doesn't need a form:

- ENLEVER's `Il se dit aussi pour accaparer.`
- TIQUEUR's `Il se dit des animaux domestiques qui ont contracté un tic.`

The test of a definition is whether the sentence says what the word means without any form following it.

Frames and definitions are both residual, so nothing hinges on telling them apart while authoring. It matters at render, and matching on `se dit` or `aussi` collapses the two. ENLEVER's `pour accaparer` has the shape of DISPUTER's `pour dire lui faire querelle`, but it attaches to the headword rather than to a form, so it isn't a gloss.

A colon is a common sign of a frame, but it isn't the test. The supplement's `Ajoutez :` ends in a colon and isn't a frame, because what follows it is an addition to the entry, which can be anything.

## Nodes

One node per unglossed form. Several forms share a node only when they share a gloss, as in RENVERSÉ: `Un esprit renversé, une cervelle renversée, une tête renversée, un esprit, une cervelle, une tête troublée, jetée hors du sens.` is one node with three forms and one gloss. When there's no gloss, nothing binds forms together.

When several forms pair, in order, with the parts of one gloss, as in `A, B, c'est-à-dire a, b`, they are also one node with several forms and one gloss, with the note `gloss pairs with forms respectively`. Two nodes would cross, and the harness rejects that. The record doesn't claim how the gloss distributes, so this is the RENVERSÉ shape with a note.

A bare headword can be one of those forms when the text gives it as a shortened alternative of another form. In MOUCHE, `Mouche à miel` and `mouche` share the gloss `abeille.`, so they are one node with two forms, and the following `Élever des mouches.` is a node of its own.

A gloss belongs to one node. Two nodes can't share a gloss, and a form can't overlap its own node's gloss.

A form can have more than one gloss. BOUE's `Traîner dans la boue, traîner dans les rues boueuses. Fig. diffamer.` is one node with two glosses, `traîner dans les rues boueuses.` and `diffamer.` The label between them belongs to neither.

A node can sit inside another node's gloss, but nowhere else inside another node. In AIR's `Air confiné, désigne, par opposition à air libre, l'air des enceintes…`, `air libre` is a form of its own inside the gloss of `Air confiné`. A node can't take up the whole gloss. A mere use of the headword inside a gloss still isn't marked, as with `au plus` in PLUS below.

Elliptical coordination is one form. LIVRE's `chanter, accompagner, lire la musique à livre ouvert` expresses three locutions, and only the last is written out in full. The others would need discontiguous spans, which the harness can't express. Record the whole coordinated phrase as a single form, which captures the text verbatim without asserting how it distributes. This isn't the RENVERSÉ shape, where each form is written out and is its own span.

The shared part can come first instead. PRÉPARER's `Préparer un élève à un examen, un enfant à sa première communion.` is one form: `un enfant à sa première communion` shares `Préparer` with the phrase before it. It looks like an apposition after a form, which is the usual shape of a gloss, but it doesn't define anything, so it isn't one.

A form that recurs inside commentary as a back-reference to one just cited isn't marked again. In TIRER, `tirer le canon` comes back in the discussion of the construction; another node would assert an independent citation that isn't being made.

Material that belongs to another pass may sit between a form and its gloss, or between nodes. That's fine: siblings under `<sense>` keep their order without needing to be contiguous.

## Glosses

A definition that comes before an example is residual, never the example's gloss, because it defines the headword. LAURÉ reads `Terme de numismatique. Garni, orné de laurier. Tête laurée.`: `Tête laurée.` is a form-only node, and the definition is residual.

A gloss usually comes after its form. When Littré defines first and names second, as in `On dit d'un homme qui chante mal, qu'il a une voix de coquâtre.`, the text before the form may be recorded as its gloss, but it doesn't have to be. A definition of the headword before an example is still residual.

A gloss span includes its introducing formula: `c'est-à-dire`, `pour dire`, `veut dire`, `synonyme de`, and the like. In SUR's `Loger sur la rue, veut dire avoir un logement qui a vue sur la rue`, the gloss is `veut dire avoir un logement qui a vue sur la rue`. In PLUS's `Anciennement. Pour le plus, synonyme de au plus.`, the gloss is `synonyme de au plus.`, and `au plus` stays inside it, as a use of the headword inside a gloss does. Such a formula makes a gloss only when it attaches to a form. Attached to the headword, it makes a definition: RAVELIN's `Synonyme de demi-lune.` is residual, as ENLEVER's `Il se dit aussi pour accaparer.` is.

A cross-reference is never a gloss. SUR's `Brochant sur le tout, voy. BROCHER.` is one form-only node, `Brochant sur le tout`, and `voy. BROCHER.` is residual.

Nor is a statement that relates a form to other material, such as antonymy, another name for it, or an expression said in its place, even when the form's meaning can be worked out from it. What separates these from a formula like `synonyme de` is that a formula says what the form means, while these say how it stands to something else. RADE glosses `Être en grande rade` with `être au mouillage dans la partie de la rade la plus éloignée du port`, and goes on `On dit en un sens contraire : être en petite rade.` That frame is residual, and `être en petite rade.` is a form-only node, because it uses the headword. PIERRE's `Fig. La pierre en est jetée, s'est dit au lieu de : le sort en est jeté.` is one form-only node, `La pierre en est jetée`; the rest relates it to another expression and is residual. So is TOURBE's `Tourbe carbonisée, dite charbon double, pour fourneaux.`: one form-only node, `Tourbe carbonisée`, with the variant name residual.

An equivalent can be a gloss: a translation of a phrase in another language, as in UTI POSSIDETIS, or a paraphrase of a whole cited sentence, as in BIEN's `Le mieux est l'ennemi du bien, c'est-à-dire on risque de gâter un ouvrage, une situation, en essayant trop de l'améliorer.` What makes it a gloss is that it says what the form means. An expression offered as another name for it, or as the one said in its place, as in PIERRE, isn't a gloss.

## Where a gloss ends

A gloss ends where the form is fully defined. If striking the remainder still leaves the form completely defined, the gloss was already over. In COUFIQUE, `caractères dont se servaient les Arabes avant le IVe siècle de l'hégire` fully defines `Caractères coufiques`, so the following `L'écriture coufique n'a pas de points diacritiques.` isn't part of it. That sentence uses the headword, so it is a form of its own.

The operative signal is binding, not punctuation. MORELLE's `autre variété de pomme à cidre, précoce, ronde et douceâtre` is bound to `Douce morelle d'Aumale` by apposition; the following `Ces deux pommes sont une variété de première saison` changes subject and isn't bound to anything in the block. Littré tends to begin a new sentence when the subject changes, so the sentence boundary goes with it. The strike-the-remainder test is a proxy for binding, and it will fail where binding is ambiguous rather than where punctuation is.

Most of Littré's glosses are appositive noun phrases, but a whole sentence can be a gloss when it is bound to the form and nothing before it has defined the form. BLANC's `Armes blanches.` is followed by `C'étaient jadis les armes d'un jeune chevalier dont l'écu n'était chargé d'aucune armoirie.` Its subject points back to the form, it says what the form means, and the form isn't defined without it, so the whole sentence is the gloss. The period between them doesn't separate them, for the same reason that punctuation isn't the signal elsewhere.

A sentence never continues a gloss that has already defined its form, as COUFIQUE's last sentence shows. A sentence after a form that doesn't say what the form means, such as a remark about the thing it names, isn't a gloss either: it is a form if it uses the headword, and residual if it doesn't.

## The headword with a determiner

The headword with an article or another determiner is a form, whether or not anything after it defines it. In FRANÇAIS, `Celui, celle qui est née en France. Un Français. Une Française.` is two form-only nodes, `Un Français.` and `Une Française.`, and the definition before them is residual, as a definition before an example always is.

When an apposition after it defines it, the apposition is its gloss. MASSÉ's `Un massé, masse pâteuse de fer…` and LIBERTÉ's `Une Liberté, une statue, une image, un tableau de la liberté.` are each one node with a form and its gloss, the same shape as BIEN's `Le bien public, l'utilité générale.`

Such a node often amounts to a definition of the headword itself, but sometimes it defines a conventional name or title, as TYPE's `Le Type, édit de l'empereur Constant II…` does. Telling the two apart is for the later stage.

Inside a definition or a gloss, the headword with a determiner stays part of it, as `l'empire romain` stays inside EMPIRE's gloss.

The bare headword isn't a form, because a lookup of the headword already finds it. The exception is a bare headword that the text gives as a shortened alternative of another form, as in MOUCHE.

## Rejected and disputed constructions

A construction that the text rejects, disputes or reports as superseded is a form like any other. The discussion of its status stays residual, and who made the judgment is a question for the later stage. Consider this indent from AMBITION:

```
Suivant Laveaux, ce mot ne régit pas les noms : on ne dit pas, l'ambition de la gloire ; mais il régit les verbes et l'on dit, l'ambition d'acquérir de la gloire. Cette règle n'est pas bonne (voy. les exemples).
```

It is positive, with two form-only nodes: `l'ambition de la gloire` and `l'ambition d'acquérir de la gloire`. Laveaux rejects the first, and then Littré overturns Laveaux's rule. The decomposition records both constructions and neither judgment. NI's four cited sentences are recorded the same way: two rejected, two recommended.

A grammatical remark that cites constructions without rejecting any is positive in the same way. TIRER is two form-only nodes, and so is CHEVROTER.

## Supplement blocks

Blocks from the SUPPLÉMENT AU DICTIONNAIRE begin with a heading, `HEADWORD. Ajoutez :` or just `Ajoutez :`, which is residual.

- A block that is only the heading is negative. The heading can be FOUET's `FOUET. Ajoutez :`, a bare headword like NOËL's `NOËL.`, or a heading with nothing else but labels, like PRATICABLE's `... Terme de décoration de théâtre.... Ajoutez :`.
- A block whose whole addition is an etymology is negative, with the note `etymology in supplement`. `ÉTYM.` can come after `Ajoutez :` or before it (`X. Ajoutez : - ÉTYM.` or `X. - ÉTYM. Ajoutez :`). If another section, such as `- REM.`, follows the etymology, the addition isn't only an etymology, and that section is decomposed. Etymologies outside the supplement aren't in the population at all.
- Any other addition is decomposed like an ordinary block. ANGOISSE's `ANGOISSE. Ajoutez : - REM. La poire d'angoisse avait la forme d'une poire, …` is one form-only node, which starts at `La poire`.

## Blocks with nothing to decompose

A block that consists only of labels, such as `Fig.` or `Absolument.`, is negative. So is a block with no text at all, which happens when the block is only a citation, since quotations marked up as citations aren't part of the block.

## Residual

When uncertain whether material is a form or residual, take residual. Residual under-claims and stays recoverable.

A residual may be a fragment that isn't a constituent, including one that opens mid-sentence. In DISPUTER, `1. Disputer quelqu'un, pour dire lui faire querelle, n'est pas dans le Dictionnaire de l'Académie ; mais…`, the residual `, n'est pas dans le Dictionnaire de l'Académie ; mais…` is what remains once the form and its gloss are taken out. This is expected.

Littré's numbering of remarks is residual. LAISSER's `3. Je me suis laissé dire que....` is a form-only node after the residual `3.`.

A residual may also refer outside its block. MORELLE's `Ces deux pommes` has no antecedent in the block, and AMBITION's `voy. les exemples` points elsewhere in the entry. Residual is still correct.

## Selection mechanics

Selections are token ranges against the displayed target (`2-5`, `5-end`) or literal substrings. Ranges use a hyphen; a comma falls through to substring matching. Token ranges are trimmed of trailing `,;:` and whitespace, so a form doesn't swallow the separator after it. Terminal periods aren't trimmed: a phrase that ends a sentence is recorded with its period, as CHEVROTER's `chevroter un trille.` and TIRER's `tirer des bombes, des obus.` are. That is not a claim, just a consequence of selecting by token; see *Terminal punctuation* in [`decomposition-notes.md`](decomposition-notes.md).

A span starts and ends on a token boundary. When an elided word of the frame is attached to a form's first word, as in MARQUER's `On dit aussi qu'un accès de fièvre, d'épilepsie, ne fait que marquer, …`, the form starts with it, at `qu'un`. Select it by token even though a literal substring could start at `un`: the runner widens model spans to whole tokens, and the scorer needs the starts to match. Like a terminal period, this isn't a claim.

Answer `p` only when about to enter at least one form. A positive with no forms doesn't record anything.

## Notes on judgment calls

Use these exact wordings in a record's note, so that the cases can be found and counted later:

- `gloss pairs with forms respectively`
- `etymology in supplement`

## Changes from earlier versions

A record authored under version 4 is most likely to be wrong in this way:

- **The headword with a determiner and nothing defining it, left residual.** It is a form, as in FRANÇAIS. This can turn a negative into a positive.

Version 5 also states two things that change no answer: a form can't overlap its own node's gloss, and a block that is only labels, or that has no text, is negative. It first said as well that a gloss never comes before its form. Since 31 December 2026 a definition of the form printed before it may be recorded as its gloss. That allows an answer without requiring it, so no earlier record becomes wrong and the version stays 5.

A record authored under version 3 is also most likely to be wrong in one of these ways:

- **A spelling or inflected form of the headword named in commentary, left residual.** It is a form, and the frame that introduces it is residual. This can turn a negative into a positive, as in DIEU-CONDUIT.
- **A bare headword given as a shortened alternative, left residual.** It is a form in the other form's node, as in MOUCHE.
- **A sentence that defines the form before it, left residual or recorded as a form.** It is that form's gloss, as in BLANC.
- **The headword with a determiner and a defining apposition, left residual.** It is a form, and the apposition is its gloss, as in MASSÉ.
- **An expression that relates a form to another one, recorded as its gloss.** It is residual, as in PIERRE and TOURBE.

Other words named as synonyms, other names or replacements stay residual, as version 3 had them, unless they use the headword.

A record authored under version 1, or as `human/pilot`, is also most likely to be wrong in one of these ways:

- **A trailing sentence that uses the headword, left residual.** It is a form, even when it is a factual aside.
- **A definition before an example, recorded as the example's gloss.** It is residual.
- **A block with a rejected or disputed construction, recorded negative.** Version 1 made such blocks negative by rule. Its constructions are forms now.
- **A cited construction without the headword, left residual.** It is a form.
- **A cross-reference recorded as a gloss.** It is residual.
- **Respective pairing recorded as two nodes.** It is one node with the note.
- **A supplement heading, or a supplement etymology, recorded positive.** Both are negative.

Negatives need checking as well as positives, since several of these turn a negative into a positive.
