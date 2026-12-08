using ArgParse
using JSON
using TOML
using DeepLittre: Adjudication

const repository_root = normpath(joinpath(@__DIR__, "..", ".."))

include("annotation.jl")
include("scoring.jl")

function settings()
	specification = ArgParseSettings()

	@add_arg_table! specification begin
		"sample_dir"
			required = true
		"run_dirs"
			help = "two or more run directories over the same sample"
			nargs = '+'
			required = true
		"--gold"
			help = "gold pass directory or .jsonl file; default " *
				"benchmark/gold/<role>/<sample_id>/<pass>"
			default = nothing
		"--output"
			help = "directory for summary.txt, items.tsv, listing.txt; " *
				"default <sample_dir>/comparison"
			default = nothing
		"--matching"
			help = "span matching: tolerant or exact"
			default = "tolerant"
	end

	return parse_args(specification)
end

const matchings = Dict("tolerant" => Tolerant(), "exact" => Exact())

# ===== runs =====

struct Run
	directory::String
	label::String
	records::Dict{RecordKey, Adjudication.ExaminationRecord}
	responses::Dict{String, Any}
end

function run_labels(run_dirs, headers)::Vector{String}
	candidates = (
		[header["model"] for header in headers],
		[header["prompt_name"] for header in headers],
		["$(header["model"])/$(header["prompt_name"])" for header in headers],
		[basename(normpath(directory)) for directory in run_dirs],
	)
	labels = findfirst(allunique, candidates)
	isnothing(labels) && error("two run directories are the same run")
	return candidates[labels]
end

function read_runs(run_dirs, manifest)::Vector{Run}
	headers = [read_run_header(directory, manifest) for directory in run_dirs]
	return [
		Run(
			directory,
			label,
			read_records(joinpath(directory, "records.jsonl")),
			read_responses(directory),
		)
		for (directory, label) in zip(run_dirs, run_labels(run_dirs, headers))
	]
end

# ===== each item across runs =====

const error_kinds = Dict(
	(:positive, :positive) => "wrong_span",
	(:negative, :positive) => "false_positive",
	(:positive, :negative) => "false_negative",
)

function assessment(gold, prediction::Decided, target, matching)::String
	same_output(gold, prediction.record, target, matching) && return "correct"
	return error_kinds[(gold.outcome, prediction.record.outcome)]
end

assessment(gold, ::Abstained, target, matching) = "abstained"
assessment(gold, prediction::AuthoringFailure, target, matching) = prediction.status

output_key(prediction::Decided, target, matching) =
	(prediction.record.outcome, node_keys(prediction.record, target, matching))
output_key(::Union{Abstained, AuthoringFailure}, target, matching) = nothing

struct ItemComparison
	member::Member
	target::String
	gold::Adjudication.ExaminationRecord
	predictions::Vector{Prediction}
	assessments::Vector{String}
	outputs::Vector{Any}
	gold_output::Any
end

runs_correct(item::ItemComparison) = count(==("correct"), item.assessments)

function blocs(item::ItemComparison)::Vector{Vector{Int}}
	groups = Dict{Any, Vector{Int}}()
	for (index, output) in enumerate(item.outputs)
		isnothing(output) && continue
		push!(get!(groups, output, Int[]), index)
	end
	return sort(collect(values(groups)); by = length, rev = true)
end

struct Unanimous end
struct Majority
	size::Int
end
struct Split end
struct NoAgreement end

function agreement(item::ItemComparison)
	found = blocs(item)
	if isempty(found) || length(first(found)) < 2
		return NoAgreement()
	end
	length(found) > 1 && length(found[2]) == length(first(found)) && return Split()
	length(first(found)) == length(item.outputs) && return Unanimous()
	return Majority(length(first(found)))
end

agreement_name(::Unanimous) = "unanimous"
agreement_name(agreement::Majority) = "largest bloc of $(agreement.size)"
agreement_name(::Split) = "split between equal blocs"
agreement_name(::NoAgreement) = "no two runs agree"

agreement_order(::Unanimous) = (0, 0)
agreement_order(agreement::Majority) = (1, -agreement.size)
agreement_order(::Split) = (2, 0)
agreement_order(::NoAgreement) = (3, 0)

bloc_output(item::ItemComparison) = item.outputs[first(first(blocs(item)))]

