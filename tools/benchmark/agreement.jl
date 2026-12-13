using ArgParse
using JSON
using TOML
using DeepLittre: Adjudication

const repository_root = normpath(joinpath(@__DIR__, "..", ".."))

include("annotation.jl")
include("scoring.jl")
include("rules.jl")

function settings()
	specification = ArgParseSettings()

	@add_arg_table! specification begin
		"sample_dir"
			required = true
		"first_run"
			required = true
		"second_run"
			required = true
		"--output"
			help = "directory for summary.txt, items.tsv, samples.txt; " *
				"default <sample_dir>/agreement"
			default = nothing
		"--matching"
			help = "span matching: tolerant or exact"
			default = "tolerant"
		"--per-category"
			help = "disagreements written to samples.txt for each category"
			arg_type = Int
			default = 20
		"--rules"
			help = "set aside blocks that a by-rule negative decides, " *
				"whatever either run answered"
			action = :store_true
		"--cross-sample"
			help = "allow a run over another sample of the same pass, matching blocks " *
				"by file and surface hash; that sample must be under benchmark/samples/"
			action = :store_true
	end

	return parse_args(specification)
end

const matchings = Dict("tolerant" => Tolerant(), "exact" => Exact())

# ===== runs =====

struct Run
	directory::String
	sample_id::String
	label::String
	records::Dict{RecordKey, Adjudication.ExaminationRecord}
	responses::Dict{String, Any}
end

const Replacement = Tuple{
	Adjudication.ExaminationRecord, Adjudication.ExaminationRecord,
}

function read_run_records(path::AbstractString)
	records = Dict{RecordKey, Adjudication.ExaminationRecord}()
	replacements = Replacement[]
	for line in eachline(path)
		isempty(strip(line)) && continue
		record = Adjudication.read_record(line)
		earlier = get(records, record_key(record), nothing)
		isnothing(earlier) || push!(replacements, (earlier, record))
		records[record_key(record)] = record
	end
	return records, replacements
end

answer(record::Adjudication.ExaminationRecord) = (
	record.outcome,
	[
		(assertion.span, [(part.name, part.span) for part in assertion.constituents])
		for assertion in record.assertions
	],
)

function report_replacements(label::AbstractString, replacements::Vector{Replacement})
	isempty(replacements) && return nothing
	same_block = count(pair -> first(pair).source == last(pair).source, replacements)
	different_answer = count(
		pair -> answer(first(pair)) != answer(last(pair)), replacements,
	)
	println(
		"  $(label): kept the later of $(length(replacements)) duplicate records; ",
		"$(same_block) the same block written twice, ",
		"$(length(replacements) - same_block) another block with identical text; ",
		"$(different_answer) with a different answer",
	)
	for (earlier, later) in first(replacements, 5)
		println("    $(earlier.source)  then  $(later.source)")
	end
	return nothing
end

function sample_location(sample_id::AbstractString)::String
	path = joinpath(repository_root, "benchmark", "samples", sample_id)
	isdir(path) || error("no sample directory at $(path)")
	return path
end

function read_header(directory::AbstractString, manifest, cross_sample::Bool)
	cross_sample || return read_run_header(directory, manifest)
	header = TOML.parsefile(joinpath(directory, "run.toml"))
	header["sample_id"] == manifest["sample_id"] && return header
	other = TOML.parsefile(
		joinpath(sample_location(header["sample_id"]), "manifest.toml"),
	)
	other["pass"] == manifest["pass"] ||
		error("$(directory) is a run of pass $(other["pass"]), not $(manifest["pass"])")
	other["population_hash"] == manifest["population_hash"] || println(
		"note: $(header["sample_id"]) was drawn from a different population; ",
		"its blocks are still matched by file and surface hash",
	)
	return header
end

function run_labels(directories, headers)::Vector{String}
	candidates = (
		[header["model"] for header in headers],
		[header["prompt_name"] for header in headers],
		["$(header["model"])/$(header["prompt_name"])" for header in headers],
		[basename(normpath(directory)) for directory in directories],
	)
	labels = findfirst(allunique, candidates)
	isnothing(labels) && error("the two run directories are the same run")
	return candidates[labels]
end

function translated_responses(responses, own_members, members)::Dict{String, Any}
	own_keys = Dict(member.item_id => record_key(member) for member in own_members)
	item_ids = Dict{RecordKey, Vector{String}}()
	for member in members
		push!(get!(item_ids, record_key(member), String[]), member.item_id)
	end
	translated = Dict{String, Any}()
	for (item_id, response) in responses
		key = get(own_keys, item_id, nothing)
		isnothing(key) && continue
		for member_id in get(item_ids, key, String[])
			translated[member_id] = response
		end
	end
	return translated
end

