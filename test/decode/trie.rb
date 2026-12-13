# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/trie"

describe Decode::Trie do
	let(:trie) {subject.new}
	
	def before
		super
		
		trie.insert([:A], "a")
		trie.insert([:A, :B], "b1")
		trie.insert([:A, :B], "b2")
		trie.insert([:A, :C, :D], "d")
	end
	
	with "#lookup" do
		it "can lookup nodes" do
			expect(trie.lookup([:A, :B]).values).to be == ["b1", "b2"]
			expect(trie.lookup([]).values).to be_nil
		end
		
		it "returns nil for missing paths" do
			expect(trie.lookup([:A, :X])).to be_nil
		end
	end
	
	with "#each" do
		it "enumerates all paths and values" do
			entries = []
			
			trie.each do |path, values|
				entries << [path, values]
			end
			
			expect(entries).to be == [
				[[], nil],
				[[:A], ["a"]],
				[[:A, :B], ["b1", "b2"]],
				[[:A, :C], nil],
				[[:A, :C, :D], ["d"]],
			]
		end
		
		it "enumerates paths under the given path" do
			entries = []
			
			trie.each([:A, :C]) do |path, values|
				entries << [path, values]
			end
			
			expect(entries).to be == [
				[[:A, :C], nil],
				[[:A, :C, :D], ["d"]],
			]
		end
		
		it "enumerates nothing for missing paths" do
			entries = []
			
			trie.each([:X]) do |path, values|
				entries << [path, values]
			end
			
			expect(entries).to be(:empty?)
		end
	end
	
	with "#traverse" do
		it "only descends when requested" do
			paths = []
			
			trie.traverse([:A]) do |path, node, descend|
				paths << path
				
				descend.call unless path.last == :C
			end
			
			expect(paths).to be == [[:A], [:A, :B], [:A, :C]]
		end
		
		it "traverses nothing for missing paths" do
			paths = []
			
			trie.traverse([:X]) do |path, node, descend|
				paths << path
			end
			
			expect(paths).to be(:empty?)
		end
	end
	
	with Decode::Trie::Node do
		it "can generate a string representation" do
			node = trie.lookup([:A])
			
			expect(node.inspect).to be == "#<Decode::Trie::Node 2 children>"
			expect(node.to_s).to be == node.inspect
		end
	end
end
