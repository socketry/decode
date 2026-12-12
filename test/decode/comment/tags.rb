# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2021-2026, by Samuel Williams.

require "decode/source"
require "decode/language/ruby"

describe Decode::Comment::Tags do
	let(:language) {Decode::Language::Ruby.new}
	let(:source) {Decode::Source.new(path, language)}
	let(:segments) {source.segments.to_a}
	
	with "pragmas" do
		let(:path) {File.expand_path(".fixtures/pragmas.rb", __dir__)}
		let(:public_method) {segments[0]}
		let(:private_method) {segments[1]}
		
		it "should have public directive" do
			pragma = public_method.documentation.children.first
			expect(pragma.directive).to be == "public"
		end
		
		it "should have private directive" do
			pragma = private_method.documentation.children.first
			expect(pragma.directive).to be == "private"
		end
	end
	
	with "tag that does not match its pattern" do
		# A parameter without a type does not match `Parameter::PATTERN`:
		let(:comments) {["@parameter item", "\tThe item.", "The text after."]}
		let(:documentation) {Decode::Documentation.new(comments, language)}
		
		it "ignores the tag and its nested line" do
			expect(documentation.filter(Decode::Comment::Parameter).to_a).to be == []
			expect(documentation.children?).to be == false
			expect(documentation.text).to be == ["The text after."]
		end
	end
end
