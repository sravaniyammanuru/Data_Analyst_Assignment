"""
01_Time_Converter.py

Given a number of minutes, print a human readable form like:
 - 130 -> "2 hrs 10 minutes"
 - 110 -> "1 hr 50 minutes"
"""


def minutes_to_human_readable(total_minutes: int) -> str:
    if total_minutes < 0:
        raise ValueError("Minutes must be non-negative")

    hours = total_minutes // 60
    minutes = total_minutes % 60

    parts = []

    if hours > 0:
        hour_label = "hr" if hours == 1 else "hrs"
        parts.append(f"{hours} {hour_label}")

    if minutes > 0 or hours == 0:
        minute_label = "minute" if minutes == 1 else "minutes"
        parts.append(f"{minutes} {minute_label}")

    return " ".join(parts)


if __name__ == "__main__":
    # Simple CLI usage
    try:
        user_input = input("Enter total minutes (integer): ").strip()
        total_minutes = int(user_input)
        print(minutes_to_human_readable(total_minutes))
    except ValueError as e:
        print(f"Invalid input: {e}")


