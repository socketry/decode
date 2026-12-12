# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/language/generic"
require "decode/source"

describe Decode::Language::Generic do
	let(:language) {subject.new("generic")}
	let(:source) {Decode::Source.new(__FILE__, language)}
	
	it "has a name" do
		expect(language.name).to be == "generic"
		expect(language.names).to be == ["generic"]
	end
	
	it "has default extensions and tags" do
		expect(language.extensions).to be == []
		expect(language.tags).to be_equal(subject::TAGS)
	end
	
	it "can generate references" do
		reference = language.reference_for("Foo::Bar")
		
		expect(reference).to be_a(Decode::Language::Reference)
		expect(reference.identifier).to be == "Foo::Bar"
		expect(reference.language).to be_equal(language)
	end
	
	it "has no parser" do
		expect(language.parser).to be_nil
	end
	
	it "can't extract definitions or segments" do
		expect(language.definitions_for(source)).to be_nil
		expect(language.segments_for(source)).to be_nil
	end
	
	it "can't generate code" do
		expect do
			language.code_for("foo", nil)
		end.to raise_exception(NotImplementedError, message: be =~ /Code generation is not implemented/)
	end
end
