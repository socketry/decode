# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/source"
require "decode/language/ruby"

describe Decode::Comment::Pragma do
	let(:language) {Decode::Language::Ruby.new}
	let(:path) {File.expand_path(".fixtures/pragmas.rb", __dir__)}
	let(:source) {Decode::Source.new(path, language)}
	let(:segments) {source.segments.to_a}
	
	with "pragma without text" do
		let(:pragma) {segments[0].documentation.children.first}
		
		it "has no text" do
			expect(pragma).to be_a(Decode::Comment::Pragma)
			expect(pragma).to have_attributes(
				directive: be == "public",
				text: be == nil,
			)
		end
	end
	
	with "pragma with text" do
		let(:pragma) {segments[2].documentation.children.first}
		
		it "has the text" do
			expect(pragma).to be_a(Decode::Comment::Pragma)
			expect(pragma).to have_attributes(
				directive: be == "deprecated",
				text: be == ["Use `public_method` instead."],
			)
		end
	end
end
