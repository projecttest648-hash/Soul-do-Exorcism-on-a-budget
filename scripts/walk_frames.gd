extends RefCounted
## Shared walk timing and sprite-sheet geometry. Keep this independent of the
## resident Sprite2D so the editor can parse player scenes during an NPC reload.
const FRAME_SECONDS := 0.18
const SPEED := 34.56
const TILE := 64
const COLUMNS := 4
const BANK := 16
const RAIN_OFFSET := 3 * BANK

static func direction_row(direction: Vector2) -> int:
	if absf(direction.x) > absf(direction.y):
		return 1 if direction.x < 0 else 2
	return 3 if direction.y < 0 else 0

static func pose(row: int, seconds: float, moving: bool) -> int:
	return row * COLUMNS + ((walk_step(seconds) >> 1) if moving else 1)

static func rows(sheet: Texture2D) -> int:
	return floori(sheet.get_height() / float(TILE))

static func has_stride(sheet: Texture2D) -> bool:
	return sheet.get_width() == TILE * COLUMNS and sheet.get_height() * COLUMNS == TILE * 2 * RAIN_OFFSET

static func walk_step(seconds: float) -> int:
	# Keep exact frame boundaries stable when delta is accumulated.
	return floori(seconds * 2.0 / FRAME_SECONDS + 0.00001) % 8

static func player_pose(sheet: Texture2D, row: int, seconds: float, moving: bool) -> int:
	if not moving or not has_stride(sheet):
		return pose(row, seconds, moving)
	# Dan's first bank holds the original poses. Even and odd steps occupy
	# the next two banks. Rain gear has a matching set at RAIN_OFFSET.
	var step := walk_step(seconds)
	return row * COLUMNS + (step >> 1) + BANK * (1 + step % 2)
