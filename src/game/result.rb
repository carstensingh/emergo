# frozen_string_literal: true

# The four states a match can be in: not started, in progress, won or abandoned.

class Result
  # Each state is one frozen object, and nothing else can create a Result.
  private_class_method :new
  NOT_STARTED = new.freeze
  IN_PROGRESS = new.freeze
  WON = new.freeze
  ABANDONED = new.freeze

end
