regions = File.open('10.input').read.chomp.split("\n\n").map { it.split "\n" }

def move(coord, d, region)
  y, x = coord
  case d
  when 'U'
    region[y - 1][x] == '#' ? coord : [y - 1, x]
  when 'L'
    region[y][x - 1] == '#' ? coord : [y, x - 1]
  when 'D'
    region[y + 1][x] == '#' ? coord : [y + 1, x]
  when 'R'
    region[y][x + 1] == '#' ? coord : [y, x + 1]
  end
end

def find_path(start, region, is_target)
  closed = { start => [] }
  queue = [start]

  loop do
    prev_coord = queue.shift
    break closed[prev_coord] if is_target.call(prev_coord)

    %w[U L D R].map { move(prev_coord, it, region) }.each do |coord|
      next if coord == prev_coord
      next if closed.key? coord

      closed[coord] = [*closed[prev_coord], coord]
      queue << coord
    end
  end
end

def find_robots(region)
  robots = []

  region.length.times do |y|
    region.first.length.times { |x| robots << [y, x] if region[y][x] == '@' }
  end

  robots
end

is_shelter = ->(region, coord) { region[coord.first][coord.last] == 'S' }.curry

separate_paths = regions.map { |region| find_robots(region).map { find_path(it, region, is_shelter.call(region)) } }

p separate_paths.map { it.map(&:length).sum }.inject(&:*)
