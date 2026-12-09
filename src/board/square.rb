# frozen_string_literal: true

# One playable board location. A square can hold at most one Stack.
class Square
  def initialize(column, row)
    column = column.to_s.downcase
    unless column.match?(/\A[a-i]\z/) && row.is_a?(Integer) && row.between?(1, 9)
      raise ArgumentError, "invalid square coordinates: #{column}#{row}"
    end

    @column = column.freeze
    @row = row
    @stack = nil
  end

  def getName
    "#{@column}#{@row}"
  end

  def getCoordinate
    [ @column, @row ]
  end

  def isCentre
    @column == "e" && @row == 5
  end

  def isVacant
    @stack.nil?
  end

  def getStack
    @stack
  end

  def place(stack)
    raise ArgumentError, "stack is required" if stack.nil?
    raise ArgumentError, "square is already occupied" unless isVacant

    @stack = stack
    nil
  end

  def lift
    lifted = @stack
    @stack = nil
    lifted
  end
end
