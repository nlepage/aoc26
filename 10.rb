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

broadcast_paths = regions.each_with_index.map do |region, region_index|
  robots = []

  region.length.times do |y|
    region.first.length.times { |x| robots << [y, x] if region[y][x] == '@' }
  end

  paths = separate_paths[region_index]

  closed = { [robots] => [] }
  queue = [robots]

  loop do
    prev_coords = queue.shift
    break closed[prev_coords] if prev_coords.all? { |y, x| region[y][x] == 'S' }

    %w[U L D R].map { |d| prev_coords.map { move(it, d, region) } }.each do |coords|
      next if coords == prev_coords
      next if closed.key? coords

      closed[coords] = [*closed[prev_coords], coords]
      queue << coords
    end
  end
end

p broadcast_paths.map(&:length).inject(&:*)
