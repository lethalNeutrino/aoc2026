import "sample.txt" as sample : Str
import "input.txt" as input : Str

lines : Str -> List(Str)
lines = |text| text.trim().split_on("\n")

check_square = |lst, top, bottom, left, right| {
	if top - bottom != right - left {
		return Ok(False)
	}
	top_left = (lst.get(top)?.get(left)?) == '#'
	top_right = (lst.get(top)?.get(right)?) == '#'
	bottom_left = (lst.get(bottom)?.get(left)?) == '#'
	bottom_right = (lst.get(bottom)?.get(right)?) == '#'
	if top_left and top_right and bottom_left and bottom_right {
		Ok(True)
	} else {
		Ok(False)
	}
}

part1 : Str, Bool -> Try(I64, [OutOfBounds])
part1 = |text, debug| {
	grid = lines(text) |> List.map(Str.to_utf8)
	$total : I64
	var $total = 0
	for i in 1..<grid.len()
		for j in 0..<i {
			row_len = grid.get(i)?.len()
			for r in 1..<row_len {
				if (grid.get(i)?.get(r)?) == '#' and (grid.get(j)?.get(r)?) == '#' {
					for l in 0..<r {
						if check_square(grid, i, j, l, r)? {
							if debug {
								dbg (i, j, l, r)
							}
							$total = $total + 1
						}
					}
				}
			}
		}
	Ok($total)
}

# Square: given point A and point B, we can uniquely figure this out

check_square_2 : List(List(U8)), I64, I64, I64, I64, Bool -> Try(Bool, [OutOfBounds])
check_square_2 = |lst, x1, y1, x2, y2, debug| {
      # p1 = (lst.get(x1.to_u64_wrap())?.get(y1.to_u64_wrap())?) == '#'
	p2 = (lst.get(x2.to_u64_wrap())?.get(y2.to_u64_wrap())?) == '#'
  if !p2 {
      return Ok(False)
    }
	dx = x2 - x1
	dy = y2 - y1

	if dx == 0 and dy == 0 {
		return Ok(False)
	}

	y3 = y1 + dx
	x3 = x1 - dy

	y4 = y3 + dy
	x4 = x3 + dx

  if y3 < 0 or x3 < 0 or y4 < 0 or x4 < 0 {
    return Ok(False)
  }

	p3 = (lst.get(x3.to_u64_wrap())?.get(y3.to_u64_wrap())?) == '#'
  if !p3 {
      return Ok(False)
    }
	p4 = (lst.get(x4.to_u64_wrap())?.get(y4.to_u64_wrap())?) == '#'
  if !p4 {
      return Ok(False)
    }

	if debug {
    dbg dx
    dbg dy
		dbg (x1, y1)
		dbg (x2, y2)
		dbg (x3, y3)
		dbg (x4, y4)
      dbg "---"
	}

	Ok(p2 and p3 and p4)
}

part2 : Str, Bool -> Try(I64, [OutOfBounds])
part2 = |text, debug| {
	grid = lines(text) |> List.map(Str.to_utf8)

	var $total = 0

	for i in 0..<grid.len() {
		for j in 0..<grid.get(i)?.len() {
			if grid.get(i)?.get(j)? == '#' {
				for i2 in 0..<grid.len() {
					for j2 in 0..<grid.get(i2)?.len() {
						res = check_square_2(grid, i.to_i64_wrap(), j.to_i64_wrap(), i2.to_i64_wrap(), j2.to_i64_wrap(), debug)
						if res ?? False {
							$total = $total + 1
						}
					}
				}
			}
		}
	}

	Ok($total / 4)
}

main! = |_args| {
	# echo!("sample part 1: ${part1(sample, True)?.to_str()}\n")
	echo!("sample part 2: ${part2(sample, True)?.to_str()}\n")
	# echo!("input  part 1: ${part1(input, False)?.to_str()}\n")
	echo!("input  part 2: ${part2(input, False)?.to_str()}\n")
	Ok({})
}
