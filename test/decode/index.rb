# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2020-2024, by Samuel Williams.

require "decode/index"
require "build/files/glob"

describe Decode::Index do
	let(:index) {subject.new}
	let(:languages) {index.languages}
	let(:path) {File.expand_path("../../lib", __dir__)}
	let(:paths) {Dir.glob(File.join(path, "**/*.rb"))}
	
	let(:fixtures) {File.expand_path(".fixtures/index", __dir__)}
	
	it "can extract declarations" do
		index.update(paths)
		
		expect(index.definitions).to be(:include?, "Decode::Documentation")
		expect(index.definitions).to be(:include?, "Decode::Documentation#initialize")
	end
	
	it "can generate a string representation" do
		index.update([File.join(fixtures, "implicit.rb")])
		
		expect(index.inspect).to be == "#<Decode::Index 2 definition(s)>"
		expect(index.to_s).to be == index.inspect
	end
	
	with ".for" do
		it "can index a single file" do
			path = File.join(fixtures, "implicit.rb")
			index = subject.for(path)
			
			expect(index.sources.keys).to be == [path]
		end
		
		it "can index a directory recursively" do
			index = subject.for(fixtures)
			
			expect(index.sources.keys).to be == [
				File.join(fixtures, "implicit.rb"),
				File.join(fixtures, "nested/scoped.rb"),
			]
			
			expect(index.definitions).to be(:include?, "Outer::Inner#value")
			expect(index.definitions).to be(:include?, "Scoped::Namespace#helper")
		end
		
		it "can index a glob pattern" do
			index = subject.for(File.join(fixtures, "*.rb"))
			
			expect(index.sources.keys).to be == [File.join(fixtures, "implicit.rb")]
		end
		
		it "ignores paths which do not exist" do
			index = subject.for(File.join(fixtures, "missing.rb"))
			
			expect(index.sources).to be(:empty?)
		end
	end
	
	with "#lookup" do
		it "can lookup relative references" do
			index.update(paths)
			
			initialize_reference = languages.reference_for("ruby", "Decode::Documentation#initialize")
			initialize_definition = index.lookup(initialize_reference)
			expect(initialize_definition).not.to be_nil
			
			source_reference = languages.reference_for("ruby", "Source")
			source_definition = index.lookup(source_reference, relative_to: initialize_definition)
			expect(source_definition.qualified_name).to be == "Decode::Source"
		end
		
		with "implicitly defined namespaces" do
			let(:index) {subject.for(File.join(fixtures, "implicit.rb"))}
			
			it "can lookup definitions within the namespace" do
				reference = languages.reference_for("ruby", "Outer::Inner")
				
				expect(index.lookup(reference).qualified_name).to be == "Outer::Inner"
			end
			
			it "returns nil for a namespace without definitions" do
				reference = languages.reference_for("ruby", "Outer")
				
				expect(index.lookup(reference)).to be_nil
			end
			
			it "returns nil for a missing definition within an existing namespace" do
				reference = languages.reference_for("ruby", "Outer::Missing")
				
				expect(index.lookup(reference)).to be_nil
			end
			
			it "returns nil for a missing top level definition" do
				reference = languages.reference_for("ruby", "Missing")
				
				expect(index.lookup(reference)).to be_nil
			end
		end
	end
end
