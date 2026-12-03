grid = File.open('3.input').readlines.map(&:chomp).map(&:chars).map { |l| l.map { |c| c == '#' } }

size = grid.length

p((0...(size - 1)).sum do |y|
  (0...(size - 1)).sum do |x|
    next 0 unless grid[y][x]

    (1...(size - [y, x].max)).count { |d| grid[y][x + d] && grid[y + d][x] && grid[y + d][x + d] }
  end
end)

p((0...(size - 1)).sum do |y1|
  (0...(size - 1)).sum do |x1|
    next 0 unless grid[y1][x1]

    ((y1)...size).sum do |y2|
      next 0 if (x1 - y2 + y1).negative?

      ((x1 + 1)...size).count do |x2|
        grid[y2][x2] &&
        grid[y1 + x2 - x1] &&
        grid[y1 + x2 - x1][x1 - y2 + y1] &&
        grid[y2 + x2 - x1] &&
        grid[y2 + x2 - x1][x2 - y2 + y1]
      end
    end
  end
end)
