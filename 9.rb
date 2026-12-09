grid = File.open('9.input').readlines.map(&:chomp)
size = grid.length

get_up = lambda do |y, x|
  return 'B' if y.zero? || '#LJ-'.include?(grid[y - 1][x])
  return 'C' if 'F7|'.include?(grid[y - 1][x])

  '?'
end

get_left = lambda do |y, x|
  return 'B' if x.zero? || '#7J|'.include?(grid[y][x - 1])
  return 'C' if 'FL-'.include?(grid[y][x - 1])

  '?'
end

get_down = lambda do |y, x|
  return 'B' if y + 1 == size || '#7F-'.include?(grid[y + 1][x])
  return 'C' if 'LJ|'.include?(grid[y + 1][x])

  '?'
end

get_right = lambda do |y, x|
  return 'B' if x + 1 == size || '#FL|'.include?(grid[y][x + 1])
  return 'C' if '7J-'.include?(grid[y][x + 1])

  '?'
end

get_state = lambda do |y, x|
  [get_up, get_left, get_down, get_right].map { it.call(y, x) }
end

get_possibilities = lambda do |y, x|
  up, left, down, right = get_state.call(y, x)

  possibilities = []
  possibilities << '7' if ['B?'.include?(up), 'C?'.include?(left), 'C?'.include?(down), 'B?'.include?(right)].all?(true)
  possibilities << 'J' if ['C?'.include?(up), 'C?'.include?(left), 'B?'.include?(down), 'B?'.include?(right)].all?(true)
  possibilities << 'F' if ['B?'.include?(up), 'B?'.include?(left), 'C?'.include?(down), 'C?'.include?(right)].all?(true)
  possibilities << 'L' if ['C?'.include?(up), 'B?'.include?(left), 'B?'.include?(down), 'C?'.include?(right)].all?(true)
  possibilities << '|' if ['C?'.include?(up), 'B?'.include?(left), 'C?'.include?(down), 'B?'.include?(right)].all?(true)
  possibilities << '-' if ['B?'.include?(up), 'C?'.include?(left), 'B?'.include?(down), 'C?'.include?(right)].all?(true)

  possibilities
end

prev_damaged = grid.sum { |line| line.count('.') }
loop do
  size.times do |y|
    size.times do |x|
      next unless grid[y][x] == '.'

      possibilities = get_possibilities.call(y, x)

      next unless possibilities.length == 1

      grid[y][x] = possibilities[0]
    end
  end

  next_damaged = grid.sum { |line| line.count '.' }
  break if next_damaged == prev_damaged

  prev_damaged = next_damaged
end

costs = { '|' => 2, '-' => 3, 'F' => 5, '7' => 7, 'L' => 11, 'J' => 13 }
costs.default = 0

p(grid.each_with_index.sum { |line, y| line.chars.each_with_index.sum { |c, x| costs[c] * (1 + y + 1000 * x) } })

grid.each { puts it }

islands = []
coord_to_island = {}

grid.each_with_index do |line, y1|
  line.chars.each_with_index do |c, x1|
    next unless c == '.'

    coord = [y1, x1]
    next if coord_to_island.key? coord

    coords = Set[coord]
    queue = [coord]

    until queue.empty?
      y2, x2 = queue.shift

      [[y2 - 1, x2], [y2, x2 - 1], [y2 + 1, x2], [y2, x2 + 1]].each do |coord|
        y2, x2 = coord
        next if y2.negative? || y2 == size || x2.negative? || x2 == size
        next if coords.include? coord
        next unless grid[y2][x2] == '.'

        coords << coord
        queue << coord
      end
    end

    index = islands.length
    islands << [index, coords]

    coords.each { coord_to_island[it] = index }
  end
end

islands.each do |island|
  outs = []
  island[1].each do |y, x|
    [
      [[y - 1, x], 'F7|', 'U'],
      [[y, x - 1], 'FL-', 'L'],
      [[y + 1, x], 'LJ|', 'D'],
      [[y, x + 1], '7J-', 'R']
    ].each do |coord, ok, d|
      next if coord[0].negative? || coord[0] == size || coord[1].negative? || coord[1] == size
      next unless ok.include? grid[coord[0]][coord[1]]

      outs << [[y, x], d]
    end
  end

  connections = outs.map do |coord, d|
    y, x = coord

    loop do
      case d
      when 'U'
        d = 'L' if grid[y][x] == '7'
        d = 'R' if grid[y][x] == 'F'
      when 'L'
        d = 'U' if grid[y][x] == 'L'
        d = 'D' if grid[y][x] == 'F'
      when 'D'
        d = 'L' if grid[y][x] == 'J'
        d = 'R' if grid[y][x] == 'L'
      when 'R'
        d = 'U' if grid[y][x] == 'J'
        d = 'D' if grid[y][x] == '7'
      end

      case d
      when 'U'
        y -= 1
      when 'L'
        x -= 1
      when 'D'
        y += 1
      when 'R'
        x += 1
      end

      break if grid[y][x] == '.'
    end

    [[y, x], coord_to_island[[y, x]]]
  end

  island << connections
end

edges = []
temp1 = islands.map do |index, _, connections|
  [index, connections.map { it[1] }.reject { it == index }.tally]
end
temp1.each do |i, connections|
  connections.to_a.each do |j, count|
    count.times do
      connections[j] -= 1
      temp1[j][1][i] -= 1
      edges << [i, j].sort!
    end
  end
end
p edges = edges.tally

p count = edges.values.sum

return
vertex = 0
choices = []
until choices.length == count
  possibilities = edges.keys.select { it.include? vertex }.reject { edges[it].zero? }

  if possibilities.empty?
    while choices.last[2].empty?
      # puts "undo #{choices.last}"

      vertex, choice = choices.pop
      edges[choice] += 1
    end

    # puts "next #{choices.last}"

    edges[choices.last[1]] += 1
    choice = choices.last[2].shift
    choices.last[1] = choice

    vertex = choice.find { it != vertex }
    edges[choice] -= 1
    next
  end

  choice = possibilities.shift
  choices << [vertex, choice, possibilities]
  # puts "new #{choices.last}"

  vertex = choice.find { it != vertex }
  edges[choice] -= 1
end

p edges
