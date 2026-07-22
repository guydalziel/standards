# Number Expression

Adapted from the USU Engineering Writing Center's number-expression rules for software engineering
documentation. The one significant adaptation is the identifiers exception below; software prose refers to
port numbers, exit codes, and version numbers constantly, and those are never spelled out regardless of
magnitude.

## The Base Rule

Spell out zero through nine. Use numerals for 10 and above.

- "The role has three tasks."
- "The playbook has 12 tasks."

When a number below 10 appears alongside a number 10 or above in the same list or range, make them
consistent: use numerals for both. Never start a sentence with a numeral; spell it out or restructure the
sentence.

- Wrong: "25 engineers reviewed the change."
- Right: "Twenty-five engineers reviewed the change," or "The change had 25 reviewers."

Hyphenate spelled-out compound numbers: twenty-one, forty-nine, ninety-nine.

## Identifiers Are Always Numerals

A port number, exit code, HTTP status code, IP protocol number, or version number is always a numeral,
regardless of the zero-through-nine rule above. These are labels, not counted quantities.

- "The service listens on port 8." not "port eight."
- "The command returns exit code 1 on failure."
- "Firewalld resolves protocol 4, not 94, to `ipv4`."

## Measured Quantities

A measured quantity (a size, a duration, a distance, a temperature, money) is a numeral even below 10,
because it's a measurement, not a count of discrete things.

- "A 4 GB image", not "a four GB image."
- "The task waits 5 seconds before retrying."

## Units

- Abbreviate the unit after a numeral, with a space between them: `5 GB`, `300 ms`, not `5GB` or `300ms` (an
  exception for identifiers that are conventionally written without a space, such as most CLI flags and
  environment variable values, which follow the tool's own convention instead).
- Write the unit symbol in the singular: `10 GB`, never `10 GBs`.
- Spell out a unit in non-numeric, general prose: "measured in seconds," not "measured in s."
- For a value below 1.0, keep the leading zero: `0.5`, never `.5`.

## Percentages, Times, and Money

Numerals always, regardless of magnitude: `3%`, `45.2%`, `9:30 a.m.`, `$1.1 million`.

## Fractions

Spell out and hyphenate a simple, isolated fraction: "a two-thirds majority." Use numerals for anything
precise or compound: `18/25`, `0.5`.
