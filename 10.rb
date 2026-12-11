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
  robots = find_robots(region)
  paths = separate_paths[region_index]
  is_shelter_in_region = is_shelter.call(region)
  is_in_path = ->(index, coord) { paths[index].include? coord }.curry

  closed = { [robots] => [] }
  queue = [[robots]]

  loop do
    prev_coords = queue.shift.first
    break closed[prev_coords] if prev_coords.all?(is_shelter_in_region)

    %w[U L D R].map { |d| prev_coords.map { move(it, d, region) } }.each do |coords|
      next if coords == prev_coords
      next if closed.key?(coords) # && closed[coords].length <= closed[prev_coords].length + 1

      path = [*closed[prev_coords], coords]
      closed[coords] = path

      heuristic = coords.each_with_index.map do |robot, index|
        path_to_path = find_path(robot, region, is_in_path.call(index))
        next paths[index].length - paths[index].find_index(robot) if path_to_path.empty?

        path_to_path.length + paths[index].length - paths[index].find_index(path_to_path.last)
      end.sum
      # heuristic = heuristic * 7 / 10
      heuristic += path.length # cost

      queue_index = queue.bsearch_index { |_, other_heuristic| other_heuristic > heuristic }
      queue_index ||= queue.length

      queue.insert(queue_index, [coords, heuristic])
    end
  end
end

p broadcast_paths.map(&:length) # .inject(&:*)
