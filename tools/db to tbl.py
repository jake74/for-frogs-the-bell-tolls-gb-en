import re

print("Paste your db lines below. Press Enter twice when done:")

# Read multiple lines until an empty line is entered
lines = []
while True:
    line = input()
    if line.strip() == "":
        break
    lines.append(line)

# Join all lines into one string
user_input = " ".join(lines)

# Extract hex values like 0x6 from the input
hex_values = re.findall(r'0x[0-9A-Fa-f]+', user_input)

# Convert hex strings to integers
raw_data = [int(hv, 16) for hv in hex_values]

# Format as "index=value" with hex index
formatted_output = [f"{i:02X}={value}" for i, value in enumerate(raw_data)]

# Print the result
print("\nFormatted Output:")
for entry in formatted_output:
    print(entry)
