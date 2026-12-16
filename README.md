# Deep-Littré

[![CI](https://github.com/myersm0/deep-littre/actions/workflows/CI.yml/badge.svg)](https://github.com/myersm0/deep-littre/actions/workflows/CI.yml)
[![Release](https://img.shields.io/github/v/release/myersm0/deep-littre)](https://github.com/myersm0/deep-littre/releases/latest)

Émile Littré's *Dictionnaire de la langue française* is a dictionary in four volumes plus a supplement, published from 1872 to 1877. It survives in digitized form thanks to François Gannaz's [XMLittré](https://bitbucket.org/Mytskine/xmlittre-data), an XML transcription of all 78,599 entries.

Deep-Littré is a new edition built on top of XMLittré. It recovers more of the structure implicit in Littré's printed page, and publishes the result as [TEI Lex-0](https://dariah-eric.github.io/lexicalresources/pages/TEILex0/TEILex0.html) XML and an SQLite database you can query.

> [!NOTE]
The contextual classification layer described below has not been run, so divisions that depend on context, like detection of form/gloss pairs, are still published "coarsely" — that is, you cannot yet do things like query multi-word expressions separately from definitional content. That layer is v0.4 and is a work in progress. It is to be released a segment of the alphabet at a time, starting with headwords A to C around the end of December 2026, and complete around the end of January 2027.

## A small example: TRONQUER

Here's a relatively small entry, *tronquer*, from a scan on Gallica:
<p align="center">
  <img src="docs/images/tronquer-print.png" width="40%">
</p>
Littré separates divisions with `||`. The three numbered items are the word's _senses_: `1° Retrancher, couper`, `2° Scier sur le tour`, `3° Fig.`. One of them is not numbered: `En parlant des statues, mutiler en partie`. That unnumbered division is not opening a new context, like the others, but rather narrowing the first sense to a particular context. On the printed page this is evident through its position.

Some of that survives in XMLittré and some does not. Deep-Littré attempts to recover whatever structure of this sort that can be recovered unambiguously from the source.

The figurative label becomes a typed, normalized _usage marker_, separate from the definition it qualifies:

```xml
<sense xml:id="tronquer_s3" n="3">
	<usg type="meaningType" norm="figurative">Fig.</usg>
	<def>
		En parlant des ouvrages d'esprit et en mauvaise part,
		y retrancher quelque chose d'essentiel.
	</def>
</sense>
```

Littré's `ID.` ("same author as above") keeps its printed form and gets a pointer to the citation it refers back to, so the abbreviation stays readable and the attribution becomes followable:

```xml
<bibl>
	<author corresp="#tronquer_c3">ID.</author>
	<biblScope>Sermons, Prédic. évangél. 1</biblScope>
</bibl>
```

The etymology reads as running prose on the page. Each language and form in it becomes separately addressable, so you can ask the corpus which entries derive from Latin, or find every Provençal form Littré cites:

```xml
<etym>
	<cit type="cognate" xml:lang="pro">
		<lang expand="provençal" norm="pro">Provenç.</lang>
		<form><orth>troncar</orth></form>
	</cit>
	et
	<cit type="cognate" xml:lang="es">
		<lang expand="espagnol" norm="es">espagn.</lang>
		<form><orth>troncar</orth></form>
	</cit>
	<pc>;</pc>
	<cit type="cognate" xml:lang="it">
		<lang expand="italien" norm="it">ital.</lang>
		<form><orth>troncare</orth></form>
	</cit>
	<pc>;</pc>
	du
	<cit type="etymon" xml:lang="la">
		<lang expand="latin" norm="la">latin</lang>
		<form><orth>truncare</orth></form>
	</cit>
	<pc>(</pc>
	<lbl>voy.</lbl>
	<ref type="entry" target="#tronc">TRONC</ref>
	<pc>)</pc>
	<pc>.</pc>
</etym>
```

The unnumbered division is harder, and today it comes out coarsely defined, with just one undifferentiated definition, correctly placed under sense 1 but not (yet) analyzed further:

```xml
<sense xml:id="tronquer_s1.1">
	<def>
		En parlant des statues, mutiler en partie.
		Les barbares ont tronqué la plupart des statues de Rome.
	</def>
</sense>
```

Three things share that definition: *En parlant des statues* names the context this reading applies to, *mutiler en partie* is the definition proper, and the sentence about the statues of Rome is an example. Nothing in the source marks the boundaries between them. Telling them apart requires context.

## How it works

XMLittré already tags a great deal: pronunciations, grammatical categories, etymologies, quotations with their authors, cross-references, the named HISTORIQUE and ÉTYMOLOGIE sections. Deep-Littré reconstructs those mechanically. Every published fact stays traceable to a byte offset in the file Gannaz distributes, so you can always check it against the source.

The rest needs contextual judgment. Markers like the `Fig.` above are usually tagged — but roughly 6,900 of them sit in the text as ordinary prose, looking no different from the definitions around them.

The next stage, coming soon, asks deliberately narrow questions: given a stretch of text, which characters are an expression, which are its definition, and which are a marker qualifying either? Where the answer is ambiguous, nothing is marked and the text remains undivided. The aim is simply a correct reading and structuring of the text.

## Status

**v0.3.0.** The pipeline builds the whole dictionary, validates its XML against the pinned TEI Lex-0 schema, and produces both TEI and SQLite outputs.
 
The classification work planned for v0.4 will further enrich the structure with finer-grained distinctions such as identification of form/gloss pairs, tagging of usage markers, etc.

### Known limitations

Deep-Littré should not yet be treated as a lossless transcription of either XMLittré or Littré's print. In particular:

- Some entry-header material is simplified. The text Littré prints between the pronunciation and the first sense (including conjugation tables, editorial notes, a second spelling of the headword) is kept and printed in place. What is not kept is the finer markup that sometimes occurs inside it: in 99 entries out of 78,599, XMLittré labels part of that text as a subject-area or usage note, and the label's *text* survives but it is not marked up as such.
- Some cross-references (`xref`) have no link. Littré's *voy.* references are matched against the dictionary's own headwords, and 2,008 of them cannot be matched with confidence. Most are references that are ambiguous in the source itself: a word that is the headword of several entries, with nothing to say which was meant. A missing link does not mean the referenced entry is absent.
- A reference to one section of an entry links only in the database. Littré occasionally points at a specific part of an entry such as its etymology or its supplement. Those are resolved and recorded in SQLite, but the TEI has no single element to point at, so the reference appears there without a link.
- Contextual structure is still coarse. Unmarked locutions, qualification boundaries, examples embedded in prose, and similar distinctions remain unresolved until the classification pass is run.

Known issues and design decisions are documented in `docs/`; each limitation above is stated precisely with measurement in [docs/known-limitations.md](docs/known-limitations.md).

Two additional caveats:
- The grammatical category of 117 entries is left unclassified. Deep-Littré normalizes grammatical labels like *s. f.* and *v. a.* into structured parts of speech. A small number of entries state their grammar as a sentence instead (`pluriel de AIL.`, `3e pers. sing. ind. prés. du verbe AVOIR.`) and those are published as the text Littré wrote, marked as unclassified instead of forcing them into a category.
- The immediate source is XMLittré, not the print. XMLittré contains editorial choices and normalization of its own. Deep-Littré preserves provenance back to that edition; print-level fidelity has not been exhaustively checked.

## Using it

You need Julia 1.10 or later. If you want to validate against the schema, you will also need Java, for the `jing` validator and pinned schema vendored in `vendor/`.

Get the source transcription from [bitbucket.org/Mytskine/xmlittre-data](https://bitbucket.org/Mytskine/xmlittre-data), put its `a.xml`–`z.xml` into `data/source/`, then:

```
julia --project=. -e 'using Pkg; Pkg.instantiate()'
julia --project=. bin/run_pipeline.jl data/source data/output
```

That writes `data/output/littre.tei.xml` and `data/output/littre.db` in about a minute.

The TEI is one document with an `<entry>` per headword. The database holds the same facts in queryable form: entries, the sense tree, quotations with resolved authors, markers with normalized values, etymology, and the historical sections:

```sql
select author, resolved_author, quotation, reference
from citations c join nodes n on c.node_id = n.node_id
join entries e on n.entry_id = e.entry_id
where e.headword = 'TRONQUER';
```

`ID.` comes back with its printed form intact and `BOSSUET` resolved beside it.

To validate the output and run the tests:

```
julia --project=. bin/validate_lex0.jl data/output/littre.tei.xml
julia --project=. -e 'using Pkg; Pkg.test()'
```

The test suite needs no source data and no build of its own.

## Repository

```
src/          the five pipeline stages, each with its own README
bin/          run_pipeline, report, validate_lex0, release
docs/         architecture, TEI Lex-0 specifications, classification campaign
data/         normalization tables, TEI header, recorded judgments
patches/      corrections to the source XML
test/         suite plus a 25-entry development corpus
vendor/       jing and the pinned TEI Lex-0 v0.9.5 schema
prompts/      prompts for the classification passes
tools/        benchmark tools for the classification campaign
benchmark/    samples and hand-authored gold for measuring classification methods
```

## Source data

> François Gannaz, *XMLittré — Le dictionnaire de la langue française d'Émile Littré en XML*, version 1.3.
> [bitbucket.org/Mytskine/xmlittre-data](https://bitbucket.org/Mytskine/xmlittre-data)
> License: [CC-BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/)

The underlying text is the *Dictionnaire de la langue française* by Émile Littré, published by Hachette in four volumes (1872–1877) with a supplement (1877), and is in the public domain. The page image above is from the Bibliothèque nationale de France's [Gallica](https://gallica.bnf.fr) digitization.

## Citing

A paper describing Deep-Littré is in preparation. Until then:

```bibtex
@software{myers-deep-littre,
  author  = {Myers, Michael J.},
  title   = {Deep-Littré: Structural Recovery from a Flat Encoding},
  year    = {2026},
  url     = {https://github.com/myersm0/deep-littre},
  version = {0.3.0}
}
```

## License

CC-BY-SA 4.0. See [LICENSE](LICENSE).

The page image is from the Bibliothèque nationale de France's Gallica digitization (Source gallica.bnf.fr / Bibliothèque nationale de France) and is reproduced under BnF's terms for non-commercial and academic reuse. It is not covered by this repository's license.
