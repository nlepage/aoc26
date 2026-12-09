grid = File.open('9.input').readlines.map(&:chomp)
size = grid.length

up = lambda do |y, x|
  return 'B' if y.zero? || '#LJ-'.include?(grid[y - 1][x])
  return 'C' if 'F7|'.include?(grid[y - 1][x])

  '?'
end

left = lambda do |y, x|
  return 'B' if x.zero? || '#7J|'.include?(grid[y][x - 1])
  return 'C' if 'FL-'.include?(grid[y][x - 1])

  '?'
end

down = lambda do |y, x|
  return 'B' if y + 1 == size || '#7F-'.include?(grid[y + 1][x])
  return 'C' if 'LJ|'.include?(grid[y + 1][x])

  '?'
end

right = lambda do |y, x|
  return 'B' if x + 1 == size || '#FL|'.include?(grid[y][x + 1])
  return 'C' if '7J-'.include?(grid[y][x + 1])

  '?'
end

def repair(state)
  up, left, down, right = state

  possible = []
  possible << '7' if ['B?'.include?(up), 'C?'.include?(left), 'C?'.include?(down), 'B?'.include?(right)].all?(true)
  possible << 'J' if ['C?'.include?(up), 'C?'.include?(left), 'B?'.include?(down), 'B?'.include?(right)].all?(true)
  possible << 'F' if ['B?'.include?(up), 'B?'.include?(left), 'C?'.include?(down), 'C?'.include?(right)].all?(true)
  possible << 'L' if ['C?'.include?(up), 'B?'.include?(left), 'B?'.include?(down), 'C?'.include?(right)].all?(true)
  possible << '|' if ['C?'.include?(up), 'B?'.include?(left), 'C?'.include?(down), 'B?'.include?(right)].all?(true)
  possible << '-' if ['B?'.include?(up), 'C?'.include?(left), 'B?'.include?(down), 'C?'.include?(right)].all?(true)

  possible.length == 1 ? possible[0] : '.'
end

prev_damaged = grid.sum { |line| line.count('.') }
loop do
  size.times do |y|
    size.times do |x|
      next unless grid[y][x] == '.'

      state = [up, left, down, right].map { it.call(y, x) }

      next unless state.count('?') < 3

      grid[y][x] = repair(state)
    end
  end

  next_damaged = grid.sum { |line| line.count('.') }
  break if next_damaged == prev_damaged

  prev_damaged = next_damaged
end

costs = { '|' => 2, '-' => 3, 'F' => 5, '7' => 7, 'L' => 11, 'J' => 13 }
costs.default = 0

p(grid.each_with_index.sum { |line, y| line.chars.each_with_index.sum { |c, x| costs[c] * (1 + y + 1000 * x) } })
