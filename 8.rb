seed, start, length = File.open('8.input').readlines.map(&:chomp).map { |l| l.split(': ').last }
start = start.to_i - 1
length = length.to_i

def solve(seed, start, length)
  (start...(start + length)).map do |pos|
    until pos < seed.length
      step = (Math.sqrt(2 * (pos - seed.length) + 0.25) - 0.5).floor + 1

      size = (1 + step) * (step / 2) + seed.length
      size += (step + 1) / 2 if step.odd?

      pos = step + size - pos - 2
    end

    seed[pos]
  end.join
end

puts solve(seed, start, length)
puts solve(seed, start + 100_000_000_000_000, length)
