import { Controller } from "@hotwired/stimulus"
import consumer from "../channels/consumer"

export default class extends Controller {
  static values = {
    matchId: Number,
    requiredPlay: String,
    canPlay: Boolean,
    destinations: Object
  }
  
  static targets = [
    "board",
    "message",
    "instruction",
    "playForm",
    "playType",
    "origin",
    "destination"
  ]

  connect() {
    let self = this
    self.lastPlayNumber = 0

    let channelInfo = { channel: "GameChannel", match_id: self.matchIdValue }

    self.subscription = consumer.subscriptions.create(channelInfo, {
      received: function (message) {
        self.receiveMessage(message)
      },
      //if connection fails, we come back
      connected: function () {
        //self.updateBoard()
        //caused refresh loop
      }
    })
  }

  //player leaves page
  disconnect() {
    if (this.subscription != null) {
      this.subscription.unsubscribe()
      this.subscription = null
    }
  }

  //Gamechannel messages
  receiveMessage(message) {
    let event = message.event

    if (event == "update_board_view") {
      this.updateBoardView(message)
    }

    if (event == "start_game") {
      this.displayMessage("Black has joined. White to play.")
      this.updateBoard()
    }

    if (event == "end_game") {
      this.endGame(message)
    }
  }

  //board view gets updated
  updateBoardView(play) {
    if (play.sequence <= this.lastPlayNumber) {
      return
    }
    this.lastPlayNumber = play.sequence

    let playText = "Play " + play.sequence + ": " + play.play_type + " "

    if (play.origin == null) {
      playText = playText + play.destination
    } else {
      playText = playText + play.origin + " to " + play.destination
    }

    if (play.mover != null) {
      playText = playText + ". " + play.mover + " to play."
    }

    this.displayMessage(playText)
    this.updateBoard()
  }

  endGame(message) {
    let endText = ""

    if (message.status == "abandoned") {
      endText = "Game abandoned. " + message.winner + " wins."
    } else {
      endText = "Game over. " + message.winner + " wins."
    }

    this.displayMessage(endText)
    this.updateBoard()
  }

  //most up to date board from the sever
  updateBoard() {
    if (this.hasBoardTarget) {
      this.boardTarget.reload()
    } else {
      //if no board then page is reloaded
      window.location.reload()
    }
  }

  displayMessage(text) {
    if (this.hasMessageTarget) {
      this.messageTarget.textContent = text
    }
  }

  squareClicked(event) {
    if (!this.canPlayValue || !this.hasPlayFormTarget) {
      return
    }

    const squareElement = event.currentTarget
    const square = squareElement.dataset.square
    const selectable =
      squareElement.dataset.selectable === "true"

    const playType = this.requiredPlayValue

    if (playType === "place") {

      if (!selectable) {
        this.displayInstruction(
          "That square cannot be used. Choose one of the darker squares.",
          true
        )

        return
      }

      this.destinationTarget.value = square
      this.playFormTarget.requestSubmit()

      return
    }

    if (this.originTarget.value === "") {

      if (!selectable) {
        this.displayInstruction(
          "That stack cannot be selected. Choose one of the darker squares.",
          true
        )

        return
      }

      this.originTarget.value = square

      this.clearSquareHighlights()

      // Selected origin
      squareElement.style.background = "#6C584D"
      squareElement.style.boxShadow =
        "inset 0 0 0 2px #3D2F2A"

      this.showDestinationSquares(square)

      if (playType === "capture") {
        this.displayInstruction(
          "Select a square to jump to."
        )
      } else {
        this.displayInstruction(
          "Select a destination square."
        )
      }

      return
    }

    if (this.originTarget.value === square) {

      this.originTarget.value = ""

      this.restorePlayableSquares()

      if (playType === "capture") {
        this.displayInstruction(
          "Selection cancelled. Choose a stack to capture with."
        )
      } else {
        this.displayInstruction(
          "Selection cancelled. Choose a stack to move."
        )
      }

      return
    }

    const origin = this.originTarget.value

    const validDestinations =
      this.destinationsValue[origin] || []


    if (!validDestinations.includes(square)) {

      this.displayInstruction(
        "That destination is not valid. Choose one of the darker squares.",
        true
      )

      return
    }

    this.destinationTarget.value = square
    this.playFormTarget.requestSubmit()
  }

  showDestinationSquares(originSquare) {
    const destinations =
      this.destinationsValue[originSquare] || []

    this.element
      .querySelectorAll("[data-square]")
      .forEach((cell) => {

        if (destinations.includes(cell.dataset.square)) {
          cell.style.background = "#6C584D"
          cell.dataset.destination = "true"
        } else {
          cell.dataset.destination = "false"
        }
      })
  }

  clearSquareHighlights() {
    this.element
      .querySelectorAll("[data-square]")
      .forEach((cell) => {

        cell.style.background = "#AA8467"
        cell.style.boxShadow = ""
        cell.dataset.destination = "false"
      })
  }

  restorePlayableSquares() {
    this.element
      .querySelectorAll("[data-square]")
      .forEach((cell) => {

        cell.style.boxShadow = ""
        cell.dataset.destination = "false"

        if (cell.dataset.selectable === "true") {
          cell.style.background = "#6C584D"
        } else {
          cell.style.background = "#AA8467"
        }
      })
  }

  displayInstruction(text, isError = false) {
    if (!this.hasInstructionTarget) {
      return
    }

    this.instructionTarget.textContent = text

    if (isError) {
      this.instructionTarget.style.color = "#b00020"
    } else {
      this.instructionTarget.style.color = "#247a32"
    }
  }

}