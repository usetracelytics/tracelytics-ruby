Gem::Specification.new do |spec|
  spec.name          = "tracelytics-ruby"
  spec.version       = "1.0.0"
  spec.authors       = ["Tracelytics Engineering Team"]
  spec.email         = ["engineering@tracelytics.io"]
  spec.summary       = "Official Tracelytics AI Observability SDK for Ruby and Rails"
  spec.description   = "Official Tracelytics exception tracking and AI RCA SDK for Ruby on Rails and Rack applications."
  spec.homepage      = "https://tracelytics.io"
  spec.license       = "MIT"
  spec.files         = Dir["lib/**/*"]
  spec.require_paths = ["lib"]

  spec.add_dependency "net-http"
  spec.add_dependency "json"
end
