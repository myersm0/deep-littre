using DeepLittre.Source: read_corpus
using DeepLittre.Census: census
using DeepLittre.Adjudication: Harness, Store, present, commit!, Decision, FormSelection,
	ReviewItem, decomposition_pass, eligible

@testset "nodes of one answer do not share or nest" begin
	directory = mktempdir()
	write(joinpath(directory, "a.xml"), """<?xml version="1.0" encoding="UTF-8"?>
<xmlittre><entree terme="SOUPIR"><entete><nature>s. m.</nature></entete><corps><variante>
<indent>Rendre le dernier soupir, les derniers soupirs, mourir.</indent>
<indent>Pousser un soupir, soupirer. Un soupir de soulagement.</indent>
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
	rejection(decision, item = shared) =
		try
			commit!(harness, decomposition_pass, item, decision; decision_procedure = "test")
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
end
