import "sample.txt" as sample : Str
import "input.txt" as input : Str

lines : Str -> List(Str)
lines = |text| text.trim().split_on("\n")

add_val : Try(I64, [Missing]) -> Try(I64, [Missing])
add_val = |value_tag|
	match value_tag {
		Err(Missing) => Ok(1)
		Ok(count) => Ok(count + 1)
	}

by_freq : List(Str) -> Dict(I64, I64)
by_freq = |lst| {
	map : Dict(I64, I64)
	map = Dict.empty()
	lst.map(I64.from_str)
		|> List.map(|i| i.ok_or(0))
		|> List.fold(
			map,
			|acc, i| {
				acc.update(i, add_val)
			},
		)
}

part1 : Str -> Try(I64, [BadNumStr])
part1 = |text| {
	Ok(
		lines(text)
			|> by_freq
			|> Dict.to_list
			|> List.sort_by(|i| i.1)
			|> List.take_last(3)
			|> List.map( |(n, _)| n)
      |> List.fold(1, |acc, i| i * acc)
	)
}

part2 : Str -> Try(I64, [BadNumStr])
part2 = |text| {
	Ok(
		lines(text)
			|> by_freq
			|> Dict.to_list
			|> List.sort_by(|i| i.1)
			|> List.take_first(3)
			|> List.map( |(n, _)| n)
      |> List.fold(1, |acc, i| i * acc)
	)
}

main! = |_args| {
	echo!("sample part 1: ${part1(sample)?.to_str()}\n")
	echo!("sample part 2: ${part2(sample)?.to_str()}\n")
	echo!("input  part 1: ${part1(input)?.to_str()}\n")
	echo!("input  part 2: ${part2(input)?.to_str()}\n")
	Ok({})
}
