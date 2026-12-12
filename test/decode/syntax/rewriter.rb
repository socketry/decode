# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/syntax/rewriter"
require "decode/syntax/link"
require "decode/definition"

describe Decode::Syntax::Rewriter do
	let(:text) {"foo bar baz"}
	let(:rewriter) {subject.new(text)}
	let(:definition) {Decode::Definition.new(:Bar)}
	
	it "returns the text unchanged without matches" do
		expect(rewriter.apply.join).to be == text
	end
	
	it "can add matches" do
		match = Decode::Syntax::Match.new(0...3)
		
		expect(rewriter << match).to be_equal(rewriter)
		expect(rewriter.matches).to be == [match]
	end
	
	it "returns an empty string for ranges outside the text" do
		expect(rewriter.text_for(20...30)).to be == ""
	end
	
	it "can rewrite links" do
		rewriter << Decode::Syntax::Link.new(4...7, definition)
		
		expect(rewriter.apply).to be == ["foo ", "[bar]", " baz"]
	end
	
	it "applies matches in order of their offset" do
		rewriter << Decode::Syntax::Link.new(8...11, definition)
		rewriter << Decode::Syntax::Match.new(0...3)
		
		expect(rewriter.apply).to be == ["foo", " bar ", "[baz]"]
	end
	
	it "skips matches which overlap a previous match" do
		rewriter << Decode::Syntax::Link.new(0...7, definition)
		rewriter << Decode::Syntax::Link.new(4...7, definition)
		
		expect(rewriter.apply.join).to be == "[foo bar] baz"
	end
	
	it "can append to an existing output" do
		output = ["> "]
		
		expect(rewriter.apply(output)).to be_equal(output)
		expect(output.join).to be == "> foo bar baz"
	end
end
