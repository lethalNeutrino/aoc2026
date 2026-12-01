import "sample.txt" as sample : Str
import "input.txt" as input : Str

lines : Str -> List(Str)
lines = |text| text.trim().split_on("\n")

part1 : Str -> I64
part1 = |text| {
    _ = lines(text)
    0
}

part2 : Str -> I64
part2 = |text| {
    _ = lines(text)
    0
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
