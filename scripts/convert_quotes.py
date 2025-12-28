#!/usr/bin/env python3
"""Convert quotes.jsonl to a Lua table file."""

import json

def escape_lua_string(s):
    """Escape special characters for Lua string literals."""
    return s.replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n')

def main():
    # Max characters for half a Kindle screen (roughly 10-12 lines at ~45 chars/line)
    MAX_QUOTE_LENGTH = 500

    quotes = []

    with open('quotes.jsonl', 'r', encoding='utf-8') as f:
        for line in f:
            line = line.strip()
            if line:
                try:
                    data = json.loads(line)
                    quote = data.get('quote', '').strip('"')
                    author = data.get('author', '').rstrip(',')
                    quotes.append((quote, author))
                except json.JSONDecodeError:
                    continue

    total_before = len(quotes)

    # Filter out quotes that are too long for half a Kindle screen
    quotes = [(quote, author) for quote, author in quotes if len(quote) <= MAX_QUOTE_LENGTH]

    filtered_count = total_before - len(quotes)

    with open('quotes.lua', 'w', encoding='utf-8') as f:
        f.write('-- Auto-generated from quotes.jsonl\n')
        f.write('return {\n')
        for quote, author in quotes:
            escaped_quote = escape_lua_string(quote)
            escaped_author = escape_lua_string(author)
            f.write(f'    {{ quote = "{escaped_quote}", author = "{escaped_author}" }},\n')
        f.write('}\n')

    print(f"Total quotes read: {total_before}")
    print(f"Filtered out (>{MAX_QUOTE_LENGTH} chars): {filtered_count}")
    print(f"Final table length: {len(quotes)} quotes written to quotes.lua")

if __name__ == '__main__':
    main()
