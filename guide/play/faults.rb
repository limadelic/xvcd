module Play
  module Faults
    CORE = "# Core rules\n\n- a: b\n".freeze

    FILES = {
      'lines 208 > 200' => CORE + ("\n" * 205),
      'Core rules bullets 8 > 7' => "# Core rules\n\n#{"- a: b\n" * 8}",
      'Core rules chars 279 > 255' => "# Core rules\n\n- #{'x' * 279}\n",
      'Git link a.md is not there' => "#{CORE}\n# Git\n\n- see [it](a.md)\n"
    }.freeze
  end
end
