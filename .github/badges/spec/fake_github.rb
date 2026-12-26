class FakeGithub
  attr_reader :patched

  def initialize(routes, results = {})
    @routes = routes
    @results = results
  end

  def get(path)
    @routes.fetch(path)
  end

  def list(path, key, _query = {})
    get(path).fetch(key)
  end

  def patch(path, data)
    @patched = [path, data]
  end

  def result(id, _file)
    @results[id]
  end
end
