# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2020-2024, by Samuel Williams.

require "decode/index"
require "decode/source"
require "decode/language/ruby"
require "decode/syntax/rewriter"

describe Decode::Language::Ruby do
	let(:path) {File.expand_path(".fixtures/types.rb", __dir__)}
	let(:language) {subject.new}
	let(:source) {Decode::Source.new(path, language)}
	let(:index) {Decode::Index.new}
	let(:code) {source.code(index)}
	
	it "can extract some constants" do
		index.update([path])
		
		matches = code.extract
		expect(matches).not.to be(:empty?)
	end
	
	it "can rewrite code" do
		index.update([path])
		
		rewriter = Decode::Syntax::Rewriter.new(code.text)
		
		code.extract(rewriter)
		
		expect(rewriter.apply.join).to be(:include?, "[Tuple]([String], [Integer])")
	end
	
	with "calls on constant paths" do
		let(:path) {File.expand_path(".fixtures/references.rb", __dir__)}
		
		def extract(text)
			index.update([path])
			
			language.code_for(text, index).extract
		end
		
		def links(text)
			extract(text).map do |match|
				[text[match.range], match.definition.qualified_name]
			end
		end
		
		it "links a call on a nested constant" do
			expect(links("Outer::Inner.build")).to be == [["build", "Outer::Inner.build"]]
		end
		
		it "links a call on a top level constant" do
			expect(links("::Outer::Inner.build")).to be == [["build", "Outer::Inner.build"]]
		end
		
		it "ignores calls which can't be found in the index" do
			expect(extract("::Outer.missing")).to be == []
		end
	end
	
	with "constant paths" do
		let(:path) {File.expand_path(".fixtures/references.rb", __dir__)}
		
		def extract(text)
			index.update([path])
			
			language.code_for(text, index).extract
		end
		
		def links(text)
			extract(text).map do |match|
				[text[match.range], match.definition.qualified_name]
			end
		end
		
		it "links a nested constant" do
			expect(links("Outer::Inner")).to be == [["Outer::Inner", "Outer::Inner"]]
		end
		
		it "links a top level constant" do
			expect(links("::Outer::Inner")).to be == [["::Outer::Inner", "Outer::Inner"]]
		end
		
		it "links a constant path in the arguments of a call" do
			expect(links("process(Outer::Inner)")).to be == [["Outer::Inner", "Outer::Inner"]]
		end
		
		it "only links the call on a constant path once" do
			expect(links("Outer::Inner.build")).to be == [["build", "Outer::Inner.build"]]
		end
		
		it "ignores constant paths which can't be found in the index" do
			expect(extract("Outer::Missing")).to be == []
		end
		
		it "ignores constant paths with an unresolvable parent" do
			expect(extract("@x::Inner")).to be == []
		end
	end
	
	with "calls on receivers which can't be resolved to a reference" do
		def extract(text)
			index.update([path])
			
			language.code_for(text, index).extract
		end
		
		it "ignores calls on an instance variable" do
			expect(extract("@x.bar")).to be == []
		end
		
		it "ignores calls on a string literal" do
			expect(extract("\"x\".upcase")).to be == []
		end
		
		it "ignores calls on an integer literal" do
			expect(extract("1.times")).to be == []
		end
		
		it "ignores nested calls on an unresolvable receiver" do
			expect(extract("@x.foo.bar")).to be == []
		end
		
		it "ignores constant paths with an unresolvable parent" do
			expect(extract("@x::String.new")).to be == []
		end
		
		it "still extracts constants from the arguments" do
			matches = extract("@x.bar(String, Integer)")
			
			expect(matches.map{|match| match.definition.name}).to be == [:String, :Integer]
		end
	end
end
