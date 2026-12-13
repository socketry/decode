# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/syntax/match"
require "decode/syntax/rewriter"

describe Decode::Syntax::Match do
	let(:match) {subject.new(4...7)}
	
	it "has an offset and size" do
		expect(match.range).to be == (4...7)
		expect(match.offset).to be == 4
		expect(match.size).to be == 3
	end
	
	it "can be ordered by offset" do
		expect(match <=> subject.new(0...2)).to be == 1
		expect(match <=> subject.new(4...5)).to be == 0
		expect(match <=> subject.new(8...9)).to be == -1
	end
	
	it "appends the matched text verbatim" do
		rewriter = Decode::Syntax::Rewriter.new("foo bar baz")
		output = []
		
		expect(match.apply(output, rewriter)).to be == 3
		expect(output).to be == ["bar"]
	end
end
