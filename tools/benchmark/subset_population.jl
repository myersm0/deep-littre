using ArgParse
using Dates
using JSON
using TOML
using Unicode

const repository_root = normpath(joinpath(@__DIR__, "..", ".."))

function settings()
	specification = ArgParseSettings()

	@add_arg_table! specification begin
		"population_dir"
			help = "sample directory of the whole population"
			required = true
		"initials"
			help = "headword initials to keep, such as ABC"
			required = true
		"--sample-id"
			help = "default <population sample id>_<initials in lowercase>"
			default = nothing
		"--output-dir"
			default = joinpath(repository_root, "benchmark", "samples")
	end

	return parse_args(specification)
end

function initial(headword::AbstractString)::Union{Char, Nothing}
	isempty(headword) && return nothing
	return first(uppercase(Unicode.normalize(headword; stripmark = true)))
end

function read_membership(population_dir::AbstractString)
	lines = readlines(joinpath(population_dir, "membership.tsv"))
	header = popfirst!(lines)
	column = Dict(name => index for (index, name) in enumerate(split(header, '\t')))
	rows = [split(line, '\t') for line in lines if !isempty(line)]
	return header, column, rows
end

function surface_lines(population_dir::AbstractString, item_ids::Set{String})
	return [
		line for line in eachline(joinpath(population_dir, "surfaces.jsonl"))
		if !isempty(strip(line)) && JSON.parse(line)["item_id"] in item_ids
	]
end

function subset_manifest(population_manifest, sample_id, initials, sample_size)
	not_carried = ("sample_hash", "inclusion_probability", "created_utc")
	carried = filter(pair -> !(first(pair) in not_carried), population_manifest)
	return merge(carried, Dict(
		"sample_id" => sample_id,
		"created_utc" => string(now(UTC)),
		"design" => "population_sample_subset_by_headword_initial",
		"subset_of" => population_manifest["sample_id"],
		"headword_initials" => String(initials),
		"sample_size" => sample_size,
	))
end

function print_counts(rows, column, initials)
	initial_counts = Dict{Union{Char, Nothing}, Int}()
	for row in rows
		key = initial(row[column["headword"]])
		initial_counts[key] = get(initial_counts, key, 0) + 1
	end
	for letter in initials
		println("  $(letter)  $(get(initial_counts, letter, 0))")
	end
	without_headword = get(initial_counts, nothing, 0)
	without_headword == 0 ||
		println("  left out for having no headword: $(without_headword)")
	return nothing
end

function main()
	arguments = settings()
	population_dir = arguments["population_dir"]
	initials = Set(uppercase(arguments["initials"]))
	population_manifest = TOML.parsefile(joinpath(population_dir, "manifest.toml"))
	sample_id = something(
		arguments["sample-id"],
		"$(population_manifest["sample_id"])_$(lowercase(arguments["initials"]))",
	)
	output_dir = joinpath(arguments["output-dir"], sample_id)
	ispath(output_dir) && error("$(output_dir) already exists; not touching it")

	header, column, rows = read_membership(population_dir)
	kept = filter(row -> initial(row[column["headword"]]) in initials, rows)
	item_ids = Set(String(row[column["item_id"]]) for row in kept)
	surfaces = surface_lines(population_dir, item_ids)
	length(surfaces) == length(kept) || error(
		"found $(length(surfaces)) surfaces for $(length(kept)) members",
	)

	mkpath(output_dir)
	open(joinpath(output_dir, "membership.tsv"), "w") do io
		println(io, header)
		for row in kept
			println(io, join(row, '\t'))
		end
	end
	open(joinpath(output_dir, "surfaces.jsonl"), "w") do io
		foreach(line -> println(io, line), surfaces)
	end
	open(joinpath(output_dir, "manifest.toml"), "w") do io
		manifest = subset_manifest(
			population_manifest, sample_id, arguments["initials"], length(kept),
		)
		TOML.print(io, manifest; sorted = true)
	end

	println("$(sample_id): $(length(kept)) of $(length(rows)) blocks")
	print_counts(rows, column, sort(collect(initials)))
	println("output: $(output_dir)")
	return nothing
end

main()
