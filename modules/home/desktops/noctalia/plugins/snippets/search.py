import json
import sys
import tomllib


def search(path, query):
    with open(path, "rb") as file:
        library = tomllib.load(file)

    terms = query.casefold().split()
    results = []
    for entry in library.get("Snippets", library.get("snippets", [])):
        fields = {key.lower(): value for key, value in entry.items()}
        command = fields.get("command", "")
        if not command.strip():
            continue

        description = fields.get("description", "").strip()
        tags = [f"#{tag.lstrip('#')}" for tag in fields.get("tag", [])]
        searchable = f"{command} {description} {' '.join(tags)}".casefold()
        if all(term in searchable for term in terms):
            results.append({"command": command, "description": description, "tags": tags})

    return results


if __name__ == "__main__":
    try:
        print(json.dumps(search(*sys.argv[1:])))
    except (OSError, ValueError):
        sys.exit("Could not read the snippet file")
