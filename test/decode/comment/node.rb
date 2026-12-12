# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/documentation"
require "decode/language/ruby"

describe Decode::Comment::Node do
	let(:language) {Decode::Language::Ruby.new}
	let(:documentation) {Decode::Documentation.new(comments, language)}
	
	let(:comments) do
		[
			"Count the items.",
			"@parameter items [Array] The items to count.",
			"@yields {|item| ...} Each item, if a block is given.",
			"\t@parameter item [String] The current item.",
			"@returns [Integer] The number of items.",
		]
	end
	
	with "#children?" do
		it "is true when there are tag nodes" do
			expect(documentation.children?).to be == true
		end
		
		it "is false when there are only text nodes" do
			documentation = Decode::Documentation.new(["Just some text.", "More text."], language)
			
			expect(documentation.children).to have_attributes(size: be == 2)
			expect(documentation.children?).to be == false
		end
		
		it "is false when there are no children" do
			expect(subject.new(nil).children?).to be == false
		end
	end
	
	with "#each" do
		it "yields only tag nodes" do
			directives = []
			
			documentation.each do |node|
				directives << node.directive
			end
			
			expect(directives).to be == ["parameter", "yields", "returns"]
		end
		
		it "returns self when given a block" do
			expect(documentation.each{}).to be_equal(documentation)
		end
		
		it "returns an enumerator without a block" do
			enumerator = documentation.each
			
			expect(enumerator).to be_a(Enumerator)
			expect(enumerator.map(&:class)).to be == [
				Decode::Comment::Parameter,
				Decode::Comment::Yields,
				Decode::Comment::Returns,
			]
		end
		
		it "yields nothing when there are no children" do
			expect(subject.new(nil).each.to_a).to be == []
		end
	end
	
	with "#traverse" do
		it "yields the node and a descend proc" do
			documentation.traverse do |node, descend|
				expect(node).to be_equal(documentation)
				expect(descend).to be_a(Proc)
			end
		end
		
		it "can recursively traverse nested tags" do
			lines = []
			depth = 0
			
			documentation.traverse do |node, descend|
				node.each do |child|
					lines << ("\t" * depth) + "#{child.directive}: #{child.text.join}"
					
					if child.children?
						depth += 1
						descend.call(child)
						depth -= 1
					end
				end
			end
			
			expect(lines).to be == [
				"parameter: The items to count.",
				"yields: Each item, if a block is given.",
				"\tparameter: The current item.",
				"returns: The number of items.",
			]
		end
	end
end
