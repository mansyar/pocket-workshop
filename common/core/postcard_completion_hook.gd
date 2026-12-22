class_name PostcardCompletionHook
extends RefCounted

## Pure postcard-completion hook contract for the thin MVP shell (FR-2).
##
## Invokes observers once per newly completed card with bench, card, and
## postcard ids. Restoring completed cards seeds the seen set without firing,
## so load, profile restore, replay, and duplicate completion events stay quiet.
## Holds no scene tree, player data, autoload, or persistence references.

signal postcard_completed(bench_id: String, card_id: String, postcard_id: String)

var _completed_cards: Dictionary = {}


func _init(completed_card_ids: Array = []) -> void:
	restore_completed(completed_card_ids)


func restore_completed(card_ids: Array) -> void:
	for item: Variant in card_ids:
		var clean_card_id: String = str(item).strip_edges()
		if not clean_card_id.is_empty():
			_completed_cards[clean_card_id] = true


func is_completed(card_id: String) -> bool:
	return _completed_cards.has(card_id.strip_edges())


func complete(bench_id: String, card_id: String, postcard_id: String) -> bool:
	var clean_bench_id: String = bench_id.strip_edges()
	var clean_card_id: String = card_id.strip_edges()
	if clean_bench_id.is_empty() or clean_card_id.is_empty():
		return false
	if _completed_cards.has(clean_card_id):
		return false
	_completed_cards[clean_card_id] = true
	postcard_completed.emit(clean_bench_id, clean_card_id, postcard_id.strip_edges())
	return true


func completed_count() -> int:
	return _completed_cards.size()
