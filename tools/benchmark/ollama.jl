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
