def button2func(button)
  button.delete!('[]')
  case button
  when /^\d$/
    proc { it < 1000 ? "#{it}#{button}".to_i : it }
  when /^\*\d$/
    proc {
      result = it * button[1].to_i
      result < 10_000 ? result : it
    }
  when %r{^/\d$}
    proc { it / button[1].to_i }
  when /^\d->\d$/
    proc { it.to_s.tr(button[0], button[3]).to_i }
  when 'oct'
    proc {
      result = it.to_s(8).to_i
      result < 10_000 ? result : it
    }
  when 'bksp'
    proc { it.to_s[0...-1].rjust(1, '0').to_i }
  else
    proc { 0 }
  end
end

buttons = File
          .open('5.input')
          .readlines
          .first
          .chomp
          .split
          .map { |button| button2func(button) }

currents = Set[0]
nexts = Set[]
3.times do
  currents.each { |current| buttons.each { |button| nexts << button.call(current) } }
  currents = nexts
  nexts = Set[]
end

p currents.sum

currents = Set[0]
nexts = Set[]
loop do
  currents.each { |current| buttons.each { |button| nexts << button.call(current) } }
  break if currents == nexts

  currents = nexts
  nexts = Set[]
end

p currents.sum
