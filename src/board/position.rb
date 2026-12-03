# frozen_string_literal: true

# Skeleton: Group 8 handoff section 5 and updated class diagram.

module Position
  # getSquareNames() : List<String>
  def getSquareNames
    raise NotImplementedError, "Position#getSquareNames is not implemented"
  end

  # getMover() : Colour
  def getMover
    raise NotImplementedError, "Position#getMover is not implemented"
  end

  # getTurnNumber() : int
  def getTurnNumber
    raise NotImplementedError, "Position#getTurnNumber is not implemented"
  end

  # getPiecesInHand(colour : Colour) : int
  def getPiecesInHand(colour)
    raise NotImplementedError, "Position#getPiecesInHand is not implemented"
  end

  # getOwnerAt(square : String) : Colour
  def getOwnerAt(square)
    raise NotImplementedError, "Position#getOwnerAt is not implemented"
  end

  # getCapHeightAt(square : String) : int
  def getCapHeightAt(square)
    raise NotImplementedError, "Position#getCapHeightAt is not implemented"
  end

  # getPrisonerCountAt(square : String) : int
  def getPrisonerCountAt(square)
    raise NotImplementedError, "Position#getPrisonerCountAt is not implemented"
  end

end
