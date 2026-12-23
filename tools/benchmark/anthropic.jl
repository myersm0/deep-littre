const anthropic_version = "2023-06-01"

const efforts = ("model-default", "low", "medium", "high", "xhigh", "max")

const retryable_statuses = (429, 500, 502, 503, 504, 529)

const retry_limit = 6

default_endpoint(::Anthropic) = "https://api.anthropic.com/v1/messages"

default_answer_tokens(::Anthropic) = 16000

function check_settings(::Anthropic, arguments)
	arguments["effort"] in efforts ||
		error("--effort must be one of $(join(efforts, ", "))")
	haskey(ENV, "ANTHROPIC_API_KEY") || error("set ANTHROPIC_API_KEY")
	return nothing
end

backend_settings(::Anthropic, arguments) = Dict{String, Any}(
	"backend" => "anthropic",
	"endpoint" => arguments["endpoint"],
	"max_answer_tokens" => arguments["max-answer-tokens"],
	"effort" => arguments["effort"],
)

run_environment(::Anthropic, arguments) = Dict{String, Any}()

# ===== price =====

struct Prices
	input::Float64
	output::Float64
	cache_write::Float64
	cache_read::Float64
end

# dollars per million tokens, platform.claude.com/docs/en/about-claude/pricing, 2026-10
const prices = Dict(
	"claude-opus-5-5" => Prices(4.0, 20.0, 5.0, 0.2),
	"claude-sonnet-5-5" => Prices(2.0, 10.0, 2.5, 0.1),
	"claude-fable-5-1" => Prices(10.0, 50.0, 12.5, 0.25),
)

model_prices(::Anthropic, model) = get(prices, model, nothing)

function reply_cost(prices::Prices, reply::ModelReply)::Float64
	dollars = reply.prompt_tokens * prices.input +
		reply.cache_write_tokens * prices.cache_write +
		reply.cache_read_tokens * prices.cache_read +
		reply.answer_tokens * prices.output
	return dollars / 1_000_000
end

# ===== request =====

strict_schema(value) = value

strict_schema(values::AbstractVector) = map(strict_schema, values)

function strict_schema(schema::NamedTuple)
	strict = map(strict_schema, schema)
	get(schema, :type, nothing) == "object" || return strict
	return merge((additionalProperties = false,), strict)
end

text_block(text) = Dict{String, Any}("type" => "text", "text" => text)

function anthropic_conversation(messages)
	system = [text_block(first(messages)["content"])]
	turns = [
		Dict("role" => message["role"], "content" => [text_block(message["content"])])
		for message in messages[2:end]
	]
	shared = length(turns) > 1 ? turns[end - 1]["content"] : system
	only(shared)["cache_control"] = Dict("type" => "ephemeral")
	return system, turns
end

function request_body(::Anthropic, arguments, messages)::String
	system, turns = anthropic_conversation(messages)
	output_config = Dict{String, Any}(
		"format" => Dict(
			"type" => "json_schema",
			"schema" => strict_schema(answer_schema(answer_order(arguments["answer-order"]))),
		),
	)
	if arguments["effort"] != "model-default"
		output_config["effort"] = arguments["effort"]
	end
	return JSON.json(Dict(
		"model" => arguments["model"],
		"max_tokens" => arguments["max-answer-tokens"],
		"system" => system,
		"messages" => turns,
		"output_config" => output_config,
	))
end

# ===== reply =====

function retry_wait(response::Downloads.Response, try_number::Int)::Int
	backoff = 15 * 2^(try_number - 1)
	index = findfirst(
		header -> lowercase(first(header)) == "retry-after", response.headers,
	)
	isnothing(index) && return backoff
	return something(tryparse(Int, last(response.headers[index])), backoff)
end

function ask_model(::Anthropic, arguments, messages)::ModelReply
	body = request_body(Anthropic(), arguments, messages)
	headers = [
		"Content-Type" => "application/json",
		"x-api-key" => ENV["ANTHROPIC_API_KEY"],
		"anthropic-version" => anthropic_version,
	]
	for try_number in 1:retry_limit
		output = IOBuffer()
		response = Downloads.request(
			arguments["endpoint"];
			method = "POST",
			headers = headers,
			input = IOBuffer(body),
			output = output,
			timeout = arguments["timeout"],
			downloader = downloader,
		)
		text = String(take!(output))
		response.status == 200 && return anthropic_reply(JSON.parse(text))
		response.status in retryable_statuses ||
			error("anthropic: HTTP $(response.status): $(text)")
		wait = retry_wait(response, try_number)
		println("    HTTP $(response.status), retrying in $(wait) s")
		sleep(wait)
	end
	error("anthropic: no answer after $(retry_limit) tries")
end

function anthropic_reply(reply)::ModelReply
	blocks = reply["content"]
	usage = reply["usage"]
	stop_reason = something(reply["stop_reason"], "")
	return ModelReply(
		join(block["text"] for block in blocks if block["type"] == "text"),
		join(
			something(get(block, "thinking", ""), "")
			for block in blocks if block["type"] == "thinking"
		),
		stop_reason,
		stop_reason == "max_tokens",
		usage["input_tokens"],
		something(get(usage, "cache_creation_input_tokens", 0), 0),
		something(get(usage, "cache_read_input_tokens", 0), 0),
		usage["output_tokens"],
	)
end
