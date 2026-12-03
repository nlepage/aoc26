program = File.open('2.input').readlines.first.chomp

pattern = 'roygbv'.chars

distances = pattern.each_with_index.map do |c, i|
  [c, pattern.rotate(i + 1).each_with_index.map { |c, i| [c, i + 1] }.to_h]
end.to_h
result1 = "r#{program}".chars.each_cons(2).sum { |a, b| distances[a][b] }

p result1

remaining = program.chars.tally
best_nexts = pattern.each_with_index.map do |c, i|
  [c, pattern.rotate(i + 1).reverse.each_with_index.map { |c, i| [c, pattern.length - i] }]
end.to_h

result2 = 0
current = 'r'

while remaining.values.sum != 0
  current, distance = best_nexts[current].find { |c, _| remaining.fetch(c, 0) != 0 }
  remaining[current] = remaining[current] - 1
  result2 += distance
end

p result2
