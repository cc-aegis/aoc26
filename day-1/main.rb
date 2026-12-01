def main
    path = File.join(__dir__, "data.txt")

    occurrences = Hash.new 0
    File.readlines(path, chomp: true).map {|s| s.to_i}.each {|line| occurrences[line] += 1}

    puts occurrences.max_by(3) {|_, v| v}.map(&:first).reduce(1) {|x, y| x * y}
    puts occurrences.min_by(3) {|_, v| v}.map(&:first).reduce(1) {|x, y| x * y}
end

if __FILE__ == $0
    main
end