struct Exclusions
	gold_missing::Int
	gold_unresolved::Int
	not_run::Int
end

function compare_items(members, targets, gold, runs, matching)
	compared = ItemComparison[]
	gold_missing = gold_unresolved = not_run = 0
	for member in members
		gold_record = get(gold, record_key(member), nothing)
		if isnothing(gold_record)
			gold_missing += 1
			continue
		end
		if gold_record.outcome == :unresolved
			gold_unresolved += 1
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
		push!(compared, ItemComparison(
			member,
			target,
			gold_record,
			predictions,
			[
				assessment(gold_record, prediction, target, matching)
				for prediction in predictions
			],
			[output_key(prediction, target, matching) for prediction in predictions],
			output_key(Decided(gold_record), target, matching),
		))
	end
	return compared, Exclusions(gold_missing, gold_unresolved, not_run)
end

# ===== summary =====

percent(numerator, denominator) =
	denominator == 0 ? "–" : "$(round(Int, 100 * numerator / denominator))%"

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

const assessment_columns = [
	"correct", "wrong_span", "false_positive", "false_negative", "abstained",
]

function print_assessments(io::IO, runs, items)
	failures = sort(unique(
		name for item in items for name in item.assessments
		if !(name in assessment_columns)
	))
	columns = [assessment_columns; failures]
	rows = [
		[
			run.label;
			[
				string(count(item -> item.assessments[index] == column, items))
				for column in columns
			]
		]
		for (index, run) in enumerate(runs)
	]
	println(io, "what each run did with the $(length(items)) scored items\n")
	print_table(io, ["run"; columns], rows)
	return nothing
end

function print_runs_correct(io::IO, runs, items)
	total = length(items)
	println(io, "\nhow many runs got each item right\n")
	rows = [
		[
			"$(correct) of $(length(runs))",
			string(count(item -> runs_correct(item) == correct, items)),
			percent(count(item -> runs_correct(item) == correct, items), total),
		]
		for correct in length(runs):-1:0
	]
	print_table(io, ["runs correct", "items", "share"], rows)
	solved = count(item -> runs_correct(item) > 0, items)
	println(io, "\n  some run correct (oracle)     ", shown(solved, total))

	lone = filter(item -> runs_correct(item) == 1, items)
	isempty(lone) && return nothing
	println(io, "  only one run correct          ", join(
		[
			"$(run.label) $(count(item -> item.assessments[index] == "correct", lone))"
			for (index, run) in enumerate(runs)
		],
		", ",
	))
	return nothing
end

function print_unsolved(io::IO, runs, items)
	unsolved = filter(item -> runs_correct(item) == 0, items)
	isempty(unsolved) && return nothing
	println(io, "\nno run correct\n")
	for item in unsolved
		member = item.member
		println(
			io, "  [$(member.rank)] $(member.headword)  $(member.kind)  ",
			"gold $(item.gold.outcome)",
		)
		width = maximum(run -> length(run.label), runs)
		for (run, assessment) in zip(runs, item.assessments)
			println(io, "      ", rpad(run.label, width), "  ", assessment)
		end
	end
	return nothing
end

function print_agreement(io::IO, items)
	println(io, "\nagreement between runs, and whether the largest bloc matches gold\n")
	kinds = sort(unique(agreement.(items)); by = agreement_order)
	rows = map(kinds) do kind
		members = filter(item -> agreement(item) == kind, items)
		decisive = kind isa Unanimous || kind isa Majority
		bloc_correct = decisive ?
			shown(count(item -> bloc_output(item) == item.gold_output, members),
				length(members)) :
			"–"
		return [
			agreement_name(kind),
			string(length(members)),
			percent(length(members), length(items)),
			bloc_correct,
			string(count(item -> runs_correct(item) > 0, members)),
		]
	end
	print_table(
		io,
		["", "items", "share", "bloc matches gold", "some run correct"],
		rows,
	)
	return nothing
end

subsets(count) = [
	[index for index in 1:count if mask & (1 << (index - 1)) != 0]
	for mask in 1:(2^count - 1)
]

function agreed(item::ItemComparison, subset)::Bool
	outputs = item.outputs[subset]
	return !any(isnothing, outputs) && allequal(outputs)
end

