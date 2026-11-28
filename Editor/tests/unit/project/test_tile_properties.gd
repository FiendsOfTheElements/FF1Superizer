extends GutTest


func test_each_flag_is_independent() -> void:
	for flag: int in TileProperties.Flag.values():
		for other: int in TileProperties.Flag.values():
			assert_eq(TileProperties.has_flag(flag, other), flag == other)


func test_events() -> void:
	for event: int in TileProperties.Event.values():
		assert_eq(TileProperties.event(event | TileProperties.Flag.NO_WALK), event)


func test_fights() -> void:
	for fight: int in TileProperties.Fight.values():
		var word := fight | TileProperties.Flag.FOREST
		assert_true(TileProperties.is_fight(word))
		assert_false(TileProperties.is_teleport(word))
		assert_eq(TileProperties.fight(word), fight)


func test_teleports_are_never_fights() -> void:
	for index in [0, TileProperties.TELEPORT_INDEX_MASK]:
		var word: int = TileProperties.TELEPORT_BIT | (index << TileProperties.TELEPORT_INDEX_SHIFT)
		assert_true(TileProperties.is_teleport(word))
		assert_false(TileProperties.is_fight(word))
		assert_eq(TileProperties.teleport_index(word), index)


func test_plain_tile_has_nothing() -> void:
	assert_false(TileProperties.is_fight(0))
	assert_false(TileProperties.is_teleport(0))
	assert_eq(TileProperties.event(0), TileProperties.Event.NONE)


func test_decode_reads_little_endian_words() -> void:
	var words := PackedInt32Array([TileProperties.Fight.OCEAN | TileProperties.Flag.DOCK, TileProperties.TELEPORT_BIT | TileProperties.Event.AIRSHIP])
	var bytes := PackedByteArray()
	bytes.resize(words.size() * TileProperties.WORD_BYTES)
	for i in words.size():
		bytes.encode_u16(i * TileProperties.WORD_BYTES, words[i])
	assert_eq(TileProperties.decode(bytes), words)


func test_with_flag_toggles_only_that_flag() -> void:
	var base := TileProperties.Fight.LAND | TileProperties.Event.CHIME
	for flag: int in TileProperties.Flag.values():
		var on := TileProperties.with_flag(base, flag, true)
		assert_true(TileProperties.has_flag(on, flag))
		assert_eq(on & ~flag, base)
		assert_eq(TileProperties.with_flag(on, flag, false), base)


func test_with_event_preserves_other_bits() -> void:
	var base := TileProperties.Fight.RIVER | TileProperties.Flag.DOCK
	for event: int in TileProperties.Event.values():
		var word := TileProperties.with_event(base | TileProperties.Event.AIRSHIP, event)
		assert_eq(TileProperties.event(word), event)
		assert_eq(word & ~TileProperties.EVENT_MASK, base)


func test_with_fight_replaces_domain_and_can_clear() -> void:
	for fight: int in TileProperties.Fight.values():
		var word := TileProperties.with_fight(TileProperties.Fight.OCEAN | TileProperties.Flag.FOREST, fight, true)
		assert_eq(TileProperties.fight(word), fight)
		assert_true(TileProperties.has_flag(word, TileProperties.Flag.FOREST))
		var cleared := TileProperties.with_fight(word, fight, false)
		assert_false(TileProperties.is_fight(cleared))
		assert_true(TileProperties.has_flag(cleared, TileProperties.Flag.FOREST))


func test_teleport_zeroes_high_byte_and_blocks_fight() -> void:
	var word := TileProperties.with_teleport(TileProperties.Fight.OCEAN | TileProperties.Flag.DOCK, true)
	assert_true(TileProperties.is_teleport(word))
	assert_eq(word & TileProperties.FIGHT_MASK, TileProperties.TELEPORT_BIT)
	assert_true(TileProperties.has_flag(word, TileProperties.Flag.DOCK))
	assert_eq(TileProperties.with_fight(word, TileProperties.Fight.LAND, true), word)
	assert_eq(TileProperties.with_teleport(word, false), TileProperties.Flag.DOCK)
