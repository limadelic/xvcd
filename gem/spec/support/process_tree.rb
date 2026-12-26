module ProcessTree
  module_function

  def tree(pid, kids = children)
    kids.fetch(pid, []).flat_map { [_1, *tree(_1, kids)] }
  end

  def children
    `ps -axo pid=,ppid=`.split("\n").map { _1.split.map(&:to_i) }
      .group_by(&:last).transform_values { |rows| rows.map(&:first) }
  end

  def alive?(pid)
    state = `ps -o stat= -p #{pid}`.strip
    !state.empty? && !state.start_with?('Z')
  end

  def kill(pid)
    Process.kill('KILL', pid)
  rescue Errno::ESRCH
    nil
  end
end
