require 'fileutils'
require_relative 'build'
require_relative 'forward'
require_relative 'manifest'
require_relative 'name'
require_relative 'version'

module Book
  class Site
    def initialize(root:, output:, edition:)
      @root = root
      @output = output
      @edition = edition
    end

    def call
      FileUtils.mkdir_p(File.join(@output, 'guide'))
      FileUtils.cp(Dir[File.join(@root, 'app', '*.png')], @output)
      Version.all.each { |version| [manifest(version), forward(version)] }
      Version.all.map { |version| page(version) }
    end

    private

    def page(version)
      Build.new(
        root: @root, version: version, edition: @edition,
        output: File.join(@output, version.file)
      ).call
    end

    def manifest(version)
      json = Manifest.new(name, version).json
      File.write(File.join(@output, version.manifest), "#{json}\n")
    end

    def forward(version)
      html = Forward.new(name, version).html
      File.write(File.join(@output, 'guide', version.file), html)
    end

    def name
      title = File.join(@root, 'docs', 'title.md')
      Name.new(File.read(title, encoding: 'UTF-8'))
    end
  end
end
