const think_settings = Dict(
	"model-default" => nothing,
	"on" => true,
	"off" => false,
	"low" => "low",
	"medium" => "medium",
	"high" => "high",
)

function think_setting(name::AbstractString)
	haskey(think_settings, name) ||
		error("--think must be one of $(join(sort(collect(keys(think_settings))), ", "))")
	return think_settings[name]
end

default_endpoint(::Ollama) = "http://localhost:11434/api/chat"

default_answer_tokens(::Ollama) = 1024

function check_settings(::Ollama, arguments)
	think_setting(arguments["think"])
	return nothing
end

backend_settings(::Ollama, arguments) = Dict{String, Any}(
	"endpoint" => arguments["endpoint"],
	"temperature" => arguments["temperature"],
	"seed" => arguments["seed"],
	"context_length" => arguments["context-length"],
	"max_answer_tokens" => arguments["max-answer-tokens"],
	"think" => arguments["think"],
)

model_prices(::Ollama, model) = nothing

api_root(endpoint::AbstractString) = replace(endpoint, r"/api/chat/?$" => "")

function ollama_get(arguments, path::AbstractString)
	output = IOBuffer()
	Downloads.request(
		api_root(arguments["endpoint"]) * path;
		output = output,
		timeout = 60.0,
		downloader = downloader,
	)
	return JSON.parse(String(take!(output)))
end

# ollama lists a model given without a tag under :latest
installed_names(model::AbstractString) =
	occursin(':', model) ? [model] : [model, "$(model):latest"]

function run_environment(::Ollama, arguments)::Dict{String, Any}
	models = ollama_get(arguments, "/api/tags")["models"]
	names = installed_names(arguments["model"])
	index = findfirst(entry -> entry["name"] in names, models)
	isnothing(index) && error("ollama: $(arguments["model"]) is not installed")
	return Dict{String, Any}(
		"ollama_version" => ollama_get(arguments, "/api/version")["version"],
		"model_digest" => models[index]["digest"],
	)
end

function request_body(::Ollama, arguments, messages)::String
	body = Dict{String, Any}(
		"model" => arguments["model"],
		"messages" => messages,
		"stream" => false,
		"format" => answer_schema(answer_order(arguments["answer-order"])),
		"options" => Dict(
			"temperature" => arguments["temperature"],
			"seed" => arguments["seed"],
			"num_ctx" => arguments["context-length"],
			"num_predict" => arguments["max-answer-tokens"],
		),
	)
	think = think_setting(arguments["think"])
	isnothing(think) || (body["think"] = think)
	return JSON.json(body)
end

function ask_model(::Ollama, arguments, messages)::ModelReply
	output = IOBuffer()
	Downloads.request(
		arguments["endpoint"];
		method = "POST",
		headers = ["Content-Type" => "application/json"],
		input = IOBuffer(request_body(Ollama(), arguments, messages)),
		output = output,
		timeout = arguments["timeout"],
		downloader = downloader,
	)
	reply = JSON.parse(String(take!(output)))
	haskey(reply, "error") && error("ollama: $(reply["error"])")
	stop_reason = something(get(reply, "done_reason", ""), "")
	return ModelReply(
		reply["message"]["content"],
		something(get(reply["message"], "thinking", ""), ""),
		stop_reason,
		stop_reason == "length",
		get(reply, "prompt_eval_count", 0),
		0,
		0,
		get(reply, "eval_count", 0),
	)
end
