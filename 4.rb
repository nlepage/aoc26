barcodes = File.open('4.input').readlines.map(&:chomp)

def solve(barcode)
  (1..barcode.length).find do |length|
    barcode
      .chars
      .each_slice(length)
      .map { |chunk| chunk.join.ljust(length, '?').chars }
      .transpose
      .all? { |tchunk| tchunk.join.delete('?').squeeze.length <= 1 }
  end
end

p barcodes.map { |barcode| solve barcode }.sum
p solve barcodes.join
