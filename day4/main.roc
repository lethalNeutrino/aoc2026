import "sample.txt" as sample : Str
import "input.txt" as input : Str

lines : Str -> List(Str)
lines = |text| text.trim().split_on("\n")

part1_compute : U64, Str -> Try(U64, [OutOfBounds])
part1_compute = |acc, s| {
  dbg s
	var $out = 0
	lst = s.to_utf8()
	for i in 1..<lst.len() {
		var $places = Dict.empty()
		var $valid = True
		for j in 0..<lst.len() {
			c = lst.get(j)?
			_ = if c != '?' {
				if !$places.contains(j % i) {
					$places = $places.insert(j % i, c)
          NotThere
				} else if $valid {
					$valid = ($places.get(j % i) ?? '?') == c
					There
				} else {
          NoGood
        }
			} else {
				Skip
			}
		}
    dbg $places
    dbg $valid
    if $valid {
      return Ok(acc + i)
    }
	}
	Ok(acc + lst.len())
}


part1_fold : U64, Str -> U64
part1_fold = |acc, s| {
      dbg part1_compute(acc, s) ?? acc
      part1_compute(acc, s) ?? acc
}

part1 : Str -> U64
part1 = |text| {
	txt = lines(text)
	txt.fold(0, part1_fold)
}

part2 : Str -> U64
part2 = |text| {
  [text.replace_each("\n", "")].fold(0, part1_fold)
}

expect part1(sample) == 0
expect part2(sample) == 0

main! = |_args| {
	echo!("sample part 1: ${part1(sample).to_str()}\n")
	echo!("sample part 2: ${part2(sample).to_str()}\n")
  echo!("input  part 1: ${part1(input).to_str()}\n")
  echo!("input  part 2: ${part2(input).to_str()}\n")
	Ok({})
}
