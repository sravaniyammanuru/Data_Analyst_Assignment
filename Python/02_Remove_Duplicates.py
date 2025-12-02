"""
02_Remove_Duplicates.py

Given an input string, remove all duplicate characters and
print the unique string, preserving the order of first occurrence.
Must use a loop.

Example:
  input:  "mississippi"
  output: "misp"
"""


def remove_duplicates(s: str) -> str:
    seen = ""
    result = ""

    for ch in s:
        if ch not in seen:
            seen += ch
            result += ch

    return result


if __name__ == "__main__":
    user_input = input("Enter a string: ")
    print(remove_duplicates(user_input))


