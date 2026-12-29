using DeepLittre.Source: read_corpus
using DeepLittre.Census: census
using DeepLittre.Adjudication: Harness, Store, present, commit!, check!, with, Decision,
	FormSelection, ReviewItem, StoreIntegrityError, NodeAssertion, Constituent,
	decomposition_pass, sublemma_pass, eligible

@testset "how the nodes of one answer may meet" begin
	directory = mktempdir()
	write(joinpath(directory, "a.xml"), """<?xml version="1.0" encoding="UTF-8"?>
<xmlittre><entree terme="SOUPIR"><entete><nature>s. m.</nature></entete><corps><variante>
<indent>Rendre le dernier soupir, les derniers soupirs, mourir.</indent>
<indent>Pousser un soupir, soupirer. Un soupir de soulagement.</indent>
</variante></corps></entree>
<entree terme="BOUE"><entete><nature>s. f.</nature></entete><corps><variante>
<indent>Traîner dans la boue, traîner dans les rues boueuses. Fig. diffamer.</indent>
</variante></corps></entree>
<entree terme="AIR"><entete><nature>s. m.</nature></entete><corps><variante>
<indent>Air confiné, désigne, par opposition à air libre, l'air des enceintes.</indent>
</variante></corps></entree></xmlittre>""")
	documents = read_corpus(directory)
	corpus = census(documents)
	harness = Harness(documents, corpus, Store(mktempdir()))
	block_containing(fragment) = only(filter(eligible(decomposition_pass, corpus)) do block
		block.kind isa DeepLittre.Census.Indent || return false
		document = harness.documents[block.raw_span.file]
		occursin(fragment, DeepLittre.Source.slice(document.raw_text, block.raw_span))
	end)
	shared = present(harness, decomposition_pass, block_containing("Rendre"))
	separate = present(harness, decomposition_pass, block_containing("Pousser"))

	whole = "Rendre le dernier soupir, les derniers soupirs, mourir."
	tail = "les derniers soupirs, mourir."
	committed(item, selections; pass = decomposition_pass) = commit!(
		harness, pass, item, Decision(:positive; exhaustive = true, selections);
		decision_procedure = "test",
	)
	rejection(decision, item = shared; pass = decomposition_pass) =
		try
			commit!(harness, pass, item, decision; decision_procedure = "test")
			nothing
		catch failure
			failure isa ReviewItem || rethrow()
			failure
		end

	@testset "two nodes may not claim one gloss" begin
		failure = rejection(Decision(:positive; exhaustive = true, selections = [
			FormSelection(whole, "Rendre le dernier soupir", "mourir."),
			FormSelection(tail, "les derniers soupirs", "mourir."),
		]))
		@test failure isa ReviewItem
		@test failure.category == "structural_conflict"
		@test occursin("gloss of one node overlaps a gloss of another node", failure.detail)
	end

	@testset "a node may not sit inside another node" begin
		failure = rejection(Decision(:positive; exhaustive = true, selections = [
			FormSelection(whole, "Rendre le dernier soupir", "mourir."),
			FormSelection("les derniers soupirs", "les derniers soupirs"),
		]))
		@test failure isa ReviewItem
		@test failure.category == "structural_conflict"
		@test occursin("a node lies inside another node", failure.detail)
	end

	@testset "forms sharing a gloss go in one node" begin
		record = commit!(
			harness, decomposition_pass, shared,
			Decision(:positive; exhaustive = true, selections = [FormSelection(
				whole, ["Rendre le dernier soupir", "les derniers soupirs"], "mourir.",
			)]);
			decision_procedure = "test",
		)
		@test length(only(record.assertions).constituents) == 3
	end

	@testset "disjoint nodes are still accepted" begin
		record = commit!(
			harness, decomposition_pass, separate,
			Decision(:positive; exhaustive = true, selections = [
				FormSelection("Pousser un soupir, soupirer.", "Pousser un soupir", "soupirer."),
				FormSelection("Un soupir de soulagement.", "Un soupir de soulagement."),
			]);
			decision_procedure = "test",
		)
		@test length(record.assertions) == 2
	end

	boue = "Traîner dans la boue, traîner dans les rues boueuses. Fig. diffamer."
	two_glosses(glosses) = [FormSelection(boue, "Traîner dans la boue", glosses)]
	boue_glosses = ["traîner dans les rues boueuses.", "diffamer."]

	@testset "a form may have two glosses, with a label between them" begin
		item = present(harness, decomposition_pass, block_containing("Traîner"))
		record = committed(item, two_glosses(boue_glosses))
		names = [part.name for part in only(record.assertions).constituents]
		@test names == ["form", "gloss", "gloss"]
		@test check!(harness, record) == :valid
	end

	@testset "glosses must be in order and disjoint" begin
		item = present(harness, decomposition_pass, block_containing("Traîner"))
		for glosses in (
			reverse(boue_glosses),
			["traîner dans les rues boueuses. Fig.", "Fig. diffamer."],
		)
			failure = rejection(
				Decision(:positive; exhaustive = true, selections = two_glosses(glosses)),
				item,
			)
			@test failure isa ReviewItem
			@test failure.category == "schema_violation"
		end
	end

	@testset "a pass the build reads still takes one gloss" begin
		item = present(harness, sublemma_pass, block_containing("Traîner"))
		failure = rejection(
			Decision(:positive; exhaustive = true, selections = two_glosses(boue_glosses)),
			item; pass = sublemma_pass,
		)
		@test failure isa ReviewItem
		@test occursin("at most one gloss", failure.detail)
	end

	air = "Air confiné, désigne, par opposition à air libre, l'air des enceintes."
	air_gloss = "désigne, par opposition à air libre, l'air des enceintes."
	with_inner(inner...) =
		[FormSelection(air, "Air confiné", air_gloss), FormSelection(inner...)]

	@testset "a form may sit inside another form's gloss" begin
		item = present(harness, decomposition_pass, block_containing("Air confiné"))
		for selections in (
			with_inner("air libre", "air libre"),
			reverse(with_inner("air libre", "air libre")),
			with_inner("air libre, l'air des enceintes.", "air libre", "l'air des enceintes."),
		)
			record = committed(item, selections)
			@test length(record.assertions) == 2
			@test check!(harness, record) == :valid
		end
	end

	@testset "a form inside a gloss must leave some of it over" begin
		item = present(harness, decomposition_pass, block_containing("Air confiné"))
		for whole_gloss in (air_gloss, chop(air_gloss))
			failure = rejection(
				Decision(
					:positive;
					exhaustive = true,
					selections = with_inner(whole_gloss, whole_gloss),
				),
				item,
			)
			@test failure isa ReviewItem
			@test failure.category == "structural_conflict"
			@test occursin("takes up the whole gloss", failure.detail)
		end
	end

	@testset "a form may not sit inside another form or cross a gloss's edge" begin
		item = present(harness, decomposition_pass, block_containing("Air confiné"))
		for inner in ("confiné", "confiné, désigne")
			failure = rejection(
				Decision(:positive; exhaustive = true, selections = with_inner(inner, inner)),
				item,
			)
			@test failure isa ReviewItem
			@test failure.category == "structural_conflict"
		end
	end

	@testset "a stored record is held to the same rules" begin
		item = present(harness, decomposition_pass, block_containing("Air confiné"))
		record = committed(item, with_inner("air libre", "air libre"))
		outer = first(record.assertions)
		gloss = last(outer.constituents)
		whole_gloss = NodeAssertion(
			"inner", outer.node_type, gloss.span, [Constituent("form", gloss.span)],
		)
		tampered = with(record; assertions = [outer, whole_gloss])
		@test_throws StoreIntegrityError check!(harness, tampered)
	end
end
