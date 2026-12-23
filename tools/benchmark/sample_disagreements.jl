using ArgParse
using Dates
using JSON
using Random
using SHA
using TOML
using Unicode

const repository_root = normpath(joinpath(@__DIR__, "..", ".."))

function settings()
	specification = ArgParseSettings()

	@add_arg_table! specification begin
		"subset_dir"
			help = "sample directory that both runs answered, such as the A–C subset"
			required = true
		"agreement_dir"
			help = "agreement.jl output for those runs, with its items.tsv"
			required = true
		"initials"
			help = "headword initials to draw from, such as AB"
			required = true
		"--n"
			arg_type = Int
			required = true
		"--floor"
			help = "blocks drawn from each category, or all of them if it has fewer"
			arg_type = Int
			default = 5
		"--seed"
			arg_type = Int
			required = true
		"--role"
			help = "development or protected"
			required = true
		"--sample-id"
			required = true
		"--exclude"
			help = "file of item ids, one per line, to leave out of the frame"
			default = nothing
		"--allow-dirty"
			action = :store_true
		"--output-dir"
			default = joinpath(repository_root, "benchmark", "samples")
	end

	return parse_args(specification)
end

const roles = ("development", "protected")

struct Disagreement
	item_id::String
	headword::String
	category::String
end

column_index(header::AbstractString) =
	Dict(name => index for (index, name) in enumerate(split(header, '\t')))

function initial(headword::AbstractString)::Union{Char, Nothing}
	isempty(headword) && return nothing
	return first(uppercase(Unicode.normalize(headword; stripmark = true)))
end

is_agreement(category::AbstractString) = startswith(category, "agree, ")

function read_disagreements(items_path::AbstractString)::Vector{Disagreement}
	lines = readlines(items_path)
	column = column_index(popfirst!(lines))
	rows = [split(line, '\t') for line in lines if !isempty(line)]
	return [
		Disagreement(
			row[column["item_id"]], row[column["headword"]], row[column["category"]],
		)
		for row in rows if !is_agreement(row[column["category"]])
	]
end

# the columns after category are the two runs' answers, headed by model
function run_models(items_path::AbstractString)::Vector{String}
	names = split(first(eachline(items_path)), '\t')
	return String.(names[(findfirst(==("category"), names) + 1):end])
end

read_exclusions(path::Nothing) = Set{String}()

read_exclusions(path::AbstractString) =
	Set(String(strip(line)) for line in eachline(path) if !isempty(strip(line)))

function strata(disagreements::Vector{Disagreement})::Dict{String, Vector{Disagreement}}
	grouped = Dict{String, Vector{Disagreement}}()
	for disagreement in disagreements
		push!(get!(grouped, disagreement.category, Disagreement[]), disagreement)
	end
	return grouped
end

# floor first, then the rest in proportion to what each category has left,
# rounded by largest remainder
function allocate(
	frame_sizes::Dict{String, Int}, n::Int, floor_size::Int
)::Dict{String, Int}
	names = sort(collect(keys(frame_sizes)))
	base = Dict(name => min(floor_size, frame_sizes[name]) for name in names)
	remaining = n - sum(values(base))
	remaining >= 0 || error(
		"a floor of $(floor_size) in $(length(names)) categories needs more than $(n)",
	)
	remaining == 0 && return base
	capacity = Dict(name => frame_sizes[name] - base[name] for name in names)
	total_capacity = sum(values(capacity))
	remaining <= total_capacity || error(
		"only $(sum(values(frame_sizes))) disagreements to draw $(n) from",
	)
	quota = Dict(name => remaining * capacity[name] / total_capacity for name in names)
	extra = Dict(name => floor(Int, quota[name]) for name in names)
	by_remainder = sort(names; by = name -> quota[name] - extra[name], rev = true)
	for name in first(by_remainder, remaining - sum(values(extra)))
		extra[name] += 1
	end
	return Dict(name => base[name] + extra[name] for name in names)
end

function draw(
	grouped::Dict{String, Vector{Disagreement}}, allocation::Dict{String, Int}, rng
)::Vector{Disagreement}
	drawn = Disagreement[]
	for name in sort(collect(keys(grouped)))
		members = grouped[name]
		append!(drawn, members[randperm(rng, length(members))[1:allocation[name]]])
	end
	return drawn[randperm(rng, length(drawn))]
end

new_item_id(sample_id::AbstractString, rank::Int) = "$(sample_id):$(lpad(rank, 4, '0'))"

function read_membership(subset_dir::AbstractString)
	lines = readlines(joinpath(subset_dir, "membership.tsv"))
	header = popfirst!(lines)
	column = column_index(header)
	rows = [split(line, '\t') for line in lines if !isempty(line)]
	return header, column, Dict(String(row[column["item_id"]]) => row for row in rows)
end

function read_surfaces(subset_dir::AbstractString, item_ids::Set{String})
	surfaces = Dict{String, String}()
	for line in eachline(joinpath(subset_dir, "surfaces.jsonl"))
		isempty(strip(line)) && continue
		item_id = String(JSON.parse(line)["item_id"])
		item_id in item_ids && (surfaces[item_id] = line)
	end
	return surfaces
end

# a textual replacement keeps the rest of the line byte for byte
function renamed_surface(
	line::AbstractString, old_id::AbstractString, new_id::AbstractString
)
	field = "\"item_id\":\"$(old_id)\""
	count(field, line) == 1 || error("item_id $(old_id) not found once in its surface")
	return replace(line, field => "\"item_id\":\"$(new_id)\"")
end

function git_value(command)
	try
		return cd(repository_root) do
			String(strip(read(pipeline(command; stderr = devnull), String)))
		end
	catch
		return "unknown"
	end
