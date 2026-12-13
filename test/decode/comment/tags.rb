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
		
		it "only adds nodes as children" do
			expect(documentation.children).to have_attributes(size: be == 1)
			expect(documentation.children.first).to be_a(Decode::Comment::Text)
			expect(documentation.children.first.line).to be == "The text after."
		end
		
		with "no nested lines" do
			let(:comments) {["@parameter item", "The text after."]}
			
			it "only adds nodes as children" do
				expect(documentation.children.map(&:class)).to be == [Decode::Comment::Text]
				expect(documentation.text).to be == ["The text after."]
			end
		end
		
		with "multiple nested lines" do
			let(:comments) {["@parameter item", "\tThe item.", "\tMore about the item.", "\t\tEven more.", "The text after."]}
			
			it "ignores all nested lines" do
				expect(documentation.children.map(&:class)).to be == [Decode::Comment::Text]
				expect(documentation.text).to be == ["The text after."]
			end
		end
		
		with "nested inside another tag" do
			let(:comments) {["@yields {|item| ...}", "\t@parameter item", "\t\tThe item.", "\t@parameter other [String] The other.", "The text after."]}
			
			it "ignores the nested tag and keeps its siblings" do
				yields = documentation.children.first
				expect(yields).to be_a(Decode::Comment::Yields)
				expect(yields.children.map(&:class)).to be == [Decode::Comment::Parameter]
				expect(yields.children.first.name).to be == "other"
				expect(documentation.text).to be == ["The text after."]
			end
		end
	end
end
