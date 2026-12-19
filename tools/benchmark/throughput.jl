using ArgParse
using Dates
using JSON
using DeepLittre: Adjudication

include("rules.jl")

function settings()
	table = ArgParseSettings(
		description = "Measure a run's throughput from when its records were written.",
	)
	@add_arg_table! table begin
		"run_dir"
			help = "a run directory written by predict.jl"
			required = true
		"sample_dir"
			help = "the sample the run is over"
			required = true
		"--retries"
			help = "further attempts after an authoring failure, as given to predict.jl"
			arg_type = Int
			default = 1
		"--stop-minutes"
			help = "a gap between records longer than this counts as a stop"
			arg_type = Int
			default = 10
		"--hours"
			help = "how many recent hours to list"
			arg_type = Int
			default = 24
	end
	return parse_args(table)
end

struct Written
	time::DateTime
	by_rule::Bool
end

const skipped_statuses = ("missing_block", "ineligible", "surface_changed")

minutes(period) = Dates.value(convert(Millisecond, period)) / 60_000

created_time(text::AbstractString) = DateTime(chopsuffix(text, "Z"))

function read_written(run_dir::AbstractString)::Vector{Written}
	written = Written[]
	for line in eachline(joinpath(run_dir, "records.jsonl"))
		isempty(strip(line)) && continue
		record = JSON.parse(line)
		by_rule = startswith(record["decision_procedure"], "rule/")
		push!(written, Written(created_time(record["created"]), by_rule))
	end
	return sort(written; by = entry -> entry.time)
end

struct ResponseSummary
	finished::Set{String}
	model_seconds::Float64
end

function read_responses(run_dir::AbstractString, retries::Int)::ResponseSummary
	settled = Set{String}()
	failures = Dict{String, Int}()
	model_seconds = 0.0
	for line in eachline(joinpath(run_dir, "responses.jsonl"))
		isempty(strip(line)) && continue
		response = JSON.parse(line)
		status = response["status"]
		status == "transport_error" && continue
		model_seconds += something(response["seconds"], 0.0)
		item_id = response["item_id"]
		if status == "committed" || status in skipped_statuses
			push!(settled, item_id)
			continue
		end
		failures[item_id] = get(failures, item_id, 0) + 1
	end
	exhausted = [item_id for (item_id, count) in failures if count >= 1 + retries]
	return ResponseSummary(union(settled, exhausted), model_seconds)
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

struct Stop
	from::DateTime
	until::DateTime
end

function stops(times::Vector{DateTime}, longest_gap::Period)::Vector{Stop}
	pairs = zip(times[1:(end - 1)], times[2:end])
	return [
		Stop(earlier, later) for (earlier, later) in pairs
		if later - earlier > longest_gap
	]
end

function rate_over(model_times::Vector{DateTime}, from::DateTime, until::DateTime)
	from < first(model_times) && return nothing
	return count(time -> from < time <= until, model_times) / minutes(until - from)
end

rate_text(rate::Real) = lpad(round(rate; digits = 1), 6)
rate_text(::Nothing) = "  (the run is younger than this)"

function rate_line(io::IO, label, rate)
	println(io, "    ", rpad(label, 16), rate_text(rate))
	return nothing
end

local_label(time::DateTime, offset::Period) =
	Dates.format(time + offset, dateformat"e d u HH:MM")

function print_hours(io::IO, model_times, until, hours, offset)
	last_hour = floor(until, Hour)
	buckets = [last_hour - Hour(back) for back in (hours - 1):-1:0]
	counts = map(buckets) do bucket
		return count(time -> floor(time, Hour) == bucket, model_times)
	end
	widest = max(maximum(counts), 1)
	println(io, "\n  blocks answered by the model, by hour (local time)")
	for (bucket, answered) in zip(buckets, counts)
		bar = repeat('█', round(Int, 40 * answered / widest))
		println(io, "    ", local_label(bucket, offset), lpad(answered, 6), "  ", bar)
	end
	return nothing
end

function main()
	arguments = settings()
	run_dir = arguments["run_dir"]
	offset = round(now() - now(UTC), Minute)
	until = now(UTC)

	written = read_written(run_dir)
	isempty(written) && error("no records in $(run_dir)")
	responses = read_responses(run_dir, arguments["retries"])
	inputs = read_rule_inputs(arguments["sample_dir"])
	remaining = filter(collect(keys(inputs))) do item_id
		return !(item_id in responses.finished)
	end
	remaining_for_model = count(remaining) do item_id
		return isnothing(deciding_rule(inputs[item_id]))
	end

	times = [entry.time for entry in written]
	model_times = [entry.time for entry in written if !entry.by_rule]
	found_stops = stops(times, Minute(arguments["stop-minutes"]))
	stopped = sum(
		(stop.until - stop.from for stop in found_stops);
		init = Millisecond(0),
	)
	span = last(times) - first(times)
	running = span - stopped

	println("$(run_dir)\n")
	println(
		"  $(length(inputs)) blocks; finished $(length(responses.finished)); ",
		"remaining $(length(remaining)), $(remaining_for_model) of them for the model",
	)
	println(
		"  first record $(local_label(first(times), offset)), ",
		"last $(local_label(last(times), offset)), ",
		"$(round(Int, minutes(until - last(times)))) min ago",
	)
	println(
		"  stops longer than $(arguments["stop-minutes"]) min: ",
		"$(length(found_stops)), ",
		"$(round(minutes(stopped) / 60; digits = 1)) h in all",
	)
	for stop in found_stops
		println(
			"    ", local_label(stop.from, offset),
			" to ", local_label(stop.until, offset),
			"  ", round(minutes(stop.until - stop.from) / 60; digits = 1), " h",
		)
	end
	println(
		"  time spent waiting on the model: ",
		"$(round(Int, 100 * responses.model_seconds / 60 / minutes(running)))% ",
		"of the time the run wasn't stopped",
	)

	println("\n  blocks answered by the model per minute")
	recent = rate_over(model_times, until - Hour(3), until)
	while_running = length(model_times) / minutes(running)
	rate_line(stdout, "last hour", rate_over(model_times, until - Hour(1), until))
	rate_line(stdout, "last 3 hours", recent)
	rate_line(stdout, "last 12 hours", rate_over(model_times, until - Hour(12), until))
	rate_line(stdout, "while running", while_running)
	rate_line(stdout, "wall clock", length(model_times) / minutes(span))

	println("\n  time left for $(remaining_for_model) blocks, if the run doesn't stop")
	estimates = (
		("at the last 3 hours' rate", recent),
		("at the rate while running", while_running),
	)
	for (label, rate) in estimates
		isnothing(rate) && continue
		left = Minute(round(Int, remaining_for_model / rate))
		println(
			"    ", rpad(label, 28),
			lpad(round(minutes(left) / 60; digits = 1), 6), " h,",
			"  finishing about ", local_label(until + left, offset),
		)
	end

	print_hours(stdout, model_times, until, arguments["hours"], offset)
	return nothing
end

main()
