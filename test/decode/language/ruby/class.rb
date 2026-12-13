# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/language/ruby"
require "decode/source"

describe Decode::Language::Ruby::Singleton do
	let(:language) {Decode::Language::Ruby.new}
	let(:path) {File.expand_path(".fixtures/singleton_class.rb", __dir__)}
	let(:source) {Decode::Source.new(path, language)}
	let(:definition) {source.definitions.find{|definition| definition.is_a?(subject)}}
	
	it "is a container" do
		expect(definition).to be(:container?)
	end
	
	it "is not nested" do
		expect(definition).not.to be(:nested?)
		expect(definition.nested_name).to be == "class"
	end
	
	it "is not relevant for documentation coverage" do
		expect(definition).not.to be(:coverage_relevant?)
	end
	
	it "has short and long forms" do
		expect(definition.short_form).to be == "class << self"
		expect(definition.long_form).to be == "class << self"
	end
end
