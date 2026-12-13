# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/language/ruby"
require "decode/source"

describe Decode::Language::Ruby::Attribute do
	let(:language) {Decode::Language::Ruby.new}
	let(:path) {File.expand_path(".fixtures/multiline_definitions.rb", __dir__)}
	let(:source) {Decode::Source.new(path, language)}
	let(:definition) {source.definitions.find{|definition| definition.is_a?(subject)}}
	
	with "a multi-line attribute" do
		it "has a long form which is the same as the short form" do
			expect(definition.name).to be == :size
			expect(definition).to be(:multiline?)
			expect(definition.short_form).to be == "attr_accessor(\n\t:size,\n\t:color\n)"
			expect(definition.long_form).to be == definition.short_form
		end
	end
end
