## Advent of Code helper: scaffold a day and fetch its input + sample.
## Run from the repo root: `roc scripts/aoc.roc <new|fetch|input|sample> <day>`
app [main!] {
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
	http: "https://github.com/roc-lang/http/releases/download/1.0.0/6ZUwqYhCS8PU9Mo6MF7oV82ET2o7KYb57CLKDq4cq4sS.tar.zst",
}

import pf.Env
import pf.Http
import pf.OsStr
import pf.Path
import pf.Stderr
import pf.Stdout
import http.Request
import http.Response

base_url = "https://adventofcode.com/2026/day"
user_agent = "github.com/lethalNeutrino/aoc2026 scripts/aoc.roc"

usage =
	\\usage: roc scripts/aoc.roc <new|fetch|input|sample> <day>
	\\  new     scaffold dayN/ from template/ and fetch input + sample
	\\  fetch   fetch input + sample into dayN/
	\\  input   fetch only input.txt
	\\  sample  fetch only sample.txt (first <pre><code> block on the puzzle page)

## Drop everything between `<` and `>`.
strip_tags : Str -> Str
strip_tags = |html|
	match html.split_first("<") {
		Ok({ before, after }) =>
			match after.split_first(">") {
				Ok({ after: rest, .. }) => before.concat(strip_tags(rest))
				Err(_) => before
			}
		Err(_) => html
	}

decode_html : Str -> Str
decode_html = |html|
	strip_tags(html)
		.replace_each("&lt;", "<")
		.replace_each("&gt;", ">")
		.replace_each("&quot;", "\"")
		.replace_each("&#39;", "'")
		.replace_each("&amp;", "&")

first_code_block : Str -> Try(Str, [NoCodeBlock])
first_code_block = |html| {
	{ after, .. } = html.split_first("<pre><code>") ? |_| NoCodeBlock
	{ before, .. } = after.split_first("</code></pre>") ? |_| NoCodeBlock
	Ok(before)
}

expect first_code_block("<p>hi</p><pre><code>1 &lt; <em>2</em>\n</code></pre>").map_ok(decode_html) == Ok("1 < 2\n")
expect first_code_block("nothing here") == Err(NoCodeBlock)

session! : () => Try(Str, _)
session! = || {
	match Env.var_str!("AOC_SESSION") {
		Ok(s) if !s.trim().is_empty() => Ok(s.trim())
		_ => {
			contents = Path.read_utf8!(".aoc-session") ? |_| NoSession
			Ok(contents.trim())
		}
	}
}

get! : Str => Try(Str, _)
get! = |url| {
	cookie = session!()?
	request =
		Request.from_method(GET)
			.with_uri(url)
			.add_header("Cookie", "session=${cookie}")
			.add_header("User-Agent", user_agent)
	response = Http.send!(request, {})?
	status = Response.status(response)
	if status != 200 {
		return Err(HttpStatus(status, url))
	}
	Str.from_utf8(Response.body(response)).map_err(|_| BadUtf8(url))
}

day_dir : U64 -> Path
day_dir = |day| "day${day.to_str()}"

write! : U64, Str, Str => Try({}, _)
write! = |day, name, content| {
	path = Path.join(day_dir(day), name)
	Path.write_utf8!(path, content)?
	Stdout.line!("wrote ${Path.display(path)} (${content.count_utf8_bytes().to_str()} bytes)")
}

fetch_input! : U64 => Try({}, _)
fetch_input! = |day| write!(day, "input.txt", get!("${base_url}/${day.to_str()}/input")?)

fetch_sample! : U64 => Try({}, _)
fetch_sample! = |day| {
	html = get!("${base_url}/${day.to_str()}")?
	block = first_code_block(html) ? |_| NoCodeBlock(day)
	write!(day, "sample.txt", decode_html(block))
}

scaffold! : U64 => Try({}, _)
scaffold! = |day| {
	main_roc = Path.join(day_dir(day), "main.roc")
	if Path.exists!(main_roc)? {
		Stdout.line!("${Path.display(main_roc)} already exists, leaving it alone")
	} else {
		Path.copy!("template/main.roc", main_roc)?
		Stdout.line!("created ${Path.display(main_roc)}")
	}
}

run! : Str, U64 => Try({}, _)
run! = |cmd, day| {
	Path.create_all!(day_dir(day))?
	match cmd {
		"new" => {
			scaffold!(day)?
			fetch_input!(day)?
			fetch_sample!(day)
		}
		"fetch" => {
			fetch_input!(day)?
			fetch_sample!(day)
		}
		"input" => fetch_input!(day)
		"sample" => fetch_sample!(day)
		_ => Err(Usage)
	}
}

parse_args : List(OsStr) -> Try((Str, U64), [Usage])
parse_args = |args|
	match args.map(OsStr.to_str_try) {
		[Ok("--"), Ok(cmd), Ok(day_str)] | [Ok(cmd), Ok(day_str)] => {
			day = U64.from_str(day_str) ? |_| Usage
			if day >= 1 and day <= 25 Ok((cmd, day)) else Err(Usage)
		}
		_ => Err(Usage)
	}

main! : List(OsStr) => Try({}, _)
main! = |args| {
	result = match parse_args(args) {
		Ok((cmd, day)) => run!(cmd, day)
		Err(e) => Err(e)
	}
	match result {
		Ok({}) => Ok({})
		Err(Usage) => {
			_ = Stderr.line!(usage)
			Err(Exit(1))
		}
		Err(NoSession) => {
			_ = Stderr.line!("no session cookie: set AOC_SESSION or put it in .aoc-session")
			Err(Exit(1))
		}
		Err(e) => {
			_ = Stderr.line!("error: ${Str.inspect(e)}")
			Err(Exit(1))
		}
	}
}
