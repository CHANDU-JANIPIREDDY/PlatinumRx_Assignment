# Q1: Minutes to human readable format
def convert_minutes(n):
    hours = n // 60
    minutes = n % 60
    return f"{hours} hrs {minutes} minutes"

# Q2: Remove duplicate characters using loop
def remove_duplicates(s):
    result = ""
    for ch in s:
        if ch not in result:
            result += ch
    return result

# Testing
print(convert_minutes(130))   # Output: 2 hrs 10 minutes
print(convert_minutes(110))   # Output: 1 hr 50 minutes

print(remove_duplicates("programming"))  # Output: progamin