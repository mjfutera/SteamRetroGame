extends Node

## Thin wrapper around platform services (Steamworks via GodotSteam for now).
## Game code should only ever call Store.*, never touch the Steam singleton
## directly, so other storefronts can be added later without touching gameplay code.
##
## GodotSteam is not wired in yet: it ships as a custom Godot build (its own
## editor + export templates, not a drop-in GDExtension like addons/godot-sqlite),
## and using it for real also needs a registered Steamworks App ID. Until both
## of those are set up, every call below is a safe no-op that just logs.

var _steam_ready: bool = false

func _ready() -> void:
	_steam_ready = Engine.has_singleton("Steam")
	if _steam_ready:
		print("Store: Steam singleton detected.")
	else:
		print("Store: running without Steam (no GodotSteam build) — calls are no-ops.")

func submit_score(leaderboard_name: String, score: int) -> void:
	if not _steam_ready:
		print("Store.submit_score (stub): %s = %d" % [leaderboard_name, score])
		return
	# Steam.findLeaderboard(leaderboard_name) then Steam.uploadLeaderboardScore(score) once found.

func grant_item(item_id: String) -> void:
	if not _steam_ready:
		print("Store.grant_item (stub): %s" % item_id)
		return
	# Steam inventory / stats API call goes here once GodotSteam is linked.

func buy(item_id: String) -> void:
	if not _steam_ready:
		print("Store.buy (stub): %s" % item_id)
		return
	# Steam Overlay purchase flow goes here once GodotSteam is linked.
