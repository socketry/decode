# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/language/generic"
require "decode/definition"

describe Decode::Language::Reference do
	let(:language) {Decode::Language::Generic.new("generic")}
	let(:identifier) {"Foo::Bar"}
	let(:reference) {subject.new(identifier, language)}
	
	it "has an identifier and language" do
		expect(reference.identifier).to be == "Foo::Bar"
		expect(reference.language).to be_equal(language)
	end
	
	it "can generate a string representation" do
		expect(reference.to_s).to be(:start_with?, "{")
		expect(reference.to_s).to be(:end_with?, " Foo::Bar}")
	end
	
	it "can generate a debug representation" do
		expect(reference.inspect).to be == "#<Decode::Language::Reference {Foo::Bar}>"
	end
	
	it "can split identifiers" do
		expect(reference.split("::Foo.bar")).to be == [["::", "Foo"], [".", "bar"]]
	end
	
	it "has a lexical path" do
		expect(reference.lexical_path).to be == [[nil, "Foo"], ["::", "Bar"]]
		expect(reference.path).to be == [:Foo, :Bar]
	end
	
	it "is relative" do
		expect(reference).to be(:relative?)
		expect(reference).not.to be(:absolute?)
	end
	
	with "an absolute identifier" do
		let(:identifier) {"::Foo::Bar"}
		
		it "is absolute" do
			expect(reference).to be(:absolute?)
			expect(reference).not.to be(:relative?)
			expect(reference.path).to be == [:Foo, :Bar]
		end
	end
	
	with "an explicit lexical path" do
		let(:reference) {subject.new("Foo::Bar", language, [["::", "Foo"]])}
		
		it "uses the given lexical path" do
			expect(reference.lexical_path).to be == [["::", "Foo"]]
			expect(reference.path).to be == [:Foo]
		end
	end
	
	with "#best" do
		let(:identifier) {"Bar"}
		let(:other_language) {Decode::Language::Generic.new("other")}
		let(:other) {Decode::Definition.new(:Bar, language: other_language)}
		let(:bar) {Decode::Definition.new(:Bar, language: language)}
		
		it "prefers definitions in the same language" do
			expect(reference.best([other, bar])).to be_equal(bar)
		end
		
		it "falls back to the first definition" do
			expect(reference.best([other])).to be_equal(other)
		end
		
		it "returns nil without definitions" do
			expect(reference.best([])).to be_nil
		end
	end
end