end

function stratum_table(frame_sizes, allocation)
	return Dict(
		name => Dict(
			"frame_size" => frame_sizes[name],
			"drawn" => allocation[name],
			"inclusion_probability" => allocation[name] / frame_sizes[name],
		)
		for name in keys(frame_sizes)
	)
end

function sample_manifest(subset_manifest, arguments, details)
	not_carried = (
		"sample_id", "created_utc", "role", "frame", "design", "subset_of",
		"headword_initials", "sample_size", "seed", "rng", "sample_hash",
		"inclusion_probability",
	)
	carried = filter(pair -> !(first(pair) in not_carried), subset_manifest)
	return merge(carried, Dict(
		"sample_id" => arguments["sample-id"],
		"created_utc" => string(now(UTC)),
		"role" => arguments["role"],
		"frame" => "disagreements",
		"design" => "stratified_by_agreement_category",
		"drawn_from" => subset_manifest["sample_id"],
		"headword_initials" => uppercase(arguments["initials"]),
		"sample_size" => arguments["n"],
		"floor" => arguments["floor"],
		"seed" => arguments["seed"],
		"rng" => "MersenneTwister/randperm",
		"repository_commit" => git_value(`git rev-parse HEAD`),
		"julia_version" => string(VERSION),
	), details)
end

function print_allocation(frame_sizes, allocation)
	width = maximum(length, keys(frame_sizes))
	println("  $(rpad("category", width))  frame  drawn")
	for name in sort(collect(keys(frame_sizes)); by = name -> -frame_sizes[name])
		println(
			"  $(rpad(name, width))  $(lpad(frame_sizes[name], 5))  ",
			lpad(allocation[name], 5),
		)
	end
	return nothing
end

function main()
	arguments = settings()
	arguments["role"] in roles ||
		error("--role must be one of $(join(roles, ", ")); got $(arguments["role"])")
	dirty = !isempty(git_value(`git status --porcelain`))
	if dirty && arguments["role"] != "development" && !arguments["allow-dirty"]
		error("refusing to draw a $(arguments["role"]) sample from a dirty working tree")
	end
	sample_id = arguments["sample-id"]
	output_dir = joinpath(arguments["output-dir"], sample_id)
	ispath(output_dir) && error("$(output_dir) already exists; not touching it")

	subset_dir = arguments["subset_dir"]
	subset_manifest = TOML.parsefile(joinpath(subset_dir, "manifest.toml"))
	items_path = joinpath(arguments["agreement_dir"], "items.tsv")
	initials = Set(uppercase(arguments["initials"]))
	exclusions = read_exclusions(arguments["exclude"])

	in_initials = filter(
		disagreement -> initial(disagreement.headword) in initials,
		read_disagreements(items_path),
	)
	excluded = filter(disagreement -> disagreement.item_id in exclusions, in_initials)
	frame = filter(disagreement -> !(disagreement.item_id in exclusions), in_initials)
	grouped = strata(frame)
	frame_sizes = Dict(name => length(members) for (name, members) in grouped)
	allocation = allocate(frame_sizes, arguments["n"], arguments["floor"])
	drawn = draw(grouped, allocation, MersenneTwister(arguments["seed"]))

	header, column, membership = read_membership(subset_dir)
	surfaces = read_surfaces(subset_dir, Set(member.item_id for member in drawn))
	missing_ids = filter(member -> !haskey(surfaces, member.item_id), drawn)
	isempty(missing_ids) || error(
		"$(length(missing_ids)) drawn items are not in $(subset_dir), " *
		"such as $(first(missing_ids).item_id)",
	)

	mkpath(output_dir)
	open(joinpath(output_dir, "membership.tsv"), "w") do io
		println(io, header)
		for (rank, member) in enumerate(drawn)
			row = copy(membership[member.item_id])
			row[column["rank"]] = string(rank)
			row[column["item_id"]] = new_item_id(sample_id, rank)
			println(io, join(row, '\t'))
		end
	end
	open(joinpath(output_dir, "surfaces.jsonl"), "w") do io
		for (rank, member) in enumerate(drawn)
			println(
				io, 
				renamed_surface(
					surfaces[member.item_id], member.item_id, new_item_id(sample_id, rank),
				)
			)
		end
	end
	open(joinpath(output_dir, "strata.tsv"), "w") do io
		println(io, join(("rank", "item_id", "drawn_from_item_id", "category"), '\t'))
		for (rank, member) in enumerate(drawn)
			println(
				io, 
				join(
					(rank, new_item_id(sample_id, rank), member.item_id, member.category), 
					'\t',
				)
			)
		end
	end
	open(joinpath(output_dir, "excluded.txt"), "w") do io
		foreach(disagreement -> println(io, disagreement.item_id), excluded)
	end
	open(joinpath(output_dir, "manifest.toml"), "w") do io
		details = Dict(
			"agreement_items_sha256" => bytes2hex(open(sha256, items_path)),
			"agreement_models" => run_models(items_path),
			"excluded_from_frame" => length(excluded),
			"frame_size" => length(frame),
			"repository_dirty" => dirty,
			"strata" => stratum_table(frame_sizes, allocation),
		)
		TOML.print(
			io, sample_manifest(subset_manifest, arguments, details); sorted = true,
		)
	end

	println(
		"$(sample_id) ($(arguments["role"])): $(length(drawn)) of $(length(frame)) ",
		"disagreements with initials $(join(sort(collect(initials))))",
	)
	isempty(excluded) || println("  $(length(excluded)) left out of the frame")
	print_allocation(frame_sizes, allocation)
	println("output: $(output_dir)")
	return nothing
end

main()
