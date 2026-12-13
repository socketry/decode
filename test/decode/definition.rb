# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/definition"
require "decode/language/generic"

describe Decode::Definition do
	let(:language) {Decode::Language::Generic.new("generic")}
	let(:parent) {subject.new(:Outer, language: language)}
	let(:definition) {subject.new([:Inner, :value], parent: parent)}
	
	it "has a name and paths" do
		expect(definition.name).to be == :value
		expect(definition.path).to be == [:Inner, :value]
		expect(definition.full_path).to be == [:Outer, :Inner, :value]
		expect(definition.lexical_path).to be == [:Outer, :Inner, :value]
	end
	
	it "has a qualified name" do
		expect(definition.nested_name).to be == "Inner::value"
		expect(definition.qualified_name).to be == "Outer::Inner::value"
		expect(definition.inspect).to be == "#<Decode::Definition Outer::Inner::value>"
		expect(definition.to_s).to be == definition.inspect
	end
	
	it "inherits the language from the parent" do
		expect(definition.language).to be_equal(language)
	end
	
	it "can match a prefix" do
		expect(definition.start_with?("Inner")).to be == true
		expect(definition.start_with?("Outer")).to be == false
	end
	
	it "is public and relevant for coverage" do
		expect(definition).to be(:public?)
		expect(definition).to be(:coverage_relevant?)
		expect(definition.visibility).to be == :public
	end
	
	it "has no forms" do
		expect(definition.short_form).to be_nil
		expect(definition.long_form).to be_nil
		expect(definition.qualified_form).to be_nil
		expect(definition.text).to be_nil
	end
	
	it "is a single line, non-container, non-alias definition" do
		expect(definition).not.to be(:multiline?)
		expect(definition).not.to be(:container?)
		expect(definition).not.to be(:nested?)
		expect(definition).not.to be(:alias?)
	end
	
	it "has no location" do
		expect(definition.location).to be_nil
	end
	
	it "can't be converted" do
		expect do
			definition.convert(:method)
		end.to raise_exception(ArgumentError, message: be =~ /Unable to convert .* into method!/)
	end
	
	with "without comments" do
		it "is not documented" do
			expect(definition).not.to be(:documented?)
			expect(definition.documentation).to be_nil
		end
	end
	
	with "with comments" do
		let(:definition) {subject.new(:value, parent: parent, comments: ["The value."])}
		
		it "is documented" do
			expect(definition).to be(:documented?)
			expect(definition.documentation).to be_a(Decode::Documentation)
		end
	end
end
