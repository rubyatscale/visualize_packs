# typed: false

require "bundler/inline"
require "json"

gemfile do
  source "https://rubygems.org"
  gem "parse_packwerk"
  gem "pry"
end

d3_json = nil
Dir.chdir(ENV.fetch("RELATIVE_PATH_TO_REPOSITORY", nil)) do
  d3_json = {
    "nodes" => ParsePackwerk.all.reject { |package| package.name === "." }.map do |package|
      readme_link = package.directory.join("README.md")
      readme = readme_link.exist? ? readme_link : nil
      {
        "id" => package.name,
        "group" => package.dependencies.length,
        "metadata" => {
          "README" => "https://github.com/#{ENV.fetch('GITHUB_REPO_SLUG', nil)}/blob/main/#{readme}",
        },
      }
    end,
    "links" => ParsePackwerk.all.reject { |package| package.name === "." }.flat_map do |package|
      package.dependencies.reject { |d| d == "." }.map do |dependency|
        {
          "source" => package.name,
          "target" => dependency,
          "value" => 1,
        }
      end
    end,
  }
end

Pathname("src/utilities/packwerk_graph.json").write(d3_json.to_json)
