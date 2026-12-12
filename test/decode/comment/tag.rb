# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

require "decode/comment/tag"

describe Decode::Comment::Tag do
	with ".build" do
		it "must be implemented by subclasses" do
			expect do
				subject.build("tag", nil)
			end.to raise_exception(NotImplementedError, message: be =~ /Subclasses must implement/)
		end
	end
end
