# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

# A class demonstrating every kind of method parameter.
class Parameters
	# Process the given values.
	# @parameter first [String] The first value.
	# @parameter second [Integer] The second value.
	# @parameter rest [Symbol] The remaining values.
	# @option :mode [Symbol] The processing mode.
	# @option :verbose [bool] Whether to log progress.
	# @parameter options [String] Any other options.
	# @yields {|item| ...} Each processed item.
	# 	@parameter item [String] The processed item.
	# @returns [Array(String)] The processed items.
	def process(first, second = 1, *rest, mode:, verbose: false, **options, &block)
	end
	
	# Accept anything, anonymously.
	def anything(*, **)
	end
	
	# Accept a value, but no keywords.
	def strict(value, **nil)
	end
	
	# Takes no arguments, despite the documentation.
	# @parameter value [String] A parameter which does not exist.
	def nothing
	end
end
