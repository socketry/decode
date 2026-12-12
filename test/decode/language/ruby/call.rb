# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/language/ruby"
require "decode/source"

describe Decode::Language::Ruby::Call do
	let(:language) {Decode::Language::Ruby.new}
	let(:path) {File.expand_path(".fixtures/multiline_definitions.rb", __dir__)}
	let(:source) {Decode::Source.new(path, language)}
	let(:calls) {source.definitions.select{|definition| definition.is_a?(subject)}}
	
	with "a multi-line call without arguments" do
		let(:definition) {calls.find{|call| call.name == :configure}}
		
		it "has a long form which is the method name" do
			expect(definition).to be(:multiline?)
			expect(definition.long_form).to be == "configure"
		end
		
		it "has a qualified form" do
			expect(definition.qualified_form).to be == "configure"
		end
	end
	
	with "a multi-line call whose first argument is a call" do
		let(:definition) {calls.find{|call| call.name == :handler}}
		
		it "is named after the argument" do
			expect(definition).to be(:container?)
			expect(definition.short_form).to be == "handler"
		end
		
		it "has a long form which includes the arguments" do
			expect(definition.long_form).to be == "register(handler)"
		end
	end
end
