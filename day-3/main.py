def main():
    map = load_map()
    print(count_squares(map))
    print(count_squares_with_rotation(map))

type Map = list[list[bool]]

def load_map() -> Map:
    with open("data.txt") as file:
        return [[spot == "#" for spot in line.strip()] for line in file if not line.isspace()]

def count_squares(map: Map) -> int:
    return sum(
        map[y][x]
            and map[y][x + sq_size]
            and map[y + sq_size][x]
            and map[y + sq_size][x + sq_size]
        for sq_size in range(1, len(map))
        for x in range(len(map) - sq_size)
        for y in range(len(map) - sq_size)
    )

def count_squares_with_rotation(map: Map) -> int:
    return sum(
        map[y][x + offset]
            and map[y + offset][x + sq_size]
            and map[y + sq_size - offset][x]
            and map[y + sq_size][x + sq_size - offset]
        for sq_size in range(1, len(map))
        for x in range(len(map) - sq_size)
        for y in range(len(map) - sq_size)
        for offset in range(sq_size)
    )

if __name__ == "__main__":
    main()
