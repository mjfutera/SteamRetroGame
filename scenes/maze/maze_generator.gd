## Recursive-backtracker maze generator. No scene node needed, pure data:
## call MazeGenerator.generate(cols, rows) and get a rows x cols array of
## {"n":bool,"s":bool,"e":bool,"w":bool} wall flags (true = wall present).

static func generate(cols: int, rows: int, seed_value: int = -1) -> Array:
	var rng := RandomNumberGenerator.new()
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()

	var cells := []
	for y in rows:
		var row := []
		for x in cols:
			row.append({"n": true, "s": true, "e": true, "w": true})
		cells.append(row)

	var visited := []
	for y in rows:
		var row := []
		for x in cols:
			row.append(false)
		visited.append(row)

	var stack: Array[Vector2i] = [Vector2i(0, 0)]
	visited[0][0] = true

	while not stack.is_empty():
		var current: Vector2i = stack[-1]
		var neighbors := _unvisited_neighbors(current, cols, rows, visited)
		if neighbors.is_empty():
			stack.pop_back()
			continue
		var next: Vector2i = neighbors[rng.randi_range(0, neighbors.size() - 1)]
		_remove_wall(cells, current, next)
		visited[next.y][next.x] = true
		stack.append(next)

	return cells


static func _unvisited_neighbors(cell: Vector2i, cols: int, rows: int, visited: Array) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var dirs := [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]
	for d in dirs:
		var n: Vector2i = cell + d
		if n.x >= 0 and n.x < cols and n.y >= 0 and n.y < rows and not visited[n.y][n.x]:
			result.append(n)
	return result


static func _remove_wall(cells: Array, a: Vector2i, b: Vector2i) -> void:
	if b.x > a.x:
		cells[a.y][a.x]["e"] = false
		cells[b.y][b.x]["w"] = false
	elif b.x < a.x:
		cells[a.y][a.x]["w"] = false
		cells[b.y][b.x]["e"] = false
	elif b.y > a.y:
		cells[a.y][a.x]["s"] = false
		cells[b.y][b.x]["n"] = false
	elif b.y < a.y:
		cells[a.y][a.x]["n"] = false
		cells[b.y][b.x]["s"] = false
