# frozen_string_literal: true

# The two player colours. Instances are immutable singletons.
class Colour
  private_class_method :new

  WHITE = new.freeze
  BLACK = new.freeze
end
