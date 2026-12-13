import { Controller } from "@hotwired/stimulus"
import consumer from "../channels/consumer"

export default class extends Controller {
  static values = { matchId: Number }
  static targets = ["board", "message"]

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
        if (self.hasConnected) {
          self.updateBoard()
        }
        self.hasConnected = true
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
}