#!/usr/bin/env bash
# usage: tools/benchmark/score_development.sh <prompt.toml>
set -euo pipefail

prompt="$1"
samples=(
	decomposition_development_002
	decomposition_development_004
	decomposition_development_005
)
models=(qwen4:35b-a3b gemma4:31b)
prompt_name=$(grep -m1 '^name' "$prompt" | cut -d'"' -f2)

run_dir() {
	local sample="$1" model="$2"
	echo "benchmark/samples/${sample}/predictions/${prompt_name}__${model//[^A-Za-z0-9._-]/_}"
}

for sample in "${samples[@]}"; do
	for model in "${models[@]}"; do
		julia --project=. tools/benchmark/score.jl \
			"benchmark/samples/${sample}" "$(run_dir "$sample" "$model")"
	done
	julia --project=. tools/benchmark/compare_runs.jl \
		"benchmark/samples/${sample}" \
		"$(run_dir "$sample" "${models[0]}")" "$(run_dir "$sample" "${models[1]}")" \
		--output "benchmark/samples/${sample}/comparison-${prompt_name}"
done
