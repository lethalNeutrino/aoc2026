import "sample.txt" as sample : Str
import "input.txt" as input : Str

lines : Str -> List(Str)
lines = |text| text.trim().split_on("\n")

color_to_num = |color| {
	match color {
		Red => 1
		Orange => 2
		Yellow => 3
		Green => 4
		Blue => 5
		Violet => 6
		None => 0
	}
}

color_to_num2 = |color| {
	match color {
		Red => 10
		Orange => 2
		Yellow => 3
		Green => 4
		Blue => 5
		Violet => 6
		None => 0
	}
}

distance_between = |color1, color2| {
	if color1 == None or color2 == None {
		return 0
	}
	num1 = color_to_num(color1)
	num2 = color_to_num(color2)

	match num1 < num2 {
		True => num2 - num1
		False => num2 + 6 - num1
	}
}

parse_color = |c| {
	match c {
		'r' => Red
		'o' => Orange
		'y' => Yellow
		'g' => Green
		'b' => Blue
		'v' => Violet
		_ => None
	}
}

part1 : Str, Bool -> I64
part1 = |text, debug| {
	program = "r".concat(text)
	var $total = 0
	var $prev = None
	for c in program.iter_utf8() {
		if $prev == None {
			$prev = parse_color(c)
		} else {
			cur = parse_color(c)
			$total = $total + distance_between($prev, cur)
			$prev = cur
		}
		if debug {
			dbg $prev
			dbg $total
		}
	}
	$total
}

color_cmp = |a, b| {
	cola = parse_color(a) |> color_to_num2
	colb = parse_color(b) |> color_to_num2

	if cola == colb {
		Same
	} else if cola < colb {
		After
	} else {
		Before
	}
}

part2 : Str -> I64
part2 = |text| {
	new_txt = text |> Str.to_utf8 |> List.sort_with(color_cmp) |> Str.from_utf8 |> Try.ok_or("kms")
	dbg new_txt
	part1(new_txt, False)
}

main! = |_args| {
	echo!("sample part 1: ${part1(sample, True).to_str()}\n")
	echo!("sample part 2: ${part2(sample).to_str()}\n")
	echo!("input  part 1: ${part1(input, False).to_str()}\n")
	echo!("input  part 2: ${part2(input).to_str()}\n")
	Ok({})
}
