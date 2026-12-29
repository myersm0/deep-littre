# Adjudication authoring

The harness is the controlled boundary between a human/LLM classifier and the authoritative adjudication store. Producers answer semantic questions in text; they do not author source coordinates, hashes, ids, or JSONL directly.

## Pass contract

Each pass declares in code its name/version, population, projection, structural node type if any, whether positive structural extraction must be exhaustive, and the question shown to the producer.

The pass version is the semantic invalidation knob. It changes when the actual classification question changes.

Two sets of passes are kept apart. `declared_passes` is the registry: every pass the harness can look up, author against, and validate a store directory for. `current_passes` is the subset the pipeline consumes, and it alone drives closure, scope application, coverage, and the cross-pass conflict check. A pass that is declared but not current can be authored and stored without affecting the build, which is what an evaluation pass needs: adding it to `current_passes` as a structural pass would immediately stop every block it had not examined from closing. `decomposition` is such a pass; see [`../campaign/decomposition-notes.md`](../campaign/decomposition-notes.md).

## Classification surface

For each eligible block the harness constructs a canonical classification surface consisting of:

- the entry's headword
- the entry-level `<nature>` labels, as the source prints them
- the containing rubrique's name, where the block sits in one
- block kind
- projected direct-content text
- explicit `<semantique>`/`<nature>` marker locations, source element, `type` attribute where the source supplies one, and text
- deterministic citation context supplied with the target

The first three are entry context. A pass asks a narrow question about one block, but several of those questions cannot be read without knowing which dictionary entry the block belongs to: `voice_variant` asks whether material introduces a new reflexive alternant, and whether the lemma is *already* reflexive is evidence, which `ÉVADER (S')` states in its entete as `<nature>v. réfl.</nature>`. Entry-level natures are carried as printed rather than as the resolver's normalization of them, so a producer's answer does not depend on routing tables.

A marker's `type` is source markup, not an inferred label, and it is carried for the same reason its text is: for a scope question, whether Gannaz wrote `<nature>` or `<semantique type="domaine">` is evidence about what the marker governs. It is present only where XMLittré supplies it.

The surface deliberately stops there. Sibling blocks, parent text, neighbouring senses, normalized grammatical facts, and the outputs of other passes are all excluded: coupling one pass's surface to another's verdicts would make the passes interdependent, and widening the surface toward a whole-entry dump would defeat the point of a narrow question.

The serialization is deterministic and length-prefixed and is hashed once as `surface_sha256`.

Everything in that list bears on staleness, which is what makes the list a decision rather than a convenience. Entry context widens the blast radius accordingly: existing surface components are block-local, so a stale verdict has meant that this block's material changed, whereas an edit to an entete now stales every verdict in that entry. That is the conservative reading, and it is intended — a producer that was shown a headword may have used it.

`surface_json(pass, item)` is the same surface as a producer receives it: one JSON object carrying the pass name, version, and question; the block's raw locator and `surface_sha256`; and the kind, target text, markers, and context that the hash covers. The producer answers in text against `target`, quoting `source` and `surface_sha256` so the answer can be matched to the item it was asked about and refused if the surface has since changed. The pipeline reads nothing else back from the producer; how the surface is turned into a prompt and the answer into a `Decision` lives with the producer.

## Selections

The producer selects exact substrings in projected text. The harness requires each selection to have exactly one match and converts it to a half-open `ProjectedSpan`.

A producer that has already located its selection may pass the `ProjectedSpan` itself, and the harness checks only that it is a valid span of the target. Text occurring more than once in a block, a form that recurs or a short residual like `;`, can't be selected uniquely as a string, and a model-driven producer meets that routinely. Projected spans are positions in the classification surface the producer was shown, not source coordinates.

Structural assertions therefore store projected node, form, gloss, and residual intervals. A structural selection may name several forms and, in `decomposition`, several glosses, which must be disjoint and in source order. Disjoint selections represent separately printed forms; repeated selection of one surface span is permitted only when every coincident form carries a distinct editorial value. Scope assertions store projected marker and target intervals. Current raw spans are reconstructed only when a valid record is applied.

## Structural decisions

