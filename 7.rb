ats = []
froms = []
betweens = []

def normalize(from)
  a, b, d = from
  dx, dy = d
  if dx.positive? || dx.zero? && dy.positive?
    [a, b, [dx, dy]]
  else
    [b, a, [-dx, -dy]]
  end
end

File.open('7.input').readlines.map(&:chomp).each do |text|
  a, rest = text.split ' is '

  case rest
  when /^at /
    ats << [a, rest[3..].split(',').map(&:to_i)]
  when / from /
    delta, b = rest.split ' from '
    froms << normalize([a, b, delta.split(',').map(&:to_i)])
  when /^between /
    b, c = rest[8..].split ' and '
    betweens << [a, b, c]
  end
end

froms
  .group_by(&:last)
  .select { |_, v| v.length > 1 }
  .transform_values! { |v| v.map { |from| from[0..1] }.combination(2).select { |f1, f2| f1.intersection(f2).empty? } }
  .reject { |_, v| v.empty? }
  .each do |d, combs|
    combs.each do |from1, from2|
      between1 = betweens.find { |between| between.include?(from1[0]) && between.include?(from2[0]) }
      between2 = betweens.find { |between| between.include?(from1[1]) && between.include?(from2[1]) }
      froms << [between1[0], between2[0], d]
    end
  end

coords = ats.to_h

until coords.include?('SHOVEL') && coords.include?('X')
  froms.delete_if do |a, b, d|
    if coords.include? b
      ox, oy = coords[b]
      coords[a] = [ox + d.first, oy + d.last]
      next true
    end

    if coords.include? a
      ox, oy = coords[a]
      coords[b] = [ox - d.first, oy - d.last]
      next true
    end
    next false
  end

  betweens.delete_if do |between|
    a, b, c = between

    if coords.include?(b) && coords.include?(c)
      bx, by = coords[b]
      cx, cy = coords[c]
      coords[a] = [(bx + cx) / 2, (by + cy) / 2]
      next true
    end

    if coords.include?(a) && coords.include?(b)
      ax, ay = coords[a]
      bx, by = coords[b]
      coords[c] = [ax * 2 - bx, ay * 2 - by]
      next true
    end

    if coords.include?(a) && coords.include?(c)
      ax, ay = coords[a]
      cx, cy = coords[c]
      coords[b] = [ax * 2 - cx, ay * 2 - cy]
      next true
    end

    betweens.select { |other| between.intersection(other).length == 2 }.each do |other|
      x, y = (between + other) - (between & other)
      if coords.include?(x) && !coords.include?(y)
        coords[y] = coords[x]
      elsif coords.include?(y) && !coords.include?(x)
        coords[x] = coords[y]
      end
    end
    next false
  end
end

puts "SHOVEL is at #{coords['SHOVEL'].join ','}"
puts "X is at #{coords['X'].join ','}"
