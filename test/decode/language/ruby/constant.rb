# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/language/ruby"
require "decode/source"

describe Decode::Language::Ruby::Constant do
	let(:language) {Decode::Language::Ruby.new}
	let(:path) {File.expand_path(".fixtures/multiline_definitions.rb", __dir__)}
	let(:source) {Decode::Source.new(path, language)}
	let(:definition) {source.definitions.find{|definition| definition.is_a?(subject)}}
	
	with "a multi-line constant which is not an array or hash" do
		it "has a long form which is the short form" do
			expect(definition.name).to be == :SECONDS_PER_DAY
			expect(definition).to be(:multiline?)
			expect(definition.long_form).to be == "SECONDS_PER_DAY"
		end
	end
end
