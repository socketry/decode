# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2020-2024, by Samuel Williams.

require "decode/languages"

describe Decode::Languages do
	let(:languages) {subject.all}
	
	with ".reference" do
		with "with language specific reference" do
			let(:reference) {languages.parse_reference("ruby Foo::Bar")}
			
			it "can generate language specific references" do
				expect(reference).to be_a Decode::Language::Ruby::Reference
				
				expect(reference.identifier).to be == "Foo::Bar"
				expect(reference.language.name).to be == "ruby"
			end
		end
		
		with "with generic reference" do
			let(:reference) {languages.parse_reference("generic Foo::Bar")}
			
			it "can generate language specific references" do
				expect(reference).to be_a Decode::Language::Reference
				
				expect(reference.identifier).to be == "Foo::Bar"
				expect(reference.language.name).to be == "generic"
			end
		end
		
		with "with default language" do
			let(:reference) {languages.parse_reference("Foo::Bar", default_language: Decode::Language::Ruby.new)}
			
			it "can generate language specific references" do
				expect(reference).to be_a Decode::Language::Ruby::Reference
				
				expect(reference.identifier).to be == "Foo::Bar"
				expect(reference.language.name).to be == "ruby"
			end
		end
		
		with "without a language name" do
			let(:default_language) {Decode::Language::Ruby.new}
			let(:reference) {languages.parse_reference(" Foo::Bar", default_language: default_language)}
			
			it "uses the default language" do
				expect(reference).to be_a Decode::Language::Ruby::Reference
				
				expect(reference.identifier).to be == "Foo::Bar"
				expect(reference.language).to be_equal(default_language)
			end
		end
		
		with "without a default language" do
			it "returns nil for a bare identifier" do
				expect(languages.parse_reference("Foo::Bar")).to be_nil
			end
			
			it "returns nil when no language name is given" do
				expect(languages.parse_reference(" Foo::Bar")).to be_nil
			end
		end
		
		with "with an unknown language when frozen" do
			it "uses the default language" do
				languages.freeze
				default_language = Decode::Language::Ruby.new
				
				reference = languages.parse_reference("c foo", default_language: default_language)
				
				expect(reference.identifier).to be == "foo"
				expect(reference.language).to be_equal(default_language)
			end
		end
	end
	
	with "#source_for" do
		it "returns a source for supported extensions" do
			source = languages.source_for("example.rb")
			
			expect(source).to be_a(Decode::Source)
			expect(source.language.name).to be == "ruby"
		end
		
		it "returns nil for unsupported extensions" do
			expect(languages.source_for("example.c")).to be_nil
		end
	end
	
	with "#freeze" do
		it "freezes the languages context" do
			expect(languages.freeze).to be_equal(languages)
			
			expect(languages).to be(:frozen?)
			expect(languages.named).to be(:frozen?)
			expect(languages.extensions).to be(:frozen?)
		end
		
		it "is idempotent" do
			languages.freeze
			
			expect(languages.freeze).to be_equal(languages)
			expect(languages).to be(:frozen?)
		end
		
		it "prevents adding languages" do
			languages.freeze
			
			expect do
				languages.add(Decode::Language::Generic.new("c"))
			end.to raise_exception(FrozenError)
		end
	end
	
	with "#fetch" do
		it "creates a generic language for unknown names" do
			language = languages.fetch("c")
			
			expect(language).to be_a(Decode::Language::Generic)
			expect(language.name).to be == "c"
			expect(languages.fetch("c")).to be_equal(language)
		end
		
		it "returns nil for unknown names when frozen" do
			languages.freeze
			
			expect(languages.fetch("c")).to be_nil
			expect(languages.reference_for("c", "foo")).to be_nil
		end
		
		it "returns known languages when frozen" do
			languages.freeze
			
			expect(languages.fetch("ruby")).to be_a(Decode::Language::Ruby::Generic)
		end
	end
end