function run_responses(directory, header, manifest, members)::Dict{String, Any}
	responses = read_responses(directory)
	header["sample_id"] == manifest["sample_id"] && return responses
	own_members = read_members(sample_location(header["sample_id"]))
	return translated_responses(responses, own_members, members)
end

function read_run(directory::AbstractString, header, label, manifest, members)::Run
	started = time()
	records, replacements = read_run_records(joinpath(directory, "records.jsonl"))
	run = Run(
		directory,
		header["sample_id"],
		label,
		records,
		run_responses(directory, header, manifest, members),
	)
	seconds = round(time() - started; digits = 1)
	println(
		"read $(run.label): $(length(run.records)) records, ",
		"$(length(run.responses)) responses in $(seconds) s",
	)
	report_replacements(run.label, replacements)
	return run
end

# ===== what the two answers have in common =====

category(first::AuthoringFailure, second::AuthoringFailure, labels, target, matching) =
	"both failed"
category(first::AuthoringFailure, second, labels, target, matching) =
	"only $(labels[1]) failed"
category(first, second::AuthoringFailure, labels, target, matching) =
	"only $(labels[2]) failed"
category(first::Abstained, second::Decided, labels, target, matching) = "abstained"
category(first::Abstained, second::Abstained, labels, target, matching) = "abstained"
category(first::Decided, second::Abstained, labels, target, matching) = "abstained"
category(first::Decided, second::Decided, labels, target, matching) =
	compared(first.record, second.record, labels, target, matching)

function compared(first, second, labels, target, matching)::String
	if first.outcome != second.outcome
		return "$(labels[1]) $(first.outcome), $(labels[2]) $(second.outcome)"
	end
	first_nodes = node_keys(first, target, matching)
	second_nodes = node_keys(second, target, matching)
	first_nodes == second_nodes && return "agree, $(first.outcome)"
	first_nodes ⊊ second_nodes && return "$(labels[2]) has extra nodes"
	second_nodes ⊊ first_nodes && return "$(labels[1]) has extra nodes"
	if form_keys(first, target, matching) == form_keys(second, target, matching)
		return "same forms, glosses differ"
	end
	return "forms differ"
end

agreed(name::AbstractString) = startswith(name, "agree")

struct Comparison
	member::Member
	target::String
	predictions::Vector{Prediction}
	category::String
end

function read_rule_inputs(sample_dir::AbstractString)::Dict{String, RuleInput}
	inputs = Dict{String, RuleInput}()
	for line in eachline(joinpath(sample_dir, "surfaces.jsonl"))
		isempty(strip(line)) && continue
		surface = JSON.parse(line)
		inputs[surface["item_id"]] = RuleInput(surface)
	end
	return inputs
end

decided_by_rule(::Nothing, member::Member) = false
decided_by_rule(inputs::Dict{String, RuleInput}, member::Member) =
	!isnothing(deciding_rule(inputs[member.item_id]))

function compare(members, targets, runs, matching, rule_inputs)
	labels = [run.label for run in runs]
	comparisons = Comparison[]
	not_run = 0
	by_rule = 0
	for member in members
		if decided_by_rule(rule_inputs, member)
			by_rule += 1
			continue
		end
		predictions = Prediction[
			prediction(member, run.records, run.responses) for run in runs
		]
		if any(prediction -> prediction isa NotRun, predictions)
			not_run += 1
			continue
		end
		target = targets[member.item_id]
		push!(comparisons, Comparison(
			member,
			target,
			predictions,
			category(predictions..., labels, target, matching),
		))
	end
	return comparisons, not_run, by_rule
end

# ===== summary =====

percent(numerator, denominator) =
	denominator == 0 ? "–" : "$(round(100 * numerator / denominator; digits = 1))%"

function print_table(io::IO, header::Vector{String}, rows::Vector{Vector{String}})
	widths = [
		maximum(length, [header[column]; [row[column] for row in rows]])
		for column in eachindex(header)
	]
	line(cells) = "  " * join(
		[
			column == 1 ? rpad(cell, widths[column]) : lpad(cell, widths[column])
			for (column, cell) in enumerate(cells)
		],
		"  ",
	)
	println(io, line(header))
	for row in rows
		println(io, line(row))
	end
	return nothing
end

function category_order(comparisons)::Vector{String}
	counts = Dict{String, Int}()
	for comparison in comparisons
		counts[comparison.category] = get(counts, comparison.category, 0) + 1
	end
	return sort(
		collect(keys(counts));
		by = name -> (!agreed(name), -counts[name]),
	)
end

function print_categories(io::IO, comparisons)
	total = length(comparisons)
	rows = map(category_order(comparisons)) do name
		count_in = count(comparison -> comparison.category == name, comparisons)
		return [name, string(count_in), percent(count_in, total)]
	end
	print_table(io, ["", "blocks", "share"], rows)
	accepted = count(comparison -> agreed(comparison.category), comparisons)
	rejected = total - accepted
	println(io, "\n  agreed, accepted without review  $(accepted)  $(percent(accepted, total))")
	println(io, "  sent to review                   $(rejected)  $(percent(rejected, total))")
	return nothing
