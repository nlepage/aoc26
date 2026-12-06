connections = {}

File
  .open('6.input')
  .readlines
  .map(&:chomp)
  .map { |line| line.split '-' }
  .flat_map { |l1, ls| ls.split(',').map { |l2| [l1, l2] } }
  .each do |l1, l2|
    connections[l1] = [] unless connections.key? l1
    connections[l1] << l2
    connections[l2] = [] unless connections.key? l2
    connections[l2] << l1
  end

corners = connections.select { |_, v| v.length == 2 }.keys
size = Math.sqrt(connections.length).to_i
distance = size - 1

def select_by_distance(from, distance, connections)
  seen = Set[]
  currents = [from]
  distance.times do
    nexts = currents.flat_map { |light| connections[light] }.reject { |light| seen.include? light }.uniq
    nexts.each { |light| seen << light }
    currents = nexts
  end
  currents
end

puts select_by_distance(corners[0], distance, connections)
  .intersection(select_by_distance(corners[1], distance, connections)).first

grid = Array.new(size) { [] }

grid[0][0] = corners[0]

seen = Set[corners[0]]

current = connections[corners[0]][0]
(1...size).each do |y|
  grid[y][0] = current
  seen << current
  current = connections[current].reject { |light| seen.include? light }.find { |light| connections[light].length <= 3 }
end

current = connections[corners[0]][1]
(1...size).each do |x|
  grid[0][x] = current
  seen << current
  current = connections[current].reject { |light| seen.include? light }.find { |light| connections[light].length <= 3 }
end

(1...size).each do |y|
  (1...size).each do |x|
    grid[y][x] = connections[grid[y - 1][x]].intersection(connections[grid[y][x - 1]]).reject { |light| seen.include? light }.first
    seen << grid[y][x]
  end
end

# horizontal flip
grid.each(&:reverse!)

coords = (0...size).flat_map { |y| (0...size).map { |x| [y, x] } }

y1, x1 = coords.find { |y, x| grid[y][x] == '1' }

dy = 47 - y1
dx = 30 - x1

ry, rx = coords.find { |y, x| grid[y][x] == '2026' }

puts "#{ry + dy},#{rx + dx}"
