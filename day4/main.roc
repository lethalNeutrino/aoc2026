import "sample.txt" as sample : Str
import "input.txt" as input : Str

lines : Str -> List(Str)
lines = |text| text.trim().split_on("\n")

valid_period : List(U8), U64 -> Bool
valid_period = |lst, i| {
	for w in 0..<U64.min(i, lst.len() - i) {
		var $j = w
		var $b = '?'
		while $j < lst.len() {
			c = lst.get($j) ?? '?'
			if $b == '?' {
				$b = c
			} else if c != '?' and $b != c {
				return False
			}
			$j = $j + i
		}
	}
	True
}

min_period : Str -> U64
min_period = |s| {
	lst = s.to_utf8()
	for p in 1..<lst.len() {
		if valid_period(lst, p) {
			return p
		}
	}
	lst.len()
}

part1 : Str -> U64
part1 = |text| {
	lines(text).map(min_period).sum()
}

part2 : Str -> U64
part2 = |text| {
	min_period(text.replace_each("\n", ""))
}

main! = |_args| {
	echo!("sample part 1: ${part1(sample).to_str()}\n")
	echo!("sample part 2: ${part2(sample).to_str()}\n")
	echo!("input  part 1: ${part1(input).to_str()}\n")
	echo!("input  part 2: ${part2(input).to_str()}\n")
	Ok({})
}
