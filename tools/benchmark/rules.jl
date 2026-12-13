const supplement = "SUPPLÉMENT AU DICTIONNAIRE"

struct RuleInput
	headword::String
	rubrique::Union{Nothing, String}
	target::String
	label_spans::Vector{UnitRange{Int}}
end

RuleInput(item::Adjudication.AdjudicationItem) = RuleInput(
	item.headword,
	item.rubrique,
	item.projection.text,
	[marker.span.start_byte:(marker.span.end_byte - 1) for marker in item.markers],
)

RuleInput(surface::AbstractDict) = RuleInput(
	surface["headword"],
	surface["rubrique"],
	surface["target"],
	[
		marker["span"]["start_byte"]:(marker["span"]["end_byte"] - 1)
		for marker in surface["markers"]
	],
)

struct HeadingOnlySupplement end
struct SupplementEtymology end
struct LabelsOnly end

const negative_rules = (HeadingOnlySupplement(), SupplementEtymology(), LabelsOnly())

rule_name(::HeadingOnlySupplement) = "heading_only_supplement"
rule_name(::SupplementEtymology) = "supplement_etymology"
rule_name(::LabelsOnly) = "labels_only"

has_words(text::AbstractString) =
	any(character -> isletter(character) || isdigit(character), text)

in_supplement(input::RuleInput) = input.rubrique == supplement

heading(input::RuleInput) = strip(first(split(input.headword, ',')))

function without_labels(input::RuleInput)::String
	bytes = Vector{UInt8}(input.target)
	for span in input.label_spans
		bytes[span] .= UInt8(' ')
	end
	return String(bytes)
end

applies(::LabelsOnly, input::RuleInput) = !has_words(without_labels(input))

function applies(::HeadingOnlySupplement, input::RuleInput)
	in_supplement(input) || return false
	remainder = replace(
		without_labels(input),
		Regex("^\\s*\\Q$(heading(input))\\E\\s*\\.") => "",
		r"Ajoutez\s*:" => "",
	)
	return !has_words(remainder)
end

etymology_opening(input::RuleInput) = Regex(
	"^\\s*(?:\\Q$(heading(input))\\E\\s*\\.\\s*)?" *
	"(?:Ajoutez\\s*:\\s*[-–—]\\s*ÉTYM\\.|[-–—]\\s*ÉTYM\\.\\s*Ajoutez\\s*:)",
)

const later_section = r"\s[-–—]\s+[A-ZÉÈ]{3,}\."

function applies(::SupplementEtymology, input::RuleInput)
	in_supplement(input) || return false
	opening = match(etymology_opening(input), input.target)
	isnothing(opening) && return false
	rest = SubString(input.target, opening.offset + ncodeunits(opening.match))
	return !occursin(later_section, rest)
end

function deciding_rule(input::RuleInput)
	index = findfirst(rule -> applies(rule, input), negative_rules)
	isnothing(index) && return nothing
	return negative_rules[index]
end