`sublemma` and `voice_variant` are exhaustive structural alternatives. A positive answer must provide a complete partition of source-visible projected text into asserted node spans and residual spans. Negative and unresolved answers carry no assertions. `decomposition` is authored under the same exhaustiveness rules, emitting `CitedForm` nodes, but is not a structural alternative for closure, and its nodes nest differently.

Crossing or coincident structural claims and constituents outside their node fail closed. Form constituents are the one exception: coincident forms are valid as distinct editorial readings of the same printed surface, as in *Enfanter une âme en ou à Jésus-Christ*, where two readings share every printed byte. Partially overlapping form spans fail closed.

In `sublemma` and `voice_variant`, nodes nest by geometry, but not into one another's constituents: a node whose span lies inside another node's form or gloss fails closed. Nesting is expressible only where the inner node falls in the part of the outer node that the outer's own constituents do not claim.

In `decomposition` it is the other way round. Two nodes are either disjoint, or one lies entirely inside a single gloss of the other. The gloss must have words outside the inner node, because a node that takes up a whole gloss is that gloss mistaken for a second form. A stored record is held to the same rules when it is read back.

## Scope decisions

`qualification_scope` only changes where an explicit `<semantique>`/`<nature>` marker applies. Its marker selection must correspond to one of the explicit markers detected in the classification surface; a selection covering part of a marker resolves to the whole marker, so one `<nature>` holding two labels cannot be scoped in halves.

A marker governs one target, and a second scope for a marker already scoped in the same decision fails closed at authoring time.

`bare_qualification` handles the complementary case in which the source prints a qualification label as ordinary prose. Its positive assertion selects that exact prose span as the marker and a projected target span as its scope; it may not claim text already represented by an explicit marker. Both passes adjudicate boundary/scope only. The meaning of the selected marker is still resolved deterministically by the committed normalization tables.

## Rejection categories

A decision the harness will not commit is returned as a `ReviewItem` carrying one of a closed set of categories. The set is `rejection_categories` in `harness.jl`; `ReviewItem` cannot be constructed with a category outside it.

- `schema_violation` — the decision's shape does not fit the pass: assertions on a non-positive outcome, a scope from a structural pass, a second target for one marker, no decision procedure, and the like
- `ineligible_target` — the block is outside the pass's population
- `unmappable_selection` — a selection has no match, or more than one, in the projected text
- `structural_conflict` — node spans cross, coincide, nest where the pass doesn't allow it, or collide with a span another pass has already claimed
- `constituent_escapes_node` — a form or gloss lies outside its node
- `residual_overlaps_node`, `residuals_overlap` — a residual is not disjoint from a node or from another residual
- `incomplete_partition` — an exhaustive claim leaves source-visible text unaccounted for
- `not_a_marker` — a scope selection does not name an explicit marker, or a bare selection overlaps one
- `scope_contains_marker` — a scope target is not disjoint from its marker

## Record applicability

The raw source block span is a lookup hint. `surface_sha256` is the stale-verdict check.

At load/application time:

1. a record whose pass no longer resolves, or whose `pass_version` differs from the pass's current version, is stale
2. if the old locator still names a block, that block must be in the pass's current population and its surface must hash identically
3. if that locator no longer names a block, a unique same-file eligible block with the same surface hash may be recovered automatically
4. zero or multiple matches, a block that has left the population, or changed content make the record stale

Coordinate drift is therefore absorbed, while changed classification material sends the record back for review.

Population membership is checked before the surface hash. A record's population version is not compared, but its block's membership in the current population is, so narrowing a population predicate stales every record whose block it excludes. That is a way to retire records deliberately; it is not a change that leaves existing records untouched.

## Store integrity

Malformed persisted geometry is an integrity error rather than a stale verdict. The store also rejects duplicate record ids, multiple records for the same locator in one pass, and records that name no decision procedure.

`decision_procedure` and `decision_reference` are opaque to the pipeline. It requires the first to be present and interprets neither; what they mean, and how they trace a verdict back to the process that produced it, is the producer's convention.

The store has no manifest. Pass metadata belongs to code; producer provenance belongs to each record.
