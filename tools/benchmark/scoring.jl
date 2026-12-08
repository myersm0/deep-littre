# ===== inputs =====

struct Member
	item_id::String
	rank::Int
	headword::String
	kind::String
	file::String
	surface_sha256::String
end

function read_members(sample_dir::AbstractString)::Vector{Member}
	lines = readlines(joinpath(sample_dir, "membership.tsv"))
	column = Dict(
		name => index for (index, name) in enumerate(split(popfirst!(lines), '\t'))
	)
	return map(lines) do line
		fields = split(line, '\t')
		return Member(
			fields[column["item_id"]],
			parse(Int, fields[column["rank"]]),
			fields[column["headword"]],
			fields[column["kind"]],
			fields[column["file"]],
			fields[column["surface_sha256"]],
		)
	end
end

function read_targets(sample_dir::AbstractString)::Dict{String, String}
	targets = Dict{String, String}()
	for line in eachline(joinpath(sample_dir, "surfaces.jsonl"))
		isempty(strip(line)) && continue
		surface = JSON.parse(line)
		targets[surface["item_id"]] = surface["target"]
	end
	return targets
end

function gold_location(gold, manifest)::String
	path = something(
		gold,
		joinpath(
			repository_root, "benchmark", "gold",
			manifest["role"], manifest["sample_id"], manifest["pass"],
		),
	)
	ispath(path) || error("no gold at $(path)")
	return path
end

function read_run_header(run_dir::AbstractString, manifest)::Dict{String, Any}
	header = TOML.parsefile(joinpath(run_dir, "run.toml"))
	header["sample_id"] == manifest["sample_id"] ||
		error("$(run_dir) is a run over $(header["sample_id"]), not $(manifest["sample_id"])")
	return header
end

record_files(path::AbstractString) = isdir(path) ?
	sort(filter(name -> endswith(name, ".jsonl"), readdir(path; join = true))) :
	[path]

const RecordKey = Tuple{String, String}

record_key(record::Adjudication.ExaminationRecord)::RecordKey =
	(record.source.file, record.surface_sha256)

record_key(member::Member)::RecordKey = (member.file, member.surface_sha256)

function read_records(path::AbstractString)
	records = Dict{RecordKey, Adjudication.ExaminationRecord}()
	ispath(path) || return records
	for file in record_files(path), line in eachline(file)
		isempty(strip(line)) && continue
		record = Adjudication.read_record(line)
		haskey(records, record_key(record)) &&
			error("$(path) holds more than one record for $(record.source)")
		records[record_key(record)] = record
	end
	return records
end

function read_responses(run_dir::AbstractString)::Dict{String, Any}
	path = joinpath(run_dir, "responses.jsonl")
	responses = Dict{String, Any}()
	isfile(path) || return responses
	for line in eachline(path)
		isempty(strip(line)) && continue
		response = JSON.parse(line)
		responses[response["item_id"]] = response
	end
	return responses
end

# ===== what the method did with each item =====

struct Decided
	record::Adjudication.ExaminationRecord
end

struct Abstained
	record::Adjudication.ExaminationRecord
end

struct AuthoringFailure
	status::String
	detail::String
	content::String
end

struct NotRun
	status::String
end

const Prediction = Union{Decided, Abstained, AuthoringFailure, NotRun}

const not_run_statuses = (
	"missing_block", "surface_changed", "ineligible", "transport_error",
)

function prediction(member::Member, records, responses)::Prediction
	record = get(records, record_key(member), nothing)
	if !isnothing(record)
		record.outcome == :unresolved && return Abstained(record)
		return Decided(record)
	end
	response = get(responses, member.item_id, nothing)
	isnothing(response) && return NotRun("not run")
	response["status"] in not_run_statuses && return NotRun(response["status"])
	return AuthoringFailure(
		response["status"],
		something(get(response, "detail", ""), ""),
		something(get(response, "content", ""), ""),
	)
end

label(prediction::Decided) = String(prediction.record.outcome)
label(::Abstained) = "abstained"
label(::AuthoringFailure) = "authoring failure"
label(::NotRun) = "not run"

# ===== comparing semantic output =====

struct Exact end
struct Tolerant end

const trailing_separators = ('.', ',', ';', ':', '!', '?')

span_key(span, target, ::Exact) = (span.start_byte, span.end_byte)

function span_key(span, target, ::Tolerant)
	stop = prevind(target, span.end_byte)
	while stop > span.start_byte &&
			(target[stop] in trailing_separators || isspace(target[stop]))
		stop = prevind(target, stop)
	end
	return (span.start_byte, nextind(target, stop))
end

function constituent_keys(assertion, name, target, mode)
	return sort([
		span_key(part.span, target, mode)
		for part in assertion.constituents if part.name == name
	])
end

node_key(assertion, target, mode) = (
	constituent_keys(assertion, "form", target, mode),
	constituent_keys(assertion, "gloss", target, mode),
)

node_keys(record, target, mode) =
	Set(node_key(assertion, target, mode) for assertion in record.assertions)

form_keys(record, target, mode) = Set(
	key for assertion in record.assertions
	for key in constituent_keys(assertion, "form", target, mode)
)

gloss_keys(record, target, mode) = Set(
	key for assertion in record.assertions
	for key in constituent_keys(assertion, "gloss", target, mode)
)

same_output(gold, predicted, target, mode) =
	gold.outcome == predicted.outcome &&
	node_keys(gold, target, mode) == node_keys(predicted, target, mode)

# ===== reporting =====

ratio(numerator, denominator) = denominator == 0 ? nothing : numerator / denominator

function shown(numerator, denominator)::String
	value = ratio(numerator, denominator)
	isnothing(value) && return "–"
	return "$(round(value; digits = 3))  ($(numerator)/$(denominator))"
end

function describe(io::IO, record::Adjudication.ExaminationRecord, target)
	println(io, record.outcome)
	isempty(record.assertions) || print_wrapped(io, "      ", annotated(target, record))
	isempty(record.notes) || println(io, "      note: ", record.notes)
	return nothing
end

describe(io::IO, prediction::Union{Decided, Abstained}, target) =
	describe(io, prediction.record, target)
describe(io::IO, prediction::NotRun, target) =
	println(io, "not run (", prediction.status, ")")

function describe(io::IO, prediction::AuthoringFailure, target)
	println(io, prediction.status, ": ", prediction.detail)
	isempty(prediction.content) || print_wrapped(io, "      ", prediction.content)
	return nothing
end

describe(io::IO, ::Nothing, target) = println(io, "no gold record")