function print_acceptance(io::IO, runs, items)
	println(io, "\naccepting an item when every run in a set gives the same output\n")
	rows = map(subsets(length(runs))) do subset
		accepted = filter(item -> agreed(item, subset), items)
		correct = count(
			item -> item.outputs[first(subset)] == item.gold_output, accepted,
		)
		return (
			length(subset),
			length(accepted),
			[
				join([runs[index].label for index in subset], " + "),
				shown(length(accepted), length(items)),
				shown(correct, length(accepted)),
			],
		)
	end
	sort!(rows; by = row -> (row[1], -row[2]))
	print_table(io, ["runs", "accepted", "precision"], [row[3] for row in rows])
	return nothing
end

function print_summary(io::IO, sample_id, runs, items, exclusions, matching_name)
	println(io, "$(sample_id), $(length(runs)) runs, $(matching_name) span matching\n")
	for run in runs
		println(io, "  ", rpad(run.label, maximum(run -> length(run.label), runs)),
			"  ", run.directory)
	end
	println(io, "\n  scored $(length(items)); not scored: ",
		"$(exclusions.gold_missing) without gold, ",
		"$(exclusions.gold_unresolved) gold unresolved, ",
		"$(exclusions.not_run) not run by every run\n")
	print_assessments(io, runs, items)
	print_runs_correct(io, runs, items)
	print_unsolved(io, runs, items)
	print_agreement(io, items)
	print_acceptance(io, runs, items)
	return nothing
end

# ===== per-item files =====

function write_items(path::AbstractString, runs, items)
	open(path, "w") do io
		println(io, join(
			[
				"rank", "item_id", "headword", "kind", "gold", "runs_correct",
				"agreement", [run.label for run in runs]...,
			],
			'\t',
		))
		for item in items
			member = item.member
			println(io, join(
				[
					member.rank, member.item_id, member.headword, member.kind,
					item.gold.outcome, runs_correct(item),
					agreement_name(agreement(item)), item.assessments...,
				],
				'\t',
			))
		end
	end
	return nothing
end

function write_listing(path::AbstractString, runs, items)
	open(path, "w") do io
		unsettled = filter(item -> runs_correct(item) < length(runs), items)
		for item in sort(unsettled; by = item -> (runs_correct(item), item.member.rank))
			write_item(io, runs, item)
		end
	end
	return nothing
end

function write_item(io::IO, runs, item::ItemComparison)
	member = item.member
	println(io, "─"^display_width)
	println(io, "[$(member.rank)] $(member.item_id)  $(member.headword)  $(member.kind)")
	println(io, "  $(runs_correct(item)) of $(length(runs)) runs correct")
	print_wrapped(io, "  ", item.target)
	print(io, "  gold  ")
	describe(io, item.gold, item.target)
	groups = Dict{String, Vector{String}}()
	order = String[]
	for (run, prediction) in zip(runs, item.predictions)
		description = sprint(describe, prediction, item.target)
		haskey(groups, description) || push!(order, description)
		push!(get!(groups, description, String[]), run.label)
	end
	for description in order
		print(io, "  ", join(groups[description], ", "), "  ", description)
	end
	return nothing
end

function main()
	arguments = settings()
	sample_dir = arguments["sample_dir"]
	matching = get(matchings, arguments["matching"], nothing)
	isnothing(matching) &&
		error("--matching must be one of $(join(sort(collect(keys(matchings))), ", "))")
	length(arguments["run_dirs"]) >= 2 || error("compare at least two runs")

	manifest = TOML.parsefile(joinpath(sample_dir, "manifest.toml"))
	gold = read_records(gold_location(arguments["gold"], manifest))
	runs = read_runs(arguments["run_dirs"], manifest)
	items, exclusions = compare_items(
		read_members(sample_dir), read_targets(sample_dir), gold, runs, matching,
	)

	output = something(arguments["output"], joinpath(sample_dir, "comparison"))
	mkpath(output)
	summary = sprint(
		print_summary, manifest["sample_id"], runs, items, exclusions,
		arguments["matching"],
	)
	print(summary)
	write(joinpath(output, "summary.txt"), summary)
	write_items(joinpath(output, "items.tsv"), runs, items)
	write_listing(joinpath(output, "listing.txt"), runs, items)
	println("\nwritten: $(output)/{summary.txt, items.tsv, listing.txt}")
	return nothing
end

main()
