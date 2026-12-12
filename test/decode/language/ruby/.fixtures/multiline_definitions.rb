# frozen_string_literal: true

# Released under the MIT License.
# Copyright, 2026, by Samuel Williams.

# The size and color of the shape.
attr_accessor(
	:size,
	:color
)

# The number of seconds in a day.
SECONDS_PER_DAY = 60 *
	60 *
	24

# Configure the shape.
configure do
	setup
end

# Register a handler.
register handler do
	handle
end

# A single line method.
def area = size * size

# A multi-line method.
def perimeter
	size * 4
end
