# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2020-2025, by Samuel Williams.

require_relative "../reference"

module Decode
	module Language
		module Ruby
			# An Ruby-specific reference which can be resolved to zero or more definitions.
			class Reference < Language::Reference
				# Create a reference from a constant node.
				# @parameter node [Prism::Node] The constant node.
				# @parameter language [Language::Generic] The language instance.
				# @returns [Reference?] A new reference instance, or nil if the node can not be resolved to a reference (e.g. a method call on a literal or instance variable).
				def self.from_const(node, language)
					if lexical_path = append_const(node)
						return self.new(node.location.slice, language, lexical_path)
					end
				end
				
				# Append a constant node to the path.
				# @parameter node [Prism::Node] The constant node.
				# @parameter path [Array] The path to append to.
				# @returns [Array?] The path with constant information appended, or nil if the node can not be resolved.
				def self.append_const(node, path = [])
					case node.type
					when :constant_read_node
						path << [nil, node.name.to_s]
					when :constant_path_node
						if node.parent
							return nil unless append_const(node.parent, path)
							path << ["::", node.name.to_s]
						else
							path << [nil, node.name.to_s]
						end
					when :call_node
						# For call nodes like Tuple(...), treat them as constant references
						if node.receiver.nil?
							path << [nil, node.name.to_s]
						else
							return nil unless append_const(node.receiver, path)
							path << [".", node.name.to_s]
						end
					else
						# Other receivers (e.g. literals, instance variables, `self`) can't be resolved to a reference:
						return nil
					end
					
					return path
				end
				
				# Split a Ruby identifier into prefix and name components.
				# @parameter text [String] The text to split.
				# @returns [Array] Array of prefix and name pairs.
				def split(text)
					text.scan(/(::|\.|#|:)?([^:.#]+)/)
				end
			end
		end
	end
end
