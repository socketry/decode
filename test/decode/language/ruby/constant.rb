# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/language/ruby"
require "decode/source"

describe Decode::Language::Ruby::Constant do
	let(:language) {Decode::Language::Ruby.new}
	let(:path) {File.expand_path(".fixtures/multiline_definitions.rb", __dir__)}
	let(:source) {Decode::Source.new(path, language)}
	let(:definition) {source.definitions.find{|definition| definition.is_a?(subject)}}
	
	with "a multi-line constant which is not an array or hash" do
		it "has a long form which is the short form" do
			expect(definition.name).to be == :SECONDS_PER_DAY
			expect(definition).to be(:multiline?)
			expect(definition.long_form).to be == "SECONDS_PER_DAY"
		end
	end
	
	with "a top level constant" do
		let(:constant) {language.definitions_for("SECONDS_PER_DAY = 86400").first}
		
		it "has a nested name" do
			expect(constant.nested_name).to be == "::SECONDS_PER_DAY"
		end
		
		it "has a qualified name" do
			expect(constant.qualified_name).to be == "SECONDS_PER_DAY"
			expect(constant.inspect).to be == "#<Decode::Language::Ruby::Constant SECONDS_PER_DAY>"
		end
	end
	
	with "constants nested in a class" do
		let(:text) {"module Outer\n\tclass Widget\n\t\tLIMIT = 10\n\t\tSECONDS_PER_DAY = 86400\n\tend\nend\n"}
		let(:constants) {language.definitions_for(text).select{|definition| definition.is_a?(subject)}}
		
		it "has a nested name" do
			expect(constants.map(&:nested_name)).to be == ["::LIMIT", "::SECONDS_PER_DAY"]
		end
		
		it "has a unique qualified name" do
			expect(constants.map(&:qualified_name)).to be == ["Outer::Widget::LIMIT", "Outer::Widget::SECONDS_PER_DAY"]
			expect(constants.last.to_s).to be == "#<Decode::Language::Ruby::Constant Outer::Widget::SECONDS_PER_DAY>"
		end
	end
end
