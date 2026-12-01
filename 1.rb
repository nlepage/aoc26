lines = File.open('1.input').readlines.map(&:chomp).map(&:to_i)

p lines.tally.max_by(3, &:last).map(&:first).inject(&:*)

p lines.tally.min_by(3, &:last).map(&:first).inject(&:*)