end

function print_kinds(io::IO, comparisons)
	kinds = Dict{String, Vector{Comparison}}()
	for comparison in comparisons
		push!(get!(kinds, comparison.member.kind, Comparison[]), comparison)
	end
	by_size = sort(collect(kinds); by = pair -> -length(last(pair)))
	rows = map(by_size) do (kind, members)
		accepted = filter(comparison -> agreed(comparison.category), members)
		positive = count(
			comparison -> comparison.category == "agree, positive", accepted,
		)
		return [
			kind,
			string(length(members)),
			percent(length(accepted), length(members)),
			percent(positive, length(accepted)),
		]
	end
	println(io, "\nby kind of block\n")
	print_table(io, ["kind", "blocks", "agreed", "positive among agreed"], rows)
	return nothing
end

function print_summary(
	io::IO, sample_id, runs, comparisons, not_run, by_rule, matching_name,
)
	println(io, "$(sample_id), $(matching_name) span matching\n")
	width = maximum(run -> length(run.label), runs)
	for run in runs
		over = run.sample_id == sample_id ? "" : "  (a run over $(run.sample_id))"
		println(io, "  ", rpad(run.label, width), "  ", run.directory, over)
	end
	println(
		io, "\n  compared $(length(comparisons)); ",
		"$(not_run) not finished by both runs; ",
		"$(by_rule) decided by rule and set aside\n",
	)
	print_categories(io, comparisons)
	print_kinds(io, comparisons)
	return nothing
end

# ===== per-item files =====

function write_items(path::AbstractString, runs, comparisons)
	open(path, "w") do io
		println(io, join(
			["rank", "item_id", "headword", "kind", "category",
				[run.label for run in runs]...],
			'\t',
		))
		for comparison in comparisons
			member = comparison.member
			println(io, join(
				[member.rank, member.item_id, member.headword, member.kind,
					comparison.category, label.(comparison.predictions)...],
				'\t',
			))
		end
	end
	return nothing
end

function write_samples(path::AbstractString, runs, comparisons, per_category)
	open(path, "w") do io
		for name in filter(!agreed, category_order(comparisons))
			members = filter(comparison -> comparison.category == name, comparisons)
			println(io, "═"^display_width)
			println(io, "$(name): first $(min(per_category, length(members))) ",
				"of $(length(members)), in sample order")
			for comparison in first(members, per_category)
				write_comparison(io, runs, comparison)
			end
		end
	end
	return nothing
end

function write_comparison(io::IO, runs, comparison::Comparison)
	member = comparison.member
	println(io, "─"^display_width)
	println(
		io, "[$(member.rank)] $(member.item_id)  $(member.headword)  $(member.kind)",
	)
	print_wrapped(io, "  ", comparison.target)
	width = maximum(run -> length(run.label), runs)
	for (run, prediction) in zip(runs, comparison.predictions)
		print(io, "  ", rpad(run.label, width), "  ")
		describe(io, prediction, comparison.target)
	end
	return nothing
end

function main()
	arguments = settings()
	sample_dir = arguments["sample_dir"]
	matching = get(matchings, arguments["matching"], nothing)
	isnothing(matching) &&
		error("--matching must be one of $(join(sort(collect(keys(matchings))), ", "))")

	manifest = TOML.parsefile(joinpath(sample_dir, "manifest.toml"))
	members = read_members(sample_dir)
	directories = [arguments["first_run"], arguments["second_run"]]
	headers = [
		read_header(directory, manifest, arguments["cross-sample"])
		for directory in directories
	]
	runs = [
		read_run(directory, header, label, manifest, members)
		for (directory, header, label) in
			zip(directories, headers, run_labels(directories, headers))
	]
	rule_inputs = arguments["rules"] ? read_rule_inputs(sample_dir) : nothing
	comparisons, not_run, by_rule = compare(
		members, read_targets(sample_dir), runs, matching, rule_inputs,
	)

	output = something(arguments["output"], joinpath(sample_dir, "agreement"))
	mkpath(output)
	summary = sprint(
		print_summary, manifest["sample_id"], runs, comparisons, not_run, by_rule,
		arguments["matching"],
	)
	print(summary)
	write(joinpath(output, "summary.txt"), summary)
	write_items(joinpath(output, "items.tsv"), runs, comparisons)
	write_samples(
		joinpath(output, "samples.txt"), runs, comparisons, arguments["per-category"],
	)
	println("\nwritten: $(output)/{summary.txt, items.tsv, samples.txt}")
	return nothing
end

main()
