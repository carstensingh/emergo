# frozen_string_literal: true

# The four diagonal directions on an Emergo board.
class Direction
  def getOpposite
    case self
    when NORTHEAST then SOUTHWEST
    when NORTHWEST then SOUTHEAST
    when SOUTHEAST then NORTHWEST
    when SOUTHWEST then NORTHEAST
    end
  end

  def getColumnStep
    @column_step
  end

  def getRowStep
    @row_step
  end

  private_class_method :new

  def self.direction(column_step, row_step)
    instance = allocate
    instance.instance_variable_set(:@column_step, column_step)
    instance.instance_variable_set(:@row_step, row_step)
    instance.freeze
  end
  private_class_method :direction

  NORTHEAST = direction(1, 1)
  NORTHWEST = direction(-1, 1)
  SOUTHEAST = direction(1, -1)
  SOUTHWEST = direction(-1, -1)
end
