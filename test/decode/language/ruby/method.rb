# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/language/ruby"
require "decode/source"

describe Decode::Language::Ruby::Method do
	let(:language) {Decode::Language::Ruby.new}
	let(:source) {Decode::Source.new(path, language)}
	let(:methods) {source.definitions.select{|definition| definition.is_a?(subject)}}
	
	with "top level instance methods" do
		let(:path) {File.expand_path(".fixtures/instance_methods.rb", __dir__)}
		
		it "has a qualified form" do
			expect(methods.first.qualified_form).to be == "#without_arguments"
		end
	end
	
	with "nested class methods" do
		let(:path) {File.expand_path(".fixtures/references.rb", __dir__)}
		
		it "has a qualified form" do
			expect(methods.first.qualified_form).to be == "Outer::Inner.build"
		end
	end
end
