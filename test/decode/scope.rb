# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/index"
require "decode/scope"

describe Decode::Scope do
	let(:path) {File.expand_path(".fixtures/index/nested/scoped.rb", __dir__)}
	let(:index) {Decode::Index.for(path)}
	let(:scope) {index.definitions["Scoped::Namespace"]}
	
	it "is defined by a @scope comment" do
		expect(scope).to be_a(Decode::Scope)
		expect(scope.parent).to be_a(Decode::Scope)
		expect(scope.parent.qualified_name).to be == "Scoped"
	end
	
	it "uses the name as the short form" do
		expect(scope.short_form).to be == "Namespace"
		expect(scope.long_form).to be == "Namespace"
		expect(scope.qualified_form).to be == "Namespace"
	end
	
	it "is a container" do
		expect(scope).to be(:container?)
		expect(scope).to be(:nested?)
	end
	
	it "contains the scoped definitions" do
		helper = index.definitions["Scoped::Namespace#helper"]
		
		expect(helper.parent).to be_equal(scope)
	end
end
