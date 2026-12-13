# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/language/ruby"
require "decode/source"

describe Decode::Language::Ruby::Definition do
	let(:language) {Decode::Language::Ruby.new}
	let(:source) {Decode::Source.new(path, language)}
	let(:definitions) {source.definitions.to_a}
	
	def find(name)
		definitions.find{|definition| definition.name == name}
	end
	
	with "visibility" do
		let(:path) {File.expand_path(".fixtures/inline_visibility.rb", __dir__)}
		
		it "is public" do
			definition = find(:public_method_1)
			
			expect(definition).to be(:public?)
			expect(definition).not.to be(:protected?)
			expect(definition).not.to be(:private?)
		end
		
		it "is protected" do
			definition = find(:protected_method_2)
			
			expect(definition).not.to be(:public?)
			expect(definition).to be(:protected?)
			expect(definition).not.to be(:private?)
		end
		
		it "is private" do
			definition = find(:private_method_2)
			
			expect(definition).not.to be(:public?)
			expect(definition).not.to be(:protected?)
			expect(definition).to be(:private?)
		end
	end
	
	with "single and multi-line definitions" do
		let(:path) {File.expand_path(".fixtures/multiline_definitions.rb", __dir__)}
		
		it "has single line text" do
			definition = find(:area)
			
			expect(definition).not.to be(:multiline?)
			expect(definition.text).to be == "def area = size * size"
		end
		
		it "has multi-line text" do
			definition = find(:perimeter)
			
			expect(definition).to be(:multiline?)
			expect(definition.text).to be == "def perimeter\n\tsize * 4\nend"
		end
	end
	
	with "nested single and multi-line definitions" do
		let(:text) {"class Widget\n\tdef self.build = new\n\t\n\tdef perimeter\n\t\tsize * 4\n\tend\nend\n"}
		let(:definitions) {language.definitions_for(text).to_a}
		
		it "has single line text without indentation" do
			definition = find(:build)
			
			expect(definition).not.to be(:multiline?)
			expect(definition.text).to be == "def self.build = new"
		end
		
		it "has multi-line text without indentation" do
			definition = find(:perimeter)
			
			expect(definition).to be(:multiline?)
			expect(definition.text).to be == "def perimeter\n\tsize * 4\nend"
		end
	end
end
