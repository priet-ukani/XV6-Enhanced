import matplotlib.pyplot as plt

# Initialize an empty list to store the data
data = []

# Read data from the file "priet2.txt"
with open("priet.txt", "r") as file:
    for line in file:
        values = line.strip().split()
        if len(values) == 3:
            try:
                a, b, c = map(int, values)
                # Filter data for processes with 'b' values from 9 to 13
                if 9 <= b <= 13:
                    data.append((a, b-3, c))
            except ValueError:
                # Ignore lines where 'a', 'b', or 'c' are not integers
                pass

# Separate data by the 'b' value
grouped_data = {}
for a, b, c in data:
    if b not in grouped_data:
        grouped_data[b] = []
    grouped_data[b].append((a, c))

# Plot the data for each 'b' value
for b, points in grouped_data.items():
    x, y = zip(*points)
    plt.plot(x, y, label=f'Process {b-1}')

# Customize the plot
plt.xlabel('a')
plt.ylabel('c')
plt.title('Graph of Processes (Processes 5 to 9)')
plt.legend()

# Display the plot
plt.show()
